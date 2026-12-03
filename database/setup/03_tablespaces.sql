
-- ============================================================
-- Project: Smart Transit Monitor
-- Phase: III - Database (PDB) Creation
-- Student: Uwase Channel
-- Student ID: 20251SEN130
-- Group: I
-- PDB Name: i_20251sen130_channel_stm_db
-- Task 3: Configure Tablespaces
-- ============================================================

-- Create the data tablespace (100 MB, maximum 1 GB)
CREATE TABLESPACE stm_data
DATAFILE 'C:\APPS\ORADATA\ORCL\i_20251sen130_channel_stm_db\stm_data01.dbf'
SIZE 100M
AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

-- Create the index tablespace (50 MB, maximum 500 MB)
CREATE TABLESPACE stm_idx
DATAFILE 'C:\APPS\ORADATA\ORCL\i_20251sen130_channel_stm_db\stm_idx01.dbf'
SIZE 50M
AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Create the temporary tablespace (50 MB, maximum 500 MB)
CREATE TEMPORARY TABLESPACE stm_temp
TEMPFILE 'C:\APPS\ORADATA\ORCL\i_20251sen130_channel_stm_db\stm_temp01.dbf'
SIZE 50M
AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Set the administrator's default and temporary tablespaces
ALTER USER channel_admin
DEFAULT TABLESPACE stm_data
TEMPORARY TABLESPACE stm_temp;

-- Grant unlimited quota on data and index tablespaces
ALTER USER channel_admin QUOTA UNLIMITED ON stm_data;
ALTER USER channel_admin QUOTA UNLIMITED ON stm_idx;
