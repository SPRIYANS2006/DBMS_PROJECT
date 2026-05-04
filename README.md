# Blood Donation Camp Management System

## Project Overview
This project is a Database Management System (DBMS) designed to manage blood donation camps, donors, blood banks, hospitals, and blood stock. It utilizes Oracle SQL and PL/SQL for schema creation, constraints, sample data population, and procedural logic such as triggers and functions.

## Team Members
* **Kartik Arora** (1024030963)
* **Priyanshu Soni** (1024030032)
* **Vishavjit Singh** (1024030401)

## ER Diagram
```mermaid
erDiagram
    DONOR {
        int DonorID PK
        varchar Name
        varchar BloodGroup
        int Age
        decimal Weight
        varchar Contact
        varchar Address
        date LastDonationDate
    }
    CAMP {
        int CampID PK
        varchar CampName
        varchar Location
        date CampDate
        varchar Organizer
        varchar Contact
    }
    BLOOD_BANK {
        int BankID PK
        varchar Name
        varchar Location
        varchar Contact
    }
    HOSPITAL {
        int HospitalID PK
        varchar Name
        varchar Location
        varchar Contact
    }
    BLOOD_STOCK {
        int StockID PK
        varchar BloodGroup
        int Quantity
        date ExpiryDate
        int BankID FK
    }
    BLOOD_REQUEST {
        int RequestID PK
        int HospitalID FK
        varchar BloodGroup
        int Quantity
        date RequestDate
        varchar Status
    }
    DONATION {
        int DonationID PK
        int DonorID FK
        int CampID FK
        int BankID FK
        date DonationDate
        int Quantity
    }

    BLOOD_BANK ||--o{ BLOOD_STOCK : "manages (0 or more)"
    HOSPITAL ||--o{ BLOOD_REQUEST : "makes (0 or more)"
    DONOR ||--o{ DONATION : "contributes (0 or more)"
    CAMP ||--o{ DONATION : "hosts (0 or more)"
    BLOOD_BANK ||--o{ DONATION : "receives (0 or more)"
```

## Repository Structure
- `dbms_blood_donation_oracle.sql`: The complete Oracle SQL and PL/SQL script containing the schema, data, triggers, functions, and queries.

## Setup Instructions
1. Open Oracle SQL Developer, APEX, or SQL*Plus.
2. Execute the `dbms_blood_donation_oracle.sql` script to automatically drop existing tables, recreate the schema, insert sample data, and initialize the PL/SQL components.
