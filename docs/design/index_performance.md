\# Index Performance Comparison



\*\*Student:\*\* Uwase Channel

\*\*Student ID:\*\* 20251SEN130

\*\*Group:\*\* I

\*\*Project:\*\* Smart Transit Monitor

\*\*Course:\*\* INSY 8311 - Database Development with PL/SQL



\## 1. Objective



To compare Oracle execution plans for a stop-name search

using the function-based index and a full table scan.



\## 2. Test Query



```sql

SELECT stop\_id, stop\_name

FROM stop

WHERE UPPER(stop\_name) = 'CAMPKIGALI';
