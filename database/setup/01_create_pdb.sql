
-- ============================================================
-- Project: Smart Transit Monitor
-- Phase: III - Database (PDB) Creation
-- Student: Uwase Channel
-- Student ID: 20251SEN130
-- Group: I
-- PDB Name: i_20251sen130_channel_stm_db
-- ============================================================

-- Create the project PDB from PDB$SEED
CREATE PLUGGABLE DATABASE i_20251sen130_channel_stm_db
ADMIN USER channel_admin IDENTIFIED BY channel
FILE_NAME_CONVERT = (
    'C:\APPS\ORADATA\ORCL\PDBSEED\',
    'C:\APPS\ORADATA\ORCL\i_20251sen130_channel_stm_db\'
);

-- Open the PDB in read-write mode
ALTER PLUGGABLE DATABASE i_20251sen130_channel_stm_db
OPEN READ WRITE;

-- Save the open state for automatic opening after restart
ALTER PLUGGABLE DATABASE i_20251sen130_channel_stm_db
SAVE STATE;
