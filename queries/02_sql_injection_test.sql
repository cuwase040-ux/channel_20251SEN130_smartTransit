-- Student: Uwase Channel
-- Student ID: 20251SEN130
-- Group: I
-- Project: Smart Transit Monitor
-- Phase VI: SQL Injection Protection Test

SET SERVEROUTPUT ON;

PROMPT TEST 1: Normal route search
BEGIN
    PR_SAFE_ROUTE_SEARCH('101');
END;
/

PROMPT TEST 2: SQL injection attempt
BEGIN
    PR_SAFE_ROUTE_SEARCH('101'' OR ''1''=''1');
END;
/
