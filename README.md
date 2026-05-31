# SQL Data Cleaning Project

## Table of Contents

- [Overview](#overview)
- [Data Problems Identified](#data-problems-identified)
- [Project Workflow](#project-workflow)
- [Tools and SQL Features Used](#tools-and-sql-features-used)
- [Data Cleaning Process](#data-cleaning-process)
  - [Database Creation and Data Inspection](#database-creation-and-data-inspection)
  - [Create Backup Cleaning Table](#create-backup-cleaning-table)
  - [Transaction Safety Using BEGIN COMMIT and ROLLBACK](#transaction-safety-using-begin-commit-and-rollback)
  - [Text Cleaning and Standardization](#text-cleaning-and-standardization)
  - [Service Feedback Standardization](#service-feedback-standardization)
  - [Date Format Conversion](#date-format-conversion)
  - [Address Column Splitting](#address-column-splitting)
  - [Preferred Contact Creation](#preferred-contact-creation)
  - [Duplicate Detection and Removal](#duplicate-detection-and-removal)
  - [Final Validation Check](#final-validation-check)
- [SQL Concepts Demonstrated](#sql-concepts-demonstrated)
- [Final Result](#final-result)
- [Author](#author)

---

# Overview

This project demonstrates a complete SQL data cleaning workflow using MySQL on a customer survey dataset.

Before starting the cleaning process, the dataset was explored carefully to understand:

- what type of problems existed
- which columns required cleaning
- what transformations would be needed
- how duplicate records should be handled
- which SQL functions would be useful

The cleaning process was planned step-by-step before applying updates to the dataset.

During initial exploration, several data quality problems were identified:

- inconsistent text formatting
- leading and trailing spaces
- mixed feedback category names
- dates stored as text datatype
- duplicate survey records
- incomplete customer contact information
- unstructured address column
- inconsistent capitalization

To safely clean the data:

- a separate cleaning table was created
- transaction control statements (`BEGIN`, `COMMIT`, `ROLLBACK`) were used
- updates were verified before making permanent changes

The objective of this project was to transform raw survey data into a clean, structured, and analysis-ready dataset suitable for:

- reporting
- dashboard creation
- business analytics
- Power BI visualization

---

# Data Problems Identified

After inspecting the dataset, the following issues were found:

| Problem | Example |
|---|---|
| Extra spaces | `" YES "` |
| Mixed capitalization | `"good"`, `"GOOD"`, `"Good"` |
| Inconsistent feedback labels | `"great service"` vs `"excellent"` |
| Dates stored as text | `"25-04-2025"` |
| Duplicate survey entries | repeated customer submissions |
| Combined address field | street, city, state in one column |
| Missing contact details | blank email or phone |

---

# Project Workflow

1. Create database and inspect dataset  
2. Create backup cleaning table  
3. Perform safe updates using transactions  
4. Clean and standardize text columns  
5. Standardize feedback categories  
6. Convert text dates into DATE datatype  
7. Split address column into multiple fields  
8. Handle missing contact values  
9. Detect and remove duplicates  
10. Perform final validation checks  

---

# Tools and SQL Features Used

- MySQL
- Window Functions
- CTEs
- Transaction Control
- String Functions
- Date Functions
- NULL Handling Functions

---

# Data Cleaning Process

## Database Creation and Data Inspection

Created database and inspected total records before cleaning.

Used:

- `CREATE DATABASE`
- `COUNT()`
- `SELECT`

Purpose:

- understand dataset size
- inspect raw data quality

---

## Create Backup Cleaning Table

A duplicate cleaning table (`data_clean`) was created from the original survey table.

Purpose:

- avoid modifying raw dataset
- safely perform transformations

---

## Transaction Safety Using BEGIN COMMIT and ROLLBACK

Transaction control statements were used before permanent updates.

Used:

- `BEGIN`
- `COMMIT`
- `ROLLBACK`

Purpose:

- test updates safely
- verify cleaning results
- undo changes if required

Workflow:

1. Start transaction using `BEGIN`  
2. Run update query  
3. Verify results using `SELECT`  
4. Save permanently using `COMMIT`  
5. Or undo changes using `ROLLBACK`

---

## Text Cleaning and Standardization

Used:

- `TRIM()`
- `UPPER()`

Columns cleaned:

- `rewards_member`
- `freetext_response`

Purpose:

- remove extra spaces
- standardize formatting
- improve consistency

---

## Service Feedback Standardization

Used:

- `CASE WHEN`
- `LOWER()`
- `LIKE`

Feedback values were standardized into:

- EXCELLENT
- GOOD
- AVERAGE
- POOR

Purpose:

- combine similar feedback labels
- improve category consistency

---

## Date Format Conversion

Used:

- `STR_TO_DATE()`
- `ALTER TABLE MODIFY`

Purpose:

- convert text dates into SQL DATE datatype
- enable filtering and time analysis

---

## Address Column Splitting

Used:

- `SUBSTRING_INDEX()`

Created new columns:

- street
- city
- state

Purpose:

- structure location data properly
- improve analysis capability

---

## Preferred Contact Creation

Used:

- `COALESCE()`
- `NULLIF()`

Logic:

1. Use email if available  
2. Otherwise use phone number  
3. Otherwise assign `"No Contact"`

Purpose:

- simplify customer contact handling

---

## Duplicate Detection and Removal

Used:

- `COUNT() OVER()`
- `ROW_NUMBER() OVER()`
- Window Functions
- CTEs

A surrogate key (`survey_id`) was created to uniquely identify rows before deletion.

Duplicate records were detected based on:

- customer_id
- address
- survey_date
- survey_time

Purpose:

- remove repeated records
- retain latest survey entry

---

## Final Validation Check

Final checks were performed using:

- `COUNT(*)`
- `COUNT(DISTINCT customer_id)`

Purpose:

- validate cleaned dataset
- confirm duplicate removal success

---

# SQL Concepts Demonstrated

- Data Cleaning
- Data Standardization
- Transaction Control
- Window Functions
- CTEs
- NULL Handling
- Duplicate Removal
- String Manipulation
- Date Conversion
- Data Transformation

---

# Final Result

The raw customer survey dataset was successfully cleaned and transformed into an analysis-ready dataset.

After cleaning:

- text values became standardized
- dates were converted properly
- duplicate records were removed
- missing contact information was handled
- address data became structured
- feedback categories became consistent

The cleaned dataset is now suitable for:

- Power BI dashboards
- reporting
- analytics
- business insights

---

# Author

Hitesh  
M.Sc. Statistics & Operational Research