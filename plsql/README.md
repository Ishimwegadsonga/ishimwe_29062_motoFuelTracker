PHASE V: PL/SQL DESIGN ANSWERS



Name: Ishimwe Gad

Student ID: 29062

Group: I

Project: MotoFuel Tracker



BUSINESS PROBLEMS SOLVED AND WHY THE LOGIC LIVES IN THE DATABASE



prc\_record\_ride: Records a new trip and validates the fare. Placing this in the database ensures that every application (web, mobile, dashboard) enforces the same rule.



prc\_record\_fuel: Records a fuel purchase and rejects any price more than 20% above the market average. The business rule is centralized in one place.



fn\_calc\_profit: Calculates a driver's daily profit (fare minus fuel minus maintenance). Any application can call it and get a consistent result.



fn\_validate\_plate: Checks whether a plate\_number exists in the vehicles table. All insert procedures reuse it.



fn\_driver\_monthly\_avg: Returns a driver's average monthly fare. It feeds the Power BI dashboard.



RESILIENCE TO COLUMN DATA TYPE OR SIZE CHANGES



Variables and parameters are anchored with %TYPE (for example, drivers.driver\_name%TYPE). If a column changes from VARCHAR2(100) to VARCHAR2(200), the code adapts automatically without modification.



AVOIDING HARDCODED VALUES



The fuel price threshold is stored in the constant c\_fuel\_threshold in the package specification.

The minimum fare is stored in the constant c\_min\_fare.

Both values can be changed in one place without editing individual procedures.



ORACLE ERRORS AND USER MESSAGES



NO\_DATA\_FOUND: "Plate not found. Register the vehicle first."

DUP\_VAL\_ON\_INDEX: "This record already exists."

VALUE\_ERROR: "Invalid date or number format."

Custom exceptions (e\_invalid\_fare, e\_high\_fuel\_price): Raised for business rule violations and reported with clear messages through DBMS\_OUTPUT.PUT\_LINE.



COMMIT PLACEMENT



Atomic operations (prc\_record\_ride, prc\_record\_fuel) commit inside the procedure so that each call is a complete transaction. Batch operations use SAVEPOINT, with ROLLBACK TO in the exception block to undo only the failed portion.



WINDOW FUNCTION INSIGHTS



RANK(): Identifies the top 3 drivers by fare each day, supporting performance rewards.

LAG(): Compares today's fare with the previous day's to detect drops.

LEAD(): Compares today's fare with the following day's to reveal short-term trends.

SUM() OVER: Produces a running total of fares, showing monthly revenue progress.

ROW\_NUMBER(): Numbers drivers within each plate number.



PROOF OF SUCCESSFUL COMPILATION



Query USER\_OBJECTS for STATUS = 'VALID' and save the screenshot in the screenshots folder.



NAMING CONVENTIONS



Procedures: prc\_<action>

Functions: fn\_<calc>

Packages: pkg\_<domain>

Cursors: cur\_<description>

Variables: v\_<name>

Parameters: p\_<name>

Constants: c\_<NAME>

Exceptions: e\_<description>

