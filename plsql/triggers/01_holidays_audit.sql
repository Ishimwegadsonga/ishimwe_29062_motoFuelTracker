-- Name: Ishimwe Gad | Student ID: 29062 | Group: I | Project: MotoFuel Tracker
ALTER SESSION SET CONTAINER = ishimwe_29062_gad_motofuel_db;

CREATE TABLE holidays (
    holiday_date DATE PRIMARY KEY,
    description  VARCHAR2(100) NOT NULL
);

CREATE TABLE audit_log (
    log_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_name   VARCHAR2(50),
    action_date TIMESTAMP DEFAULT SYSTIMESTAMP,
    table_name  VARCHAR2(50),
    operation   VARCHAR2(20),
    result      VARCHAR2(10)
);