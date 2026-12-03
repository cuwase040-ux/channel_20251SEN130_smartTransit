#!/usr/bin/env python3
"""Phase II helper for Smart Transit Monitor.

READ-ONLY: this script never modifies the raw file. It only reads it and prints
counts / sample rows that you paste into your dataset card and normalization.md.

Usage (run from the project root):
    python scripts/gtfs_tools.py quality  data/raw/Kigali_GTFS.zip   > data/quality_report.md
    python scripts/gtfs_tools.py samples  data/raw/Kigali_GTFS.zip   > docs/design/generated_samples.md
You can also pass an unzipped folder instead of the .zip.
"""
import csv, io, json, os, re, sys, zipfile
from collections import Counter, defaultdict


# ---------- loading ----------
def load(path):
    """Return {table_name: (header_list, list_of_row_dicts)} for every .txt/.csv in the feed."""
    tables = {}

    def parse(name, text):
        rows = list(csv.reader(io.StringIO(text)))
        if not rows:
            return
        header = [h.strip() for h in rows[0]]
        data = []
        for r in rows[1:]:
            if not any(c.strip() for c in r):
                continue  # blank line
            r = r + [""] * (len(header) - len(r))
            data.append(dict(zip(header, r)))
        tables[name] = (header, data)

    if os.path.isdir(path):
        for fn in sorted(os.listdir(path)):
            if fn.lower().endswith((".txt", ".csv")):
                with open(os.path.join(path, fn), encoding="utf-8-sig", newline="") as f:
                    parse(os.path.splitext(fn)[0], f.read())
    else:
        with zipfile.ZipFile(path) as z:
            for n in sorted(z.namelist()):
                if n.lower().endswith((".txt", ".csv")) and not n.endswith("/"):
                    parse(os.path.splitext(os.path.basename(n))[0],
                          z.read(n).decode("utf-8-sig"))
    return tables


def norm(s):
    return re.sub(r"\s+", " ", s.strip().lower())


TIME_RE = re.compile(r"^\d{1,3}:[0-5]\d:[0-5]\d$")


def to_sec(t):
    h, m, s = t.split(":")
    return int(h) * 3600 + int(m) * 60 + int(s)


def num(x):
    try:
        float(x)
        return True
    except ValueError:
        return False


# ---------- quality ----------
KEYS = {"routes": ["route_id"], "stops": ["stop_id"], "trips": ["trip_id"],
        "stop_times": ["trip_id", "stop_sequence"], "calendar": ["service_id"],
        "agency": ["agency_id"]}
NUMERIC = {"stops": ["stop_lat", "stop_lon"], "stop_times": ["stop_sequence"],
           "trips": ["direction_id"], "routes": ["route_type"]}


def quality(t):
    out = ["# Data quality report (counts only, nothing fixed)\n"]
    total = sum(len(d) for _, d in t.values())
    out.append(f"Files found: {', '.join(sorted(t))}\n")
    out.append(f"**Total records across all files: {total}**\n")
    out.append("## 1. Size and completeness per file\n")
    out.append("| File | Records | Columns | Exact duplicate rows | Missing values (column: count) |")
    out.append("|---|---|---|---|---|")
    for name, (hdr, data) in sorted(t.items()):
        seen = Counter(tuple(r[h] for h in hdr) for r in data)
        dups = sum(c - 1 for c in seen.values() if c > 1)
        miss = {h: sum(1 for r in data if not r[h].strip()) for h in hdr}
        miss = {h: c for h, c in miss.items() if c}
        out.append(f"| {name} | {len(data)} | {len(hdr)} | {dups} | "
                   f"{', '.join(f'{h}: {c}' for h, c in miss.items()) or 'none'} |")

    out.append("\n## 2. Duplicate primary keys\n")
    for name, key in KEYS.items():
        if name in t and all(k in t[name][0] for k in key):
            c = Counter(tuple(r[k] for k in key) for r in t[name][1])
            d = sum(v - 1 for v in c.values() if v > 1)
            out.append(f"- {name} ({', '.join(key)}): {d} duplicate key value(s)")

    out.append("\n## 3. Values stored as text that should be numbers / dates / times\n")
    for name, cols in NUMERIC.items():
        if name in t:
            for c in cols:
                if c in t[name][0]:
                    bad = sum(1 for r in t[name][1] if r[c].strip() and not num(r[c]))
                    out.append(f"- {name}.{c}: {bad} non-numeric value(s)")
    if "stops" in t and {"stop_lat", "stop_lon"} <= set(t["stops"][0]):
        oob = sum(1 for r in t["stops"][1]
                  if num(r["stop_lat"]) and num(r["stop_lon"])
                  and not (-3.0 <= float(r["stop_lat"]) <= -1.0 and 28.8 <= float(r["stop_lon"]) <= 31.0))
        out.append(f"- stops with coordinates outside Rwanda's bounding box: {oob}")
    if "stop_times" in t:
        st = t["stop_times"][1]
        for c in ("arrival_time", "departure_time"):
            if c in t["stop_times"][0]:
                vals = [r[c].strip() for r in st if r[c].strip()]
                badfmt = sum(1 for v in vals if not TIME_RE.match(v))
                over24 = sum(1 for v in vals if TIME_RE.match(v) and int(v.split(":")[0]) >= 24)
                out.append(f"- stop_times.{c}: {badfmt} badly formatted, {over24} at or after 24:00:00 "
                           f"(GTFS allows this; Oracle DATE will not)")
        if {"arrival_time", "departure_time"} <= set(t["stop_times"][0]):
            neg = sum(1 for r in st
                      if TIME_RE.match(r["arrival_time"].strip()) and TIME_RE.match(r["departure_time"].strip())
                      and to_sec(r["arrival_time"].strip()) > to_sec(r["departure_time"].strip()))
            out.append(f"- stop_times rows where arrival is after departure: {neg}")
    if "calendar" in t:
        for c in ("start_date", "end_date"):
            if c in t["calendar"][0]:
                bad = sum(1 for r in t["calendar"][1] if not re.fullmatch(r"\d{8}", r[c].strip()))
                out.append(f"- calendar.{c}: {bad} value(s) not in YYYYMMDD form "
                           f"(all {len(t['calendar'][1])} are stored as text and need conversion to DATE)")

    out.append("\n## 4. Inconsistent spellings of the same value\n")
    for name, col in (("stops", "stop_name"), ("routes", "route_long_name"), ("routes", "route_short_name")):
        if name in t and col in t[name][0]:
            g = defaultdict(set)
            for r in t[name][1]:
                if r[col].strip():
                    g[norm(r[col])].add(r[col])
            variants = {k: v for k, v in g.items() if len(v) > 1}
            padded = sum(1 for r in t[name][1] if r[col] != r[col].strip())
            out.append(f"- {name}.{col}: {len(variants)} name(s) with more than one spelling "
                       f"(case/space only), {padded} value(s) with leading/trailing spaces")
            if name == "stops":
                dn = Counter(norm(r[col]) for r in t[name][1] if r[col].strip())
                out.append(f"- stops.stop_name: {sum(1 for c in dn.values() if c > 1)} stop name(s) "
                           f"used by more than one stop_id")

    out.append("\n## 5. Broken references (orphans)\n")

    def ids(tab, col):
        return {r[col] for r in t[tab][1]} if tab in t and col in t[tab][0] else None

    for child, ccol, parent, pcol in [("trips", "route_id", "routes", "route_id"),
                                      ("stop_times", "trip_id", "trips", "trip_id"),
                                      ("stop_times", "stop_id", "stops", "stop_id")]:
        p = ids(parent, pcol)
        if p is not None and child in t and ccol in t[child][0]:
            bad = sum(1 for r in t[child][1] if r[ccol] not in p)
            out.append(f"- {child}.{ccol} not found in {parent}.{pcol}: {bad}")
    if "trips" in t and "service_id" in t["trips"][0]:
        svc = (ids("calendar", "service_id") or set()) | (ids("calendar_dates", "service_id") or set())
        if svc:
            out.append("- trips.service_id not found in calendar/calendar_dates: "
                       f"{sum(1 for r in t['trips'][1] if r['service_id'] not in svc)}")
    if "stops" in t and "stop_times" in t:
        used = ids("stop_times", "stop_id") or set()
        out.append(f"- stops never used in stop_times: {sum(1 for r in t['stops'][1] if r['stop_id'] not in used)}")
    if "routes" in t and "trips" in t:
        used = ids("trips", "route_id") or set()
        out.append(f"- routes with no trips: {sum(1 for r in t['routes'][1] if r['route_id'] not in used)}")

    out.append("\n## 6. Observed-performance data\n")
    out.append("- The GTFS feed holds scheduled times only: 0 observed/actual times. "
               "Actual times come from your own field collection (observation_template.csv).")
    return "\n".join(out)


# ---------- samples for normalization.md ----------
def md_table(rows, cols):
    if not rows:
        return "_(no rows)_"
    lines = ["| " + " | ".join(cols) + " |", "|" + "---|" * len(cols)]
    for r in rows:
        lines.append("| " + " | ".join(str(r.get(c, "")) for c in cols) + " |")
    return "\n".join(lines)


def samples(t, n=4):
    need = {"routes", "trips", "stop_times", "stops"}
    if not need <= set(t):
        return f"Missing files: {sorted(need - set(t))}. Found: {sorted(t)}"
    routes = {r["route_id"]: r for r in t["routes"][1]}
    stops = {r["stop_id"]: r for r in t["stops"][1]}
    cal = {r["service_id"]: r for r in t["calendar"][1]} if "calendar" in t else {}
    by_trip = defaultdict(list)
    for r in t["stop_times"][1]:
        by_trip[r["trip_id"]].append(r)
    trip = next((x for x in t["trips"][1] if len(by_trip.get(x["trip_id"], [])) >= 3), t["trips"][1][0])
    sts = sorted(by_trip.get(trip["trip_id"], []),
                 key=lambda r: int(r["stop_sequence"]) if r["stop_sequence"].strip().isdigit() else 0)
    route = routes.get(trip["route_id"], {})
    out = ["# Generated samples (real rows from your raw file)\n"]
    nested = {"trip_id": trip["trip_id"], "headsign": trip.get("trip_headsign", ""),
              "direction_id": trip.get("direction_id", ""), "service_id": trip.get("service_id", ""),
              "route": {k: route.get(k, "") for k in ("route_id", "route_short_name", "route_long_name", "route_type")},
              "stops": [{"stop_sequence": s["stop_sequence"], "stop_id": s["stop_id"],
                         "stop_name": stops.get(s["stop_id"], {}).get("stop_name", ""),
                         "arrival_time": s.get("arrival_time", ""), "departure_time": s.get("departure_time", "")}
                        for s in sts[:3]]}
    out.append("## UNF: one nested record (one trip with its repeating list of stops)\n")
    out.append("```json\n" + json.dumps(nested, indent=2, ensure_ascii=False) + "\n```\n")
    flat = []
    for s in sts[:n]:
        st = stops.get(s["stop_id"], {})
        flat.append({"trip_id": trip["trip_id"], "stop_sequence": s["stop_sequence"],
                     "route_id": trip["route_id"], "route_short_name": route.get("route_short_name", ""),
                     "route_long_name": route.get("route_long_name", ""), "service_id": trip.get("service_id", ""),
                     "direction_id": trip.get("direction_id", ""), "stop_id": s["stop_id"],
                     "stop_name": st.get("stop_name", ""), "stop_lat": st.get("stop_lat", ""),
                     "stop_lon": st.get("stop_lon", ""), "arrival_time": s.get("arrival_time", ""),
                     "departure_time": s.get("departure_time", "")})
    if not flat:
        return "\n".join(out) + "\n(No stop_times rows found for the sample trip.)"
    out.append("## 1NF: repeating group removed, one row per (trip_id, stop_sequence)\n")
    out.append(md_table(flat, list(flat[0])) + "\n")
    out.append("## 2NF: partial dependencies removed\n")
    out.append("**SCHEDULED_STOP_TIME** (depends on the whole key trip_id + stop_sequence)\n")
    out.append(md_table(flat, ["trip_id", "stop_sequence", "stop_id", "arrival_time", "departure_time"]) + "\n")
    out.append("**SCHEDULED_TRIP** (depends on trip_id only)\n")
    out.append(md_table(t["trips"][1][:n], [c for c in ("trip_id", "route_id", "service_id", "direction_id", "trip_headsign") if c in t["trips"][0]]) + "\n")
    out.append("**STOP** (depends on stop_id only)\n")
    out.append(md_table(t["stops"][1][:n], [c for c in ("stop_id", "stop_name", "stop_lat", "stop_lon") if c in t["stops"][0]]) + "\n")
    out.append("## 3NF: transitive dependencies removed\n")
    out.append("**ROUTE** (route names depend on route_id, not on trip_id)\n")
    out.append(md_table(t["routes"][1][:n], [c for c in ("route_id", "route_short_name", "route_long_name", "route_type") if c in t["routes"][0]]) + "\n")
    if cal:
        out.append("**SERVICE_CALENDAR** (day pattern and dates depend on service_id, not on trip_id)\n")
        out.append(md_table(list(cal.values())[:n], t["calendar"][0]) + "\n")
    return "\n".join(out)


if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[1] not in ("quality", "samples"):
        sys.exit(__doc__)
    tables = load(sys.argv[2])
    print(quality(tables) if sys.argv[1] == "quality" else samples(tables))
