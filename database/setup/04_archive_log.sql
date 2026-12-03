
-- ============================================================
-- Project: Smart Transit Monitor
-- Phase: III - Database (PDB) Creation
-- Student: Uwase Channel
-- Student ID: 20251SEN130
-- Group: I
-- PDB Name: i_20251sen130_channel_stm_db
-- Task 4: Archive Logging
-- ============================================================

-- ARCHIVELOG is a CDB-level setting, not a PDB-level setting.
-- All PDBs share the redo log infrastructure of their CDB.
-- Therefore, one PDB cannot independently enable ARCHIVELOG.
-- Enabling it affects the entire CDB and all its PDBs.

-- Check the current archive log mode
SELECT name, log_mode FROM v$database;

-- Configure the archive log destination for this local installation
ALTER SYSTEM SET LOG_ARCHIVE_DEST_1 =
'LOCATION=C:\APPS\ORADATA\ORCL\ARCHIVELOG'
SCOPE=SPFILE;

-- Restart the local CDB in MOUNT mode
SHUTDOWN IMMEDIATE;
STARTUP MOUNT;

-- Enable ARCHIVELOG mode for the entire CDB
ALTER DATABASE ARCHIVELOG;

-- Open the CDB
ALTER DATABASE OPEN;

-- Verify the new archive log mode
SELECT name, log_mode FROM v$database;
