-- =============================================
-- COMPLETE PL/SQL ASSIGNMENT
-- Database Setup + All Questions + Testing
-- =============================================

-- Enable output
SET SERVEROUTPUT ON;

-- Display connection status
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== PL/SQL Assignment Started ===');
    DBMS_OUTPUT.PUT_LINE('User: ' || USER);
    DBMS_OUTPUT.PUT_LINE('Date: ' || TO_CHAR(SYSDATE, 'DD-MON-YYYY HH24:MI:SS'));
END;
/

-- =============================================
-- PART 1: DATABASE SETUP
-- =============================================

BEGIN
    DBMS_OUTPUT.PUT_LINE('=== CREATING DATABASE TABLES ===');
END;
/

-- Clean up existing tables
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE employees CASCADE CONSTRAINTS';
    DBMS_OUTPUT.PUT_LINE('Employees table dropped');
EXCEPTION 
    WHEN OTHERS THEN 
        DBMS_OUTPUT.PUT_LINE('Employees table did not exist or could not be dropped');
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE departments CASCADE CONSTRAINTS';
    DBMS_OUTPUT.PUT_LINE('Departments table dropped');
EXCEPTION 
    WHEN OTHERS THEN 
        DBMS_OUTPUT.PUT_LINE('Departments table did not exist or could not be dropped');
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE locations CASCADE CONSTRAINTS';
    DBMS_OUTPUT.PUT_LINE('Locations table dropped');
EXCEPTION 
    WHEN OTHERS THEN 
        DBMS_OUTPUT.PUT_LINE('Locations table did not exist or could not be dropped');
END;
/

-- Create tables
CREATE TABLE locations (
    location_id NUMBER PRIMARY KEY,
    city VARCHAR2(50),
    country VARCHAR2(50)
);

CREATE TABLE departments (
    department_id NUMBER PRIMARY KEY,
    department_name VARCHAR2(100),
    location_id NUMBER,
    CONSTRAINT fk_dept_location FOREIGN KEY (location_id) REFERENCES locations(location_id)
);

CREATE TABLE employees (
    employee_id NUMBER PRIMARY KEY,
    job_title VARCHAR2(100),
    first_name VARCHAR2(50),
    last_name VARCHAR2(50),
    email VARCHAR2(100),
    department_id NUMBER,
    salary NUMBER,
    phone_number VARCHAR2(20),
    CONSTRAINT fk_emp_dept FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

DBMS_OUTPUT.PUT_LINE('All tables created successfully');

-- Insert sample data
INSERT INTO locations VALUES (1, 'Kigali', 'Rwanda');
INSERT INTO locations VALUES (2, 'Nairobi', 'Kenya');
INSERT INTO locations VALUES (3, 'Kampala', 'Uganda');

INSERT INTO departments VALUES (10, 'IT', 1);
INSERT INTO departments VALUES (20, 'HR', 2);
INSERT INTO departments VALUES (30, 'Finance', 3);
INSERT INTO departments VALUES (40, 'Marketing', 1);

INSERT INTO employees VALUES (100, 'Manager', 'John', 'Doe', 'john.doe@company.com', 10, 600000, '123-4567');
INSERT INTO employees VALUES (101, 'Developer', 'Jane', 'Smith', 'jane.smith@company.com', 10, 550000, '123-4568');
INSERT INTO employees VALUES (102, 'Analyst', 'Bob', 'Johnson', 'bob.johnson@company.com', 20, 500000, '123-4569');
INSERT INTO employees VALUES (103, 'Accountant', 'Alice', 'Brown', 'alice.brown@company.com', 30, 480000, '123-4570');
INSERT INTO employees VALUES (104, 'Developer', 'David', 'Wilson', 'david.wilson@company.com', 10, 520000, '123-4571');
INSERT INTO employees VALUES (105, 'Recruiter', 'Sarah', 'Miller', 'sarah.miller@company.com', 20, 450000, '123-4572');

COMMIT;

DBMS_OUTPUT.PUT_LINE('Sample data inserted successfully');

-- Verify data
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== VERIFYING DATA ===');
    FOR rec IN (
        SELECT 'LOCATIONS' as table_name, COUNT(*) as count FROM locations
        UNION ALL SELECT 'DEPARTMENTS', COUNT(*) FROM departments
        UNION ALL SELECT 'EMPLOYEES', COUNT(*) FROM employees
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(rec.table_name || ': ' || rec.count || ' records');
    END LOOP;
END;
/

-- =============================================
-- PART 2: PL/SQL ASSIGNMENT QUESTIONS
-- =============================================

BEGIN
    DBMS_OUTPUT.PUT_LINE('=== CREATING PL/SQL OBJECTS ===');
END;
/

-- Q1: Update Job Title Procedure
CREATE OR REPLACE PROCEDURE update_job_title(
    p_emp_id     IN NUMBER,
    p_new_title  IN VARCHAR2
) AS
BEGIN
    UPDATE employees SET job_title = p_new_title WHERE employee_id = p_emp_id;
    IF SQL%ROWCOUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('No employee found with ID: ' || p_emp_id);
    ELSE
        DBMS_OUTPUT.PUT_LINE('Job title updated for Employee ID: ' || p_emp_id);
    END IF;
    COMMIT;
END;
/

-- Q2: Assign Department to Location Procedure
CREATE OR REPLACE PROCEDURE assign_dept_location(
    p_dept_id    IN NUMBER,
    p_location_id IN NUMBER
) AS
BEGIN
    UPDATE departments SET location_id = p_location_id WHERE department_id = p_dept_id;
    IF SQL%ROWCOUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('No department found with ID: ' || p_dept_id);
    ELSE
        DBMS_OUTPUT.PUT_LINE('Location updated for Department ID: ' || p_dept_id);
    END IF;
    COMMIT;
END;
/

-- Q3: Employee Count Function
CREATE OR REPLACE FUNCTION get_employee_count(p_dept_id IN NUMBER) RETURN NUMBER AS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM employees WHERE department_id = p_dept_id;
    RETURN v_count;
EXCEPTION WHEN NO_DATA_FOUND THEN RETURN 0;
END;
/

-- Q4: Department City Function
CREATE OR REPLACE FUNCTION get_dept_city(p_dept_id IN NUMBER) RETURN VARCHAR2 AS
    v_city VARCHAR2(50);
BEGIN
    SELECT l.city INTO v_city FROM departments d JOIN locations l ON d.location_id = l.location_id WHERE d.department_id = p_dept_id;
    RETURN v_city;
EXCEPTION WHEN NO_DATA_FOUND THEN RETURN 'Department not found';
END;
/

-- Q7: Default Salary Trigger
CREATE OR REPLACE TRIGGER trg_default_salary BEFORE INSERT ON employees FOR EACH ROW
BEGIN
    IF :NEW.salary IS NULL THEN
        :NEW.salary := 500000;
        DBMS_OUTPUT.PUT_LINE('Default salary of 500,000 assigned to new employee');
    END IF;
END;
/

-- Q8: Default Job Title Trigger
CREATE OR REPLACE TRIGGER trg_default_job_title BEFORE INSERT ON employees FOR EACH ROW
BEGIN
    IF :NEW.job_title IS NULL THEN
        :NEW.job_title := 'UNASSIGNED';
        DBMS_OUTPUT.PUT_LINE('Job title set to UNASSIGNED for new employee');
    END IF;
END;
/

-- Q9: Unique Phone per Department Trigger
CREATE OR REPLACE TRIGGER trg_unique_phone_dept BEFORE INSERT OR UPDATE ON employees FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    IF :NEW.phone_number IS NOT NULL THEN
        SELECT COUNT(*) INTO v_count FROM employees
        WHERE department_id = :NEW.department_id AND phone_number = :NEW.phone_number AND employee_id != NVL(:NEW.employee_id, -1);
        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(-20001, 'Phone number ' || :NEW.phone_number || ' already exists in department ' || :NEW.department_id);
        END IF;
    END IF;
END;
/

DBMS_OUTPUT.PUT_LINE('All PL/SQL objects created successfully');

-- =============================================
-- PART 3: TESTING ALL COMPONENTS
-- =============================================

BEGIN
    DBMS_OUTPUT.PUT_LINE('=== TESTING ALL ASSIGNMENT COMPONENTS ===');
END;
/

-- Test Q1
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- Q1 Test: Update Job Title ---');
    update_job_title(100, 'Senior Manager');
END;
/

-- Test Q2
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- Q2 Test: Assign Department Location ---');
    assign_dept_location(10, 2);
END;
/

-- Test Q3
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- Q3 Test: Employee Count Function ---');
    DBMS_OUTPUT.PUT_LINE('Employees in Dept 10: ' || get_employee_count(10));
    DBMS_OUTPUT.PUT_LINE('Employees in Dept 20: ' || get_employee_count(20));
    DBMS_OUTPUT.PUT_LINE('Employees in Dept 30: ' || get_employee_count(30));
END;
/

-- Test Q4
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- Q4 Test: Department City Function ---');
    DBMS_OUTPUT.PUT_LINE('City for Dept 10: ' || get_dept_city(10));
    DBMS_OUTPUT.PUT_LINE('City for Dept 20: ' || get_dept_city(20));
    DBMS_OUTPUT.PUT_LINE('City for Dept 30: ' || get_dept_city(30));
END;
/

-- Test Q5: Employees in Kigali Cursor
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- Q5 Test: Employees in Kigali ---');
    DECLARE
        CURSOR emp_kigali_cursor IS
            SELECT e.first_name || ' ' || e.last_name AS employee_name, d.department_name, l.city
            FROM employees e JOIN departments d ON e.department_id = d.department_id JOIN locations l ON d.location_id = l.location_id
            WHERE l.city = 'Kigali';
        v_emp_name VARCHAR2(100); v_dept_name VARCHAR2(100); v_city VARCHAR2(50);
    BEGIN
        OPEN emp_kigali_cursor;
        LOOP
            FETCH emp_kigali_cursor INTO v_emp_name, v_dept_name, v_city;
            EXIT WHEN emp_kigali_cursor%NOTFOUND;
            DBMS_OUTPUT.PUT_LINE('Name: ' || v_emp_name || ', Department: ' || v_dept_name || ', City: ' || v_city);
        END LOOP;
        CLOSE emp_kigali_cursor;
    END;
END;
/

-- Test Q6: Department Employee Count Cursor
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- Q6 Test: Department Employee Counts ---');
    DECLARE
        CURSOR dept_emp_cursor IS
            SELECT d.department_name, COUNT(e.employee_id) as emp_count
            FROM departments d LEFT JOIN employees e ON d.department_id = e.department_id
            GROUP BY d.department_id, d.department_name;
        v_dept_name VARCHAR2(100); v_emp_count NUMBER;
    BEGIN
        OPEN dept_emp_cursor;
        LOOP
            FETCH dept_emp_cursor INTO v_dept_name, v_emp_count;
            EXIT WHEN dept_emp_cursor%NOTFOUND;
            DBMS_OUTPUT.PUT_LINE('Department: ' || v_dept_name || ', Employee Count: ' || v_emp_count);
        END LOOP;
        CLOSE dept_emp_cursor;
    END;
END;
/

-- Test Q7 & Q8: Triggers
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- Q7 & Q8 Test: Default Salary and Job Title Triggers ---');
    
    -- Test with no salary and no job title (both triggers should fire)
    INSERT INTO employees (employee_id, first_name, last_name, email, department_id, phone_number)
    VALUES (106, 'Michael', 'Brown', 'michael.brown@company.com', 10, '123-4590');
    
    -- Test with salary but no job title (only job title trigger should fire)
    INSERT INTO employees (employee_id, first_name, last_name, email, department_id, salary, phone_number)
    VALUES (107, 'Emily', 'Davis', 'emily.davis@company.com', 20, 530000, '123-4591');
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Trigger tests completed');
END;
/

-- Test Q9: Unique Phone Trigger
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- Q9 Test: Unique Phone per Department Trigger ---');
    
    -- This should fail (duplicate phone in same department)
    BEGIN
        INSERT INTO employees (employee_id, job_title, first_name, last_name, email, department_id, salary, phone_number)
        VALUES (108, 'Tester', 'Chris', 'Wilson', 'chris.wilson@company.com', 10, 480000, '123-4567');
        DBMS_OUTPUT.PUT_LINE('ERROR: Duplicate phone was allowed!');
        ROLLBACK;
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('✓ Expected Error: ' || SQLERRM);
    END;
    
    -- This should succeed (same phone in different department)
    BEGIN
        INSERT INTO employees (employee_id, job_title, first_name, last_name, email, department_id, salary, phone_number)
        VALUES (109, 'Designer', 'Lisa', 'Taylor', 'lisa.taylor@company.com', 30, 520000, '123-4567');
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('✓ Success: Same phone allowed in different department');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Unexpected Error: ' || SQLERRM);
            ROLLBACK;
    END;
END;
/

-- =============================================
-- PART 4: FINAL VERIFICATION
-- =============================================

BEGIN
    DBMS_OUTPUT.PUT_LINE('=== FINAL VERIFICATION ===');
    
    -- Show all employees
    DBMS_OUTPUT.PUT_LINE('Current Employees:');
    FOR emp IN (
        SELECT employee_id, first_name, job_title, department_id, salary, phone_number
        FROM employees ORDER BY employee_id
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('ID: ' || emp.employee_id || ', Name: ' || emp.first_name || 
                           ', Title: ' || emp.job_title || ', Dept: ' || emp.department_id ||
                           ', Salary: ' || emp.salary || ', Phone: ' || emp.phone_number);
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('=== PL/SQL ASSIGNMENT COMPLETED SUCCESSFULLY ===');
END;
/