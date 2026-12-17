

MOTOFUEL TRACKER

Name: Ishimwe Gad
Student ID: 29062
Group: I
Course: INSY 8311 - Database Development with PL/SQL
Instructor: Eric Maniraguha
PDB Name: ISHIMWE_29062_GAD_MOTOFUEL_DB

PROBLEM AND OBJECTIVES

Problem Statement
Motorbike taxi drivers in Kigali lack a structured way to track their daily fuel costs, maintenance expenses, and actual net income. Research indicates that approximately 20% of their potential income is lost to untracked daily expenses, leading to chronic financial instability.

Main Objective
Build an Oracle PL/SQL database application to track, analyze, and report moto taxi earnings against expenses.

Specific Objectives

Record daily rides, fuel purchases, and maintenance in a normalized Oracle database.
Calculate daily profit using PL/SQL functions.
Automatically flag consecutive loss-making days using database triggers.
Provide a live Power BI dashboard for financial visibility.
DATA SOURCE

Dataset: NYC Yellow Taxi Trip Data (Kaggle)
Licence: CC0 (Public Domain)
Size: 500 records, 7 columns
Dataset Link: https://www.kaggle.com/datasets/elemento/nyc-yellow-taxi-trip-data
Dataset Card: data/dataset_card.md

BUSINESS PROCESS

Modeling Tool: diagrams.net (Draw.io)
Published Diagram: PASTE_YOUR_DRAWIO_LINK_HERE
Supporting Explanation: docs/business_process/business_process_explanation.pdf

DATABASE DESIGN

ERD: docs/design/erd.png
Data Dictionary: docs/design/data_dictionary.md
Normalization: docs/design/normalization.md

Final Tables (Third Normal Form)
DRIVERS (driver_id, driver_name, driver_phone)
VEHICLES (plate_number, driver_id)
TRIPS (trip_id, plate_number, pickup_date, fare_amount)
FUEL_PURCHASES (fuel_id, plate_number, fuel_date, fuel_cost)

HOW TO RUN

Notes
Use the full absolute path enclosed in quotation marks, for example:
@"C:\Users\Lenovo\OneDrive\Desktop\ishimwe_29062_motoFuelTracker\database\ddl\01_create_tables.sql"

If you see ORA-00955: name is already used, this is expected. It means the objects already exist from a previous run.

Step 1: Create the PDB
Run the following scripts in order:

@"C:\Users\Lenovo\OneDrive\Desktop\ishimwe_29062_motoFuelTracker\database\setup\01_create_pdb.sql"
@"C:\Users\Lenovo\OneDrive\Desktop\ishimwe_29062_motoFuelTracker\database\setup\02_create_user.sql"
@"C:\Users\Lenovo\OneDrive\Desktop\ishimwe_29062_motoFuelTracker\database\setup\03_tablespaces.sql"
@"C:\Users\Lenovo\OneDrive\Desktop\ishimwe_29062_motoFuelTracker\database\setup\04_archive_log.sql"
@"C:\Users\Lenovo\OneDrive\Desktop\ishimwe_29062_motoFuelTracker\database\setup\05_verify.sql"