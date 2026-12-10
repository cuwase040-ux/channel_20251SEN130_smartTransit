
/*
    Student Name: Uwase Channel
    Student ID: 20251SEN130
    Group: I
    Project: Smart Transit Monitor
    Course: INSY 8311 - Database Development with PL/SQL
    Instructor: Eric Maniraguha

    Script: 08_constraint_tests.sql
    Purpose: Test primary key, foreign key, unique,
             check and NOT NULL constraints.
*/

SET DEFINE OFF;
SET SQLBLANKLINES ON;
SET SERVEROUTPUT ON;

PROMPT =====================================================
PROMPT PHASE IV - CONSTRAINT TESTS
PROMPT =====================================================

-- Create a savepoint so all test records can be rolled back.
SAVEPOINT constraint_test_start;

DECLARE
    v_valid_agency_id ROUTE.AGENCY_ID%TYPE;
BEGIN

    -- Obtain an existing agency ID for tests that need a valid parent.
    SELECT agency_id
    INTO v_valid_agency_id
    FROM agency
    WHERE ROWNUM = 1;

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('Starting constraint tests...');
    DBMS_OUTPUT.PUT_LINE(' ');

    ---------------------------------------------------------
    -- TEST 1: PRIMARY KEY
    -- Expected error: ORA-00001
    ---------------------------------------------------------

    DBMS_OUTPUT.PUT_LINE('TEST 1: PRIMARY KEY');

    BEGIN
        EXECUTE IMMEDIATE
            'INSERT INTO agency (agency_id, agency_name)
             SELECT agency_id, ''Constraint Test Duplicate''
             FROM agency
             WHERE ROWNUM = 1';

        DBMS_OUTPUT.PUT_LINE(
            'FAILED: Duplicate primary key was accepted.'
        );

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -1 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASSED: Oracle rejected the duplicate primary key.'
                );
                DBMS_OUTPUT.PUT_LINE(SQLERRM);
            ELSE
                DBMS_OUTPUT.PUT_LINE(
                    'UNEXPECTED ERROR: ' || SQLERRM
                );
            END IF;
    END;

    ---------------------------------------------------------
    -- TEST 2: FOREIGN KEY
    -- Expected error: ORA-02291
    ---------------------------------------------------------

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('TEST 2: FOREIGN KEY');

    BEGIN
        EXECUTE IMMEDIATE
            'INSERT INTO route
                (route_id, agency_id, route_long_name, route_type)
             VALUES
                (''ZZ_TEST_FK'', ''ZZ_NO_AGENCY'',
                 ''Foreign Key Test'', 3)';

        DBMS_OUTPUT.PUT_LINE(
            'FAILED: Invalid foreign key was accepted.'
        );

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -2291 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASSED: Oracle rejected the invalid foreign key.'
                );
                DBMS_OUTPUT.PUT_LINE(SQLERRM);
            ELSE
                DBMS_OUTPUT.PUT_LINE(
                    'UNEXPECTED ERROR: ' || SQLERRM
                );
            END IF;
    END;

    ---------------------------------------------------------
    -- TEST 3: UNIQUE
    -- Expected error: ORA-00001
    ---------------------------------------------------------

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('TEST 3: UNIQUE');

    BEGIN
        -- First insert: should succeed.
        INSERT INTO observer (observer_code)
        VALUES ('TEST_UQ_2026');

        -- Second insert: should fail because the code is duplicated.
        BEGIN
            INSERT INTO observer (observer_code)
            VALUES ('TEST_UQ_2026');

            DBMS_OUTPUT.PUT_LINE(
                'FAILED: Duplicate observer code was accepted.'
            );

        EXCEPTION
            WHEN OTHERS THEN
                IF SQLCODE = -1 THEN
                    DBMS_OUTPUT.PUT_LINE(
                        'PASSED: Oracle rejected the duplicate observer code.'
                    );
                    DBMS_OUTPUT.PUT_LINE(SQLERRM);
                ELSE
                    DBMS_OUTPUT.PUT_LINE(
                        'UNEXPECTED ERROR: ' || SQLERRM
                    );
                END IF;
        END;

    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE(
                'UNEXPECTED ERROR during unique test: ' || SQLERRM
            );
    END;

    ---------------------------------------------------------
    -- TEST 4: CHECK
    -- Expected error: ORA-02290
    ---------------------------------------------------------

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('TEST 4: CHECK');

    BEGIN
        EXECUTE IMMEDIATE
            'INSERT INTO route
                (route_id, agency_id, route_long_name, route_type)
             VALUES
                (''ZZ_TEST_CK'', :agency_id,
                 ''Check Constraint Test'', 99)'
        USING v_valid_agency_id;

        DBMS_OUTPUT.PUT_LINE(
            'FAILED: Invalid route_type was accepted.'
        );

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -2290 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASSED: Oracle rejected the invalid route_type.'
                );
                DBMS_OUTPUT.PUT_LINE(SQLERRM);
            ELSE
                DBMS_OUTPUT.PUT_LINE(
                    'UNEXPECTED ERROR: ' || SQLERRM
                );
            END IF;
    END;

    ---------------------------------------------------------
    -- TEST 5: NOT NULL
    -- Expected error: ORA-01400
    ---------------------------------------------------------

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('TEST 5: NOT NULL');

    BEGIN
        EXECUTE IMMEDIATE
            'INSERT INTO route
                (route_id, agency_id, route_type)
             VALUES
                (''ZZ_TEST_NN'', :agency_id, 3)'
        USING v_valid_agency_id;

        DBMS_OUTPUT.PUT_LINE(
            'FAILED: NULL route_long_name was accepted.'
        );

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -1400 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASSED: Oracle rejected the missing route_long_name.'
                );
                DBMS_OUTPUT.PUT_LINE(SQLERRM);
            ELSE
                DBMS_OUTPUT.PUT_LINE(
                    'UNEXPECTED ERROR: ' || SQLERRM
                );
            END IF;
    END;

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('Constraint tests completed.');

END;
/

-------------------------------------------------------------
-- ROLLBACK TEST RECORDS
-------------------------------------------------------------

PROMPT
PROMPT Rolling back all constraint test records...

ROLLBACK TO constraint_test_start;

PROMPT
PROMPT Constraint test records rolled back.
PROMPT Original project data preserved.

-------------------------------------------------------------
-- VERIFY THAT THE TEST OBSERVER WAS NOT LEFT IN THE TABLE
-------------------------------------------------------------

SELECT COUNT(*) AS TEST_OBSERVER_REMAINING
FROM observer
WHERE observer_code = 'TEST_UQ_2026';

PROMPT
PROMPT END OF CONSTRAINT TEST SCRIPT.
PROMPT =====================================================
