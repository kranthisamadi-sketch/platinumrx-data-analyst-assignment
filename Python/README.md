# PlatinumRx Data Analyst Assignment

## Project Structure
- SQL/
  - 01_Hotel_Schema_Setup.sql
  - 02_Hotel_Queries.sql
  - 03_Clinic_Schema_Setup.sql
  - 04_Clinic_Queries.sql
- Spreadsheets/
  - Ticket_Analysis.xlsx
- Python/
  - 01_Time_Converter.py
  - 02_Remove_Duplicates.py

## Approach

### SQL
- Designed hotel and clinic schemas with proper keys.
- Used joins and aggregations to compute bills and revenues.
- Applied window functions (ROW_NUMBER, RANK, DENSE_RANK) for:
  - Latest booking per user.
  - Most/least ordered items per month.
  - Second highest bill per month and per clinic/state.

### Spreadsheets
- Created `ticket` and `feedbacks` sheets in `Ticket_Analysis.xlsx`.
- Used INDEX/MATCH between sheets on `cms_id` to populate `ticket_created_at`.
- Added helper columns:
  - `Same_Day` using `INT(created_at) = INT(closed_at)`.
  - `Same_Hour` using `AND(INT(created_at)=INT(closed_at), HOUR(created_at)=HOUR(closed_at))`.
- Counted outlet-wise tickets created and closed on the same day/hour using PivotTable or COUNTIFS.

### Python
- `01_Time_Converter.py`: Converts minutes to `"X hrs Y minutes"` using integer division and modulo.
- `02_Remove_Duplicates.py`: Removes duplicate characters from a string while preserving order using a simple loop.

## How to Run

1. **SQL**
   - In MySQL Workbench, select the `platinumrx_assignment` database.
   - Run `01_Hotel_Schema_Setup.sql` and `03_Clinic_Schema_Setup.sql` to create tables and insert sample data.
   - Run `02_Hotel_Queries.sql` and `04_Clinic_Queries.sql` to see answers for all questions.

2. **Spreadsheets**
   - Open `Spreadsheets/Ticket_Analysis.xlsx`.
   - Check:
     - `ticket` and `feedbacks` sheets.
     - `ticket_created_at` column filled via INDEX/MATCH.
     - `Same_Day` and `Same_Hour` helper columns and outlet-wise counts.

3. **Python**
   - From `Python` folder:
     - `python 01_Time_Converter.py`
     - `python 02_Remove_Duplicates.py`