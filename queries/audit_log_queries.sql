-- Name: Ishimwe Gad | Student ID: 29062 | Group: I | Project: MotoFuel Tracker

-- 1. View all audit log entries
SELECT * FROM audit_log ORDER BY log_id DESC;

-- 2. Count denied attempts per table
SELECT table_name, operation, COUNT(*) AS denied_count
FROM audit_log
WHERE result = 'DENIED'
GROUP BY table_name, operation
ORDER BY denied_count DESC;

-- 3. List all attempts by the current user
SELECT * FROM audit_log WHERE user_name = USER ORDER BY log_id DESC;