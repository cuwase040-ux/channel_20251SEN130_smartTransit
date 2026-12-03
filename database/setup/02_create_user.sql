
-- ============================================================
-- Project: Smart Transit Monitor
-- Phase: III - Database (PDB) Creation
-- Student: Uwase Channel
-- Student ID: 20251SEN130
-- Group: I
-- PDB Name: i_20251sen130_channel_stm_db
-- Task 2: Configure PDB Administrator
-- ============================================================

-- Switch to the project PDB
ALTER SESSION SET CONTAINER = i_20251sen130_channel_stm_db;

-- Grant DBA privileges to the existing PDB administrator
GRANT DBA TO channel_admin;

-- Confirm the administrator's privileges
SELECT grantee, granted_role
FROM dba_role_privs
WHERE grantee = 'CHANNEL_ADMIN';
