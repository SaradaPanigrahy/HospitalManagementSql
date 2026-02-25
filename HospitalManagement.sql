CREATE DATABASE HospitalManagement;
USE HospitalManagement;
CREATE TABLE patient(
PatientID INT PRIMARY KEY,
PatientName VARCHAR(30),
Phone VARCHAR(10) UNIQUE,
Email VARCHAR(50) UNIQUE
);
INSERT INTO Patient VALUES
(101,'Sarada Panigrahy','9000000001','sarada@gmail.com'),
(102,'Sneha Das','9000000002','sneha@gmail.com'),
(103,'Saloni Mishra','9000000003','saloni@gmail.com'),
(104,'Sara Khan','9000000004','sara@gmail.com'),
(105,'Nehal Mehta','9000000005','nehal@gmail.com');

CREATE TABLE Specialization(
SpecializationID INT PRIMARY KEY,
SpecializationName VARCHAR(30)
);
INSERT INTO Specialization VALUES
(1,'Cardiology'),(2,'Dentistry'),(3,'Orthopedics');

CREATE TABLE Doctor(
DoctorID INT PRIMARY KEY,
DoctorName VARCHAR(30),
SpecializationID INT,
FOREIGN KEY (SpecializationID) REFERENCES Specialization(SpecializationID)
);
INSERT INTO Doctor VALUES
(201,'Dr Nehal',1),(202,'Dr Priya',2),(203,'Dr Kabir',3),(204,'Dr Sonali',2);

CREATE TABLE Appointment(
AppointmentID INT PRIMARY KEY,
PatientID INT,
DoctorID INT,
AppointmentDate DATE NOT NULL,
FOREIGN KEY (PatientID)REFERENCES Patient(PatientID),
FOREIGN KEY (DoctorID)REFERENCES Doctor(DoctorID)
);
INSERT INTO Appointment VALUES
(301,101,201,'2026-02-01'),(302,102,202,'2026-02-02'),(303,103,203,'2026-02-03'),
(304,104,201,'2026-02-04'),(305,105,204,'2026-02-05'),(306,101,202,'2026-02-10');

CREATE TABLE Treatment(
TreatID INT PRIMARY KEY,
TreatmentName VARCHAR(50),
Cost DECIMAL(10,2) CHECK(Cost>0)
);
INSERT INTO Treatment VALUES
(401,'Heart Checkup',5000),(402,'Tooth Filling',2000),(403,'Knee Therapy',7000),(404,'Teeth Cleaning',1500);

CREATE TABLE Billing(
	BillingID INT PRIMARY KEY,
    AppointmentID INT,
    TreatID INT,
    Amount DECIMAL(10,2) CHECK(Amount>0),
   InsuranceCovered DECIMAL(10,2),
	FOREIGN KEY (AppointmentID)REFERENCES Appointment(AppointmentID), 
   FOREIGN KEY (TreatID)REFERENCES Treatment(TreatID)
);
INSERT INTO Billing VALUES
(501,301,401,5000,2000),(502,302,402,2000,0),(503,303,403,7000,3000),
(504,304,401,5000,1000),(505,305,404,1500,0),(506,306,402,2000,500);

CREATE TABLE InsuranceProviders(
InsuranceID INT PRIMARY KEY,
ProviderName VARCHAR(30)
);

SELECT P.PatientName,D.DoctorName,S.SpecializationName,T.TreatmentName,
A.AppointmentDate,B.Amount,B.InsuranceCovered,(B.Amount-IFNULL(B.InsuranceCovered,0))AS FinalPayable
FROM Billing B 
JOIN Appointment A ON B.AppointmentID=A.AppointmentID
JOIN Patient P ON  A.PatientID=P.PatientID
JOIN Doctor D ON A.DoctorID=D.DoctorID
JOIN Specialization S ON D.SpecializationID=S.SpecializationID
JOIN Treatment T ON B.TreatID=T.TreatID;

SELECT D.DoctorName,SUM(B.Amount)AS TotalRevenue
FROM Doctor D
JOIN Appointment A ON D.DoctorID=A.DoctorID
JOIN Billing B ON A.AppointmentID=B.AppointmentID
GROUP BY D.DoctorName
ORDER BY TotalRevenue DESC
LIMIT 3;

SELECT P.PatientName,SUM((B.Amount-IFNULL(B.InsuranceCovered,0)))AS FinalPayable,
CASE
WHEN SUM(B.Amount-IFNULL(B.InsuranceCovered,0))>0
THEN 'Pending'
ELSE 'Paid'
END AS PaymentStatus
FROM Patient P
JOIN Appointment A ON P.PatientID=A.PatientID
JOIN Billing B ON A.AppointmentID=B.AppointmentID
GROUP BY P.PatientName;

SELECT S.SpecializationName,SUM(B.Amount) AS Revenue
FROM Billing B
JOIN Appointment A ON B.AppointmentID = A.AppointmentID
JOIN Doctor D ON A.DoctorID = D.DoctorID
JOIN Specialization S ON D.SpecializationID = S.SpecializationID
GROUP BY S.SpecializationName
HAVING SUM(B.Amount) >
(
    SELECT AVG(Amount) FROM Billing
);

UPDATE Doctor D
SET Salary = Salary * 1.05
WHERE DoctorID IN
(
   SELECT A.DoctorID
   FROM Appointment A
   JOIN Billing B ON A.AppointmentID = B.AppointmentID
   GROUP BY A.DoctorID
   HAVING SUM(B.Amount) > 1000000
);
DELETE FROM Patient P
WHERE NOT EXISTS
(
   SELECT 1
   FROM Appointment A
   WHERE A.PatientID = P.PatientID
   AND A.AppointmentDate >= CURDATE() - INTERVAL 3 YEAR
);
