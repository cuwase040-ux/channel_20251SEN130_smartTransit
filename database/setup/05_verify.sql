-- ============================================================
-- Project: Smart Transit Monitor
-- Phase: III - Database (PDB) Creation
-- Student: Uwase Channel
-- Student ID: 20251SEN130
-- Group: I
-- PDB Name: i_20251sen130_channel_stm_db
-- Task 5: Final Verification
-- ============================================================

SET PAGESIZE 100
SET LINESIZE 200
SET FEEDBACK ON

-- Switch to the project PDB
ALTER SESSION SET CONTAINER = i_20251sen130_channel_stm_db;

-- 1. Verify current container and user
SELECT
    SYS_CONTEXT('USERENV', 'CON_NAME') AS CONTAINER_NAME,
    USER AS CONNECTED_USER
FROM DUAL;

-- 2. Verify PDB open mode
SELECT NAME, OPEN_MODE, RESTRICTED
FROM V$PDBS
WHERE NAME = 'I_20251SEN130_CHANNEL_STM_DB';

-- 3. Verify archive log mode
SELECT NAME, LOG_MODE
FROM V$DATABASE;

-- 4. Verify administrator and tablespaces
SELECT USERNAME, DEFAULT_TABLESPACE, TEMPORARY_TABLESPACE
FROM DBA_USERS
WHERE USERNAME = 'CHANNEL_ADMIN';

-- 5. Verify permanent tablespace files
SELECT
    TABLESPACE_NAME,
    ROUND(BYTES / 1024 / 1024) AS SIZE_MB,
    AUTOEXTENSIBLE,
    ROUND(MAXBYTES / 1024 / 1024) AS MAX_SIZE_MB
FROM DBA_DATA_FILES
WHERE TABLESPACE_NAME IN ('STM_DATA', 'STM_IDX');

-- 6. Verify temporary tablespace file
SELECT
    TABLESPACE_NAME,
    ROUND(BYTES / 1024 / 1024) AS SIZE_MB,
    AUTOEXTENSIBLE,
    ROUND(MAXBYTES / 1024 / 1024) AS MAX_SIZE_MB
FROM DBA_TEMP_FILES
WHERE TABLESPACE_NAME = 'STM_TEMP';

-- 7. Verify administrator quotas
SELECT
    USERNAME,
    TABLESPACE_NAME,
    MAX_BYTES
FROM DBA_TS_QUOTAS
WHERE USERNAME = 'CHANNEL_ADMIN';

-- 8. Verify administrator roles
SELECT GRANTED_ROLE
FROM DBA_ROLE_PRIVS
WHERE GRANTEE = 'CHANNEL_ADMIN';

-- 9. Verify HTTPS port
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT() AS HTTPS_PORT
FROM DUAL;