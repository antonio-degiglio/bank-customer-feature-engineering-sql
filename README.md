# Bank Customer Feature Engineering with SQL

## Project Overview

This project focuses on customer analysis in a banking database.

The main goal is to build a denormalized feature table at `id_cliente` level, starting from a relational database with normalized tables.

The final output of the project is the table `feature_clienti`, created with SQL. This table contains customer features that can be useful for data analysis and for future supervised machine learning models.

This project was developed as part of a SQL master project, with attention to logic, readability, and clear query structure.

## Business / Analytical Goal

The business goal of this project is to transform raw banking data into useful customer-level features.

Starting from customer, account, and transaction tables, the project creates indicators that describe:

- customer age
- total number of incoming and outgoing transactions
- total incoming and outgoing transaction amounts
- number of accounts owned by each customer
- number of accounts by account type
- transaction behavior by account type

These features can be used in future projects for:

- customer segmentation
- churn analysis
- customer behavior analysis
- supervised machine learning models

## Source Database

The source database is composed of five main tables:

- `cliente`: customer personal data
- `conto`: bank accounts linked to customers
- `tipo_conto`: account type description
- `tipo_transazione`: transaction type description and sign
- `transazioni`: transaction records with amount and account reference

The project starts from a normalized database and creates a final denormalized table for customer-level analysis.

## Project Structure

```text
bank-customer-feature-engineering-sql/
├── README.md
├── .gitignore
├── docs/
│   └── traccia_progetto_master.docx
└── sql/
    ├── 01_source_database/
    │   └── db_bancario.sql
    └── 02_feature_engineering/
        └── customer_feature_engineering.sql
```

## Feature Engineering Logic

The SQL project is built with a clear block-based structure.

### Block 1: Customer information
This block creates the basic customer feature:

- `eta`

### Block 2: Global transaction features
This block creates transaction aggregates for each customer:

- number of incoming transactions
- number of outgoing transactions
- total incoming transaction amount
- total outgoing transaction amount

### Block 3: Account aggregates
This block creates account ownership features for each customer:

- total number of accounts
- number of base accounts
- number of business accounts
- number of private accounts
- number of family accounts

### Block 4: Transaction aggregates by account type
This block creates more detailed transaction features for each customer, divided by account type:

- incoming transaction count by account type
- outgoing transaction count by account type
- incoming transaction amount by account type
- outgoing transaction amount by account type

To make the logic cleaner, the script also uses a temporary staging table called `temp_transazioni_arricchite`, which enriches transaction data with customer and account type information before the final aggregations.

## Final Output

The final output of the project is the table:

```sql
feature_clienti
```

This table has one row for each customer (`id_cliente`) and contains all the engineered features created in the previous blocks.

The final table is created with:

- explicit schema definition
- numeric data types for counts and amounts
- primary key on `id_cliente`
- `INSERT INTO ... SELECT ...` logic

This structure makes the final dataset easy to use for analysis and future machine learning tasks.

## How to Run the Project

This project was written and executed in MySQL.

To execute the project, follow these steps:

1. Open your SQL environment and select the `banca` database.
2. Run the source database script:

```sql
sql/01_source_database/db_bancario.sql
```
3. Run the feature engineering script:

```sql
sql/02_feature_engineering/customer_feature_engineering.sql
```
4. Check the final table:

```sql
SELECT *
FROM banca.feature_clienti;
```

The script is re-runnable because it removes old tables and temporary tables before creating new ones.

## Technical Choices

Some technical choices were made to keep the project clear and professional:

- use of **temporary tables** to separate the logic into blocks
- use of a **staging table** for enriched transactions
- use of **COALESCE** to replace missing values with `0`
- use of **ROUND(..., 2)** for final amount fields
- use of an explicit final table schema
- use of a **primary key** on `id_cliente`
- clear naming and linear query flow

Another important choice is that customer age is calculated with the current execution date. This means the feature table is always updated when the script is executed.

## Possible Future Improvements

This project can be improved in future versions.

Possible improvements include:

- adding new customer features
- adding average transaction amount features
- adding transaction frequency features
- adding time-based features
- exporting the final table to CSV for analysis in Python or Power BI
- creating a dashboard based on the final feature table
- using the table as input for a machine learning model

## Skills Demonstrated

This project helped me practice and demonstrate these skills:

- SQL joins
- aggregations with `SUM` and `COUNT`
- `CASE WHEN` logic
- feature engineering with SQL
- denormalization of relational data
- temporary tables
- data preparation for analytics
- creation of a final analytical table
- structured and readable SQL code

## Author

Antonio De Giglio  