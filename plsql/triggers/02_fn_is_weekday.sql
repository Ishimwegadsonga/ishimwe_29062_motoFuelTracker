-- Name: Ishimwe Gad | Student ID: 29062 | Group: I | Project: MotoFuel Tracker
CREATE OR REPLACE FUNCTION fn_is_weekday RETURN BOOLEAN IS
    v_day VARCHAR2(10);
    v_holiday_count NUMBER;
BEGIN
    v_day := TO_CHAR(SYSDATE, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');
    IF v_day IN ('SAT', 'SUN') THEN
        RETURN FALSE;
    END IF;
    SELECT COUNT(*) INTO v_holiday_count
    FROM holidays
    WHERE TRUNC(holiday_date) = TRUNC(SYSDATE);
    RETURN v_holiday_count = 0;
EXCEPTION
    WHEN OTHERS THEN
        RETURN FALSE;
END fn_is_weekday;
/