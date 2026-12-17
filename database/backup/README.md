# Phase VII Database Backup

## Backup Information

- Database: ORCLPDB
- Schema: TRANSIT_USER
- Backup method: Oracle Data Pump Export (expdp)
- Oracle version: 21c Enterprise Edition
- Export date: 15 December 2026
- Dump file: smart_transit_phase7.dmp
- Backup size: 1.5 MiB
- Statistics: Excluded

## Export Configuration

The export configuration is maintained in:

`smart_transit_export.par`

## Backup Verification

The exported dump was copied from the Oracle Data Pump
directory into this project.

SHA256 verification was performed to compare the
original dump with the project copy.

## Important

The binary dump file is excluded from Git through
the root `.gitignore` file.

Keep a separate copy of the dump for database recovery.
