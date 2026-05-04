/* 
================================================================================
DATABASE MANAGEMENT SYSTEM (DBMS) PROJECT
TOPIC: BLOOD DONATION CAMP MANAGEMENT SYSTEM
RDBMS: ORACLE SQL & PL/SQL
================================================================================
This script contains:
1. Database Schema
2. Relationships
3. Sample Data
4. PL/SQL Components
5. Transactions
6. Queries
================================================================================
*/

SET SERVEROUTPUT ON;

/* 
--------------------------------------------------------------------------------
1 & 2. DATABASE SCHEMA & RELATIONSHIPS
--------------------------------------------------------------------------------
*/

-- Drop existing tables to prevent errors on re-runs
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE Donation CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE BloodRequest CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE BloodStock CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE Hospital CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE BloodBank CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE Camp CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE Donor CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

-- Donor Table
CREATE TABLE Donor (
    DonorID INT PRIMARY KEY,
    Name VARCHAR2(100) NOT NULL,
    BloodGroup VARCHAR2(5) CHECK (BloodGroup IN ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-')),
    Age INT CHECK (Age >= 18 AND Age <= 65),
    Weight DECIMAL(5,2) CHECK (Weight >= 50),
    Contact VARCHAR2(15) UNIQUE NOT NULL,
    Address VARCHAR2(255),
    LastDonationDate DATE
);

-- Camp Table
CREATE TABLE Camp (
    CampID INT PRIMARY KEY,
    CampName VARCHAR2(150) NOT NULL,
    Location VARCHAR2(150) NOT NULL,
    CampDate DATE NOT NULL,
    Organizer VARCHAR2(100),
    Contact VARCHAR2(15)
);

-- BloodBank Table
CREATE TABLE BloodBank (
    BankID INT PRIMARY KEY,
    Name VARCHAR2(150) NOT NULL,
    Location VARCHAR2(150) NOT NULL,
    Contact VARCHAR2(15)
);

-- Hospital Table
CREATE TABLE Hospital (
    HospitalID INT PRIMARY KEY,
    Name VARCHAR2(150) NOT NULL,
    Location VARCHAR2(150) NOT NULL,
    Contact VARCHAR2(15)
);

-- BloodStock Table (One-to-Many with BloodBank)
CREATE TABLE BloodStock (
    StockID INT PRIMARY KEY,
    BloodGroup VARCHAR2(5) CHECK (BloodGroup IN ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-')),
    Quantity INT CHECK (Quantity >= 0),
    ExpiryDate DATE NOT NULL,
    BankID INT,
    FOREIGN KEY (BankID) REFERENCES BloodBank(BankID)
);

-- BloodRequest Table (One-to-Many with Hospital)
CREATE TABLE BloodRequest (
    RequestID INT PRIMARY KEY,
    HospitalID INT,
    BloodGroup VARCHAR2(5) CHECK (BloodGroup IN ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-')),
    Quantity INT CHECK (Quantity > 0),
    RequestDate DATE NOT NULL,
    Status VARCHAR2(20) DEFAULT 'Pending' CHECK (Status IN ('Pending', 'Approved', 'Rejected', 'Fulfilled')),
    FOREIGN KEY (HospitalID) REFERENCES Hospital(HospitalID)
);

-- Donation Table (Many-to-Many relationship between Donor and Camp)
CREATE TABLE Donation (
    DonationID INT PRIMARY KEY,
    DonorID INT,
    CampID INT,
    BankID INT,
    DonationDate DATE NOT NULL,
    Quantity INT CHECK (Quantity > 0),
    FOREIGN KEY (DonorID) REFERENCES Donor(DonorID),
    FOREIGN KEY (CampID) REFERENCES Camp(CampID),
    FOREIGN KEY (BankID) REFERENCES BloodBank(BankID)
);

/* 
--------------------------------------------------------------------------------
3. SAMPLE DATA
--------------------------------------------------------------------------------
*/

-- Insert into BloodBank (10 records)
INSERT INTO BloodBank VALUES (1, 'Apollo Blood Bank', 'New Delhi', '9876543210');
INSERT INTO BloodBank VALUES (2, 'Indian Red Cross', 'Mumbai', '9876543211');
INSERT INTO BloodBank VALUES (3, 'Rotary Blood Center', 'Bangalore', '9876543212');
INSERT INTO BloodBank VALUES (4, 'Lions Blood Bank', 'Chennai', '9876543213');
INSERT INTO BloodBank VALUES (5, 'Sanjeevani Blood Bank', 'Hyderabad', '9876543214');
INSERT INTO BloodBank VALUES (6, 'Fortis Blood Fund', 'Kolkata', '9876543215');
INSERT INTO BloodBank VALUES (7, 'Max Blood Centre', 'Pune', '9876543216');
INSERT INTO BloodBank VALUES (8, 'Care Blood Network', 'Ahmedabad', '9876543217');
INSERT INTO BloodBank VALUES (9, 'LifeLine Blood Bank', 'Jaipur', '9876543218');
INSERT INTO BloodBank VALUES (10, 'Regional Blood Centre', 'Lucknow', '9876543219');

-- Insert into Hospital (10 records)
INSERT INTO Hospital VALUES (1, 'AIIMS', 'New Delhi', '8765432100');
INSERT INTO Hospital VALUES (2, 'Tata Memorial', 'Mumbai', '8765432101');
INSERT INTO Hospital VALUES (3, 'NIMHANS', 'Bangalore', '8765432102');
INSERT INTO Hospital VALUES (4, 'Apollo Hospital', 'Chennai', '8765432103');
INSERT INTO Hospital VALUES (5, 'KIMS Hospital', 'Hyderabad', '8765432104');
INSERT INTO Hospital VALUES (6, 'CMRI Hospital', 'Kolkata', '8765432105');
INSERT INTO Hospital VALUES (7, 'Ruby Hall Clinic', 'Pune', '8765432106');
INSERT INTO Hospital VALUES (8, 'Civil Hospital', 'Ahmedabad', '8765432107');
INSERT INTO Hospital VALUES (9, 'SMS Hospital', 'Jaipur', '8765432108');
INSERT INTO Hospital VALUES (10, 'KGMU', 'Lucknow', '8765432109');

-- Insert into Camp (10 records)
INSERT INTO Camp VALUES (1, 'Republic Day Drive', 'Connaught Place', TO_DATE('2023-01-26', 'YYYY-MM-DD'), 'Lions Club', '7654321000');
INSERT INTO Camp VALUES (2, 'Summer Save Life', 'Shivaji Park', TO_DATE('2023-05-15', 'YYYY-MM-DD'), 'Rotary India', '7654321001');
INSERT INTO Camp VALUES (3, 'Tech Park Camp', 'Electronic City', TO_DATE('2023-09-10', 'YYYY-MM-DD'), 'Infosys CSR', '7654321002');
INSERT INTO Camp VALUES (4, 'Diwali Mega Drive', 'T Nagar', TO_DATE('2023-11-05', 'YYYY-MM-DD'), 'Chennai NGO', '7654321003');
INSERT INTO Camp VALUES (5, 'University Drive', 'Osmania Campus', TO_DATE('2024-01-20', 'YYYY-MM-DD'), 'Student Union', '7654321004');
INSERT INTO Camp VALUES (6, 'Heroes Camp', 'Lalbazar Police HQ', TO_DATE('2024-02-14', 'YYYY-MM-DD'), 'Kolkata Police', '7654321005');
INSERT INTO Camp VALUES (7, 'Corporate Drive', 'Hinjewadi IT Park', TO_DATE('2024-03-22', 'YYYY-MM-DD'), 'TCS CSR', '7654321006');
INSERT INTO Camp VALUES (8, 'Community Health Day', 'Vastrapur Lake', TO_DATE('2024-04-07', 'YYYY-MM-DD'), 'Gujarat Health Board', '7654321007');
INSERT INTO Camp VALUES (9, 'Youth Blood Drive', 'Malviya Nagar', TO_DATE('2024-05-18', 'YYYY-MM-DD'), 'Jaipur Youth Club', '7654321008');
INSERT INTO Camp VALUES (10, 'Independence Day Camp', 'Hazratganj', TO_DATE('2024-08-15', 'YYYY-MM-DD'), 'UP Govt', '7654321009');

-- Insert into Donor (15 records)
INSERT INTO Donor VALUES (1, 'Rahul Sharma', 'O+', 30, 75, '9998887771', '12 MG Road, Delhi', TO_DATE('2023-01-15', 'YYYY-MM-DD'));
INSERT INTO Donor VALUES (2, 'Priya Singh', 'A-', 25, 60, '9998887772', '45 Andheri West, Mumbai', TO_DATE('2023-02-20', 'YYYY-MM-DD'));
INSERT INTO Donor VALUES (3, 'Amit Patel', 'B+', 40, 85, '9998887773', '78 Kormangala, Bangalore', TO_DATE('2023-03-10', 'YYYY-MM-DD'));
INSERT INTO Donor VALUES (4, 'Sneha Reddy', 'AB+', 22, 55, '9998887774', '32 Anna Salai, Chennai', TO_DATE('2023-04-05', 'YYYY-MM-DD'));
INSERT INTO Donor VALUES (5, 'Vikram Singh', 'O-', 35, 78, '9998887775', '65 Banjara Hills, Hyderabad', TO_DATE('2023-05-12', 'YYYY-MM-DD'));
INSERT INTO Donor VALUES (6, 'Anjali Das', 'A+', 28, 62, '9998887776', '98 Salt Lake, Kolkata', TO_DATE('2023-06-18', 'YYYY-MM-DD'));
INSERT INTO Donor VALUES (7, 'Ravi Kumar', 'B-', 45, 90, '9998887777', '14 Koregaon Park, Pune', TO_DATE('2023-07-22', 'YYYY-MM-DD'));
INSERT INTO Donor VALUES (8, 'Kavita Desai', 'AB-', 32, 65, '9998887778', '25 CG Road, Ahmedabad', TO_DATE('2023-08-30', 'YYYY-MM-DD'));
INSERT INTO Donor VALUES (9, 'Suresh Verma', 'O+', 29, 80, '9998887779', '36 Tonk Road, Jaipur', TO_DATE('2023-09-14', 'YYYY-MM-DD'));
INSERT INTO Donor VALUES (10, 'Pooja Gupta', 'A+', 38, 70, '9998887780', '15 Gomti Nagar, Lucknow', TO_DATE('2023-10-25', 'YYYY-MM-DD'));
INSERT INTO Donor VALUES (11, 'Manish Tiwari', 'B+', 50, 82, '9998887781', '75 Vasant Kunj, Delhi', TO_DATE('2023-11-05', 'YYYY-MM-DD'));
INSERT INTO Donor VALUES (12, 'Neha Agarwal', 'AB+', 27, 58, '9998887782', '95 Bandra, Mumbai', TO_DATE('2023-12-12', 'YYYY-MM-DD'));
INSERT INTO Donor VALUES (13, 'Arjun Nair', 'O-', 33, 76, '9998887783', '35 Indiranagar, Bangalore', TO_DATE('2024-01-08', 'YYYY-MM-DD'));
INSERT INTO Donor VALUES (14, 'Kirti Mehta', 'A-', 31, 64, '9998887784', '85 OMR, Chennai', TO_DATE('2024-02-15', 'YYYY-MM-DD'));
INSERT INTO Donor VALUES (15, 'Karan Yadav', 'O+', 26, 72, '9998887785', '45 Jubilee Hills, Hyderabad', TO_DATE('2024-03-20', 'YYYY-MM-DD'));

-- Insert into BloodStock (10 records)
INSERT INTO BloodStock VALUES (1, 'O+', 10, TO_DATE('2024-06-30', 'YYYY-MM-DD'), 1);
INSERT INTO BloodStock VALUES (2, 'A-', 5, TO_DATE('2024-07-15', 'YYYY-MM-DD'), 2);
INSERT INTO BloodStock VALUES (3, 'B+', 8, TO_DATE('2024-06-25', 'YYYY-MM-DD'), 3);
INSERT INTO BloodStock VALUES (4, 'AB+', 3, TO_DATE('2024-07-05', 'YYYY-MM-DD'), 4);
INSERT INTO BloodStock VALUES (5, 'O-', 12, TO_DATE('2024-06-20', 'YYYY-MM-DD'), 5);
INSERT INTO BloodStock VALUES (6, 'A+', 15, TO_DATE('2024-07-10', 'YYYY-MM-DD'), 6);
INSERT INTO BloodStock VALUES (7, 'B-', 4, TO_DATE('2024-06-28', 'YYYY-MM-DD'), 7);
INSERT INTO BloodStock VALUES (8, 'AB-', 2, TO_DATE('2024-07-01', 'YYYY-MM-DD'), 8);
INSERT INTO BloodStock VALUES (9, 'O+', 20, TO_DATE('2024-06-18', 'YYYY-MM-DD'), 9);
INSERT INTO BloodStock VALUES (10, 'A+', 10, TO_DATE('2024-07-20', 'YYYY-MM-DD'), 10);

-- Insert into BloodRequest (10 records)
INSERT INTO BloodRequest VALUES (1, 1, 'O+', 5, TO_DATE('2024-05-01', 'YYYY-MM-DD'), 'Pending');
INSERT INTO BloodRequest VALUES (2, 2, 'A-', 2, TO_DATE('2024-05-02', 'YYYY-MM-DD'), 'Approved');
INSERT INTO BloodRequest VALUES (3, 3, 'B+', 3, TO_DATE('2024-05-03', 'YYYY-MM-DD'), 'Pending');
INSERT INTO BloodRequest VALUES (4, 4, 'AB+', 1, TO_DATE('2024-05-04', 'YYYY-MM-DD'), 'Fulfilled');
INSERT INTO BloodRequest VALUES (5, 5, 'O-', 4, TO_DATE('2024-05-05', 'YYYY-MM-DD'), 'Pending');
INSERT INTO BloodRequest VALUES (6, 6, 'A+', 6, TO_DATE('2024-05-06', 'YYYY-MM-DD'), 'Rejected');
INSERT INTO BloodRequest VALUES (7, 7, 'B-', 2, TO_DATE('2024-05-07', 'YYYY-MM-DD'), 'Pending');
INSERT INTO BloodRequest VALUES (8, 8, 'AB-', 1, TO_DATE('2024-05-08', 'YYYY-MM-DD'), 'Fulfilled');
INSERT INTO BloodRequest VALUES (9, 9, 'O+', 8, TO_DATE('2024-05-09', 'YYYY-MM-DD'), 'Pending');
INSERT INTO BloodRequest VALUES (10, 10, 'A+', 4, TO_DATE('2024-05-10', 'YYYY-MM-DD'), 'Approved');

-- Commit sample data
COMMIT;

/* 
--------------------------------------------------------------------------------
4. PL/SQL COMPONENTS
--------------------------------------------------------------------------------
*/

-- a) Trigger: Automatically update BloodStock after a donation is inserted
CREATE OR REPLACE TRIGGER trg_after_donation
AFTER INSERT ON Donation
FOR EACH ROW
DECLARE
    v_donor_bg Donor.BloodGroup%TYPE;
    v_count INT;
BEGIN
    -- Get the blood group of the donor
    SELECT BloodGroup INTO v_donor_bg FROM Donor WHERE DonorID = :NEW.DonorID;
    
    -- Check if stock exists for this Bank and Blood Group
    SELECT COUNT(*) INTO v_count FROM BloodStock WHERE BankID = :NEW.BankID AND BloodGroup = v_donor_bg;
    
    IF v_count > 0 THEN
        -- Update existing stock
        UPDATE BloodStock
        SET Quantity = Quantity + :NEW.Quantity
        WHERE BankID = :NEW.BankID AND BloodGroup = v_donor_bg;
    ELSE
        -- Insert new stock entry (assuming 35 days expiry for whole blood)
        INSERT INTO BloodStock (StockID, BloodGroup, Quantity, ExpiryDate, BankID)
        VALUES ((SELECT NVL(MAX(StockID), 0) + 1 FROM BloodStock), v_donor_bg, :NEW.Quantity, :NEW.DonationDate + 35, :NEW.BankID);
    END IF;
    
    -- Automatically update Donor's last donation date
    UPDATE Donor SET LastDonationDate = :NEW.DonationDate WHERE DonorID = :NEW.DonorID;
END;
/

-- Insert into Donation (10 records - this will trigger trg_after_donation)
INSERT INTO Donation VALUES (1, 1, 1, 1, TO_DATE('2024-05-11', 'YYYY-MM-DD'), 1);
INSERT INTO Donation VALUES (2, 2, 2, 2, TO_DATE('2024-05-12', 'YYYY-MM-DD'), 1);
INSERT INTO Donation VALUES (3, 3, 3, 3, TO_DATE('2024-05-13', 'YYYY-MM-DD'), 1);
INSERT INTO Donation VALUES (4, 4, 4, 4, TO_DATE('2024-05-14', 'YYYY-MM-DD'), 1);
INSERT INTO Donation VALUES (5, 5, 5, 5, TO_DATE('2024-05-15', 'YYYY-MM-DD'), 1);
INSERT INTO Donation VALUES (6, 6, 6, 6, TO_DATE('2024-05-16', 'YYYY-MM-DD'), 1);
INSERT INTO Donation VALUES (7, 7, 7, 7, TO_DATE('2024-05-17', 'YYYY-MM-DD'), 1);
INSERT INTO Donation VALUES (8, 8, 8, 8, TO_DATE('2024-05-18', 'YYYY-MM-DD'), 1);
INSERT INTO Donation VALUES (9, 9, 9, 9, TO_DATE('2024-05-19', 'YYYY-MM-DD'), 1);
INSERT INTO Donation VALUES (10, 10, 10, 10, TO_DATE('2024-05-20', 'YYYY-MM-DD'), 1);

COMMIT;


-- b) Stored Procedure: Process a blood request and reduce stock
CREATE OR REPLACE PROCEDURE Process_Blood_Request (
    p_RequestID IN INT
)
IS
    v_req_bg VARCHAR2(5);
    v_req_qty INT;
    v_status VARCHAR2(20);
    v_total_stock INT;
    v_stock_id INT;
BEGIN
    -- Get request details
    SELECT BloodGroup, Quantity, Status INTO v_req_bg, v_req_qty, v_status
    FROM BloodRequest WHERE RequestID = p_RequestID;
    
    IF v_status = 'Pending' THEN
        -- Check total available stock across all banks for this blood group
        SELECT NVL(SUM(Quantity), 0) INTO v_total_stock 
        FROM BloodStock WHERE BloodGroup = v_req_bg;
        
        IF v_total_stock >= v_req_qty THEN
            -- Deduct from stock (simplified: deducts from the bank with max quantity)
            SELECT StockID INTO v_stock_id FROM (
                SELECT StockID FROM BloodStock 
                WHERE BloodGroup = v_req_bg AND Quantity >= v_req_qty
                ORDER BY Quantity DESC
            ) WHERE ROWNUM = 1;
            
            UPDATE BloodStock 
            SET Quantity = Quantity - v_req_qty 
            WHERE StockID = v_stock_id;

            -- Update request status
            UPDATE BloodRequest SET Status = 'Fulfilled' WHERE RequestID = p_RequestID;
            
            DBMS_OUTPUT.PUT_LINE('SUCCESS: Request ' || p_RequestID || ' fulfilled. Stock deducted from StockID ' || v_stock_id);
        ELSE
            UPDATE BloodRequest SET Status = 'Rejected' WHERE RequestID = p_RequestID;
            DBMS_OUTPUT.PUT_LINE('FAILED: Request ' || p_RequestID || ' rejected due to insufficient stock.');
        END IF;
    ELSE
        DBMS_OUTPUT.PUT_LINE('INFO: Request ' || p_RequestID || ' is already processed (Status: ' || v_status || ').');
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('ERROR: Request ID ' || p_RequestID || ' not found or insufficient stock in a single bank.');
END;
/

-- Test the Procedure
BEGIN
    Process_Blood_Request(1); -- Should fulfill or reject based on stock
END;
/


-- c) Function: Calculate total blood stock for a specific blood group
CREATE OR REPLACE FUNCTION Get_Total_Stock (
    p_BloodGroup IN VARCHAR2
) RETURN INT 
IS
    v_total INT;
BEGIN
    SELECT NVL(SUM(Quantity), 0) INTO v_total
    FROM BloodStock
    WHERE BloodGroup = p_BloodGroup;
    
    RETURN v_total;
END;
/

-- Test the Function
DECLARE
    v_stock INT;
BEGIN
    v_stock := Get_Total_Stock('O+');
    DBMS_OUTPUT.PUT_LINE('--------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('Total Stock for O+: ' || v_stock || ' units');
    DBMS_OUTPUT.PUT_LINE('--------------------------------------------------');
END;
/

/* 
--------------------------------------------------------------------------------
5. TRANSACTIONS
Demonstrating COMMIT, SAVEPOINT, and ROLLBACK
--------------------------------------------------------------------------------
*/

-- Start a transaction to demonstrate concepts
INSERT INTO Hospital VALUES (99, 'Test Hospital', 'Test Loc', '9999999999');
COMMIT; -- Saves the hospital insertion permanently

INSERT INTO BloodRequest VALUES (99, 99, 'O+', 5, SYSDATE, 'Pending');
SAVEPOINT sp_before_update; -- Create a savepoint before risky changes

UPDATE BloodRequest SET Quantity = 100 WHERE RequestID = 99;

-- Realized 100 is wrong, rolling back to the savepoint
ROLLBACK TO sp_before_update;

-- The quantity is now back to 5. We can proceed to delete the test data.
DELETE FROM BloodRequest WHERE RequestID = 99;
DELETE FROM Hospital WHERE HospitalID = 99;
COMMIT; -- Final state saved, keeping database clean

/* 
--------------------------------------------------------------------------------
6. QUERIES
Basic, Joins, Aggregates, Nested Queries
--------------------------------------------------------------------------------
*/

-- 1. Basic Query: Find all O+ blood donors older than 25
SELECT Name, BloodGroup, Age 
FROM Donor 
WHERE BloodGroup = 'O+' AND Age > 25 
ORDER BY Age DESC;

-- 2. Join Query: View all donations with donor and camp names
SELECT d.Name AS Donor_Name, d.BloodGroup, c.CampName, don.DonationDate, don.Quantity
FROM Donation don
INNER JOIN Donor d ON don.DonorID = d.DonorID
LEFT JOIN Camp c ON don.CampID = c.CampID;

-- 3. Aggregate Function: View total blood stock per blood group
SELECT BloodGroup, SUM(Quantity) as Total_Stock, COUNT(*) as Stock_Batches
FROM BloodStock
GROUP BY BloodGroup
ORDER BY Total_Stock DESC;

-- 4. Nested Query: Find hospitals that currently have pending blood requests
SELECT Name, Location, Contact 
FROM Hospital 
WHERE HospitalID IN (
    SELECT HospitalID 
    FROM BloodRequest 
    WHERE Status = 'Pending'
);

-- 5. Simple Query
SELECT Name, Contact, BloodGroup FROM Donor WHERE BloodGroup = 'AB+';

-- END OF SCRIPT
