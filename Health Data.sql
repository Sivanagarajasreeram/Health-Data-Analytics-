Select * from doctor;
select * from [dbo].[Patient];
select * from [dbo].[Treatment];
select * from [lab test];
-- ----------------------------------------------------------------------------------------------------
-- QA Queries
-- 1. Data Count Validation
-- Ensure record counts match between the database and Power BI reports.

Select count(*) as Doctor_table_recods from doctor;
select count(*)as Patient_table_recods from [dbo].[Patient];
select count(*)as Treatement_table_recods from [dbo].[Treatment];
select count(*)as Lab_test_table_recods from [lab test];
Select count(* )as Visit_table_recods from [dbo].[Visit];
-------------------------------------------------------------------------------------------------------------------
-- - Find all doctors who specialize in Pediatrics and have more than 20 years of experience.

select distinct specialty from Doctor;
Select doctor_name ,specialty from doctor where specialty = 'Pediatrics' and Years_of_Experience >20

-- List the hospital affiliations that have more than 5 doctors.
Select * from doctor;
select hospital_affiliation,count(doctor_id)
		from doctor  group by hospital_affiliation 
		having count(doctor_id) >5 
----------------------------------------------------------------------------------------------------------------------	 
-- - Retrieve the email addresses of all Neurology doctors working at Morrow PLC
Select Email  from doctor where Specialty= 'Neurology' and hospital_affiliation ='Morrow PLC'



select  distinct  Hospital_clinic from Doctor where Hospital_clinic like 'M%';

SELECT Email
FROM Doctor
WHERE Specialty = 'Neurology'
  AND  Hospital_clinic = 'Morrow PLC';
-----------------------------------------------------------------------------------------------------------------------------
  /*                                  Patient Table                                     */

  -- - Count the number of patients admitted in each hospital/clinic.
  select top 5 * from Doctor;
  select top 5 * from Patient ;
  select top 5 * from Visit;

  select d. Hospital_Clinic ,count(distinct p.patient_Id)as [No of Patients] from Doctor d  join visit v on d.Doctor_id = v.doctor_id
		join patient p on p.patient_id= v.patient_id group by d. Hospital_Clinic;
-------------------------------------------------------------------------------------------------------------------------------
-- Find patients who have visited more than 3 times in the last year.

	SELECT 
    p.Patient_ID,
    CONCAT(p.First_Name, ' ', p.LastName) AS FullName,
    YEAR(v.Visit_Date) AS VisitYear,
    COUNT(v.Visit_ID) AS NoOfVisits
FROM Patient p
JOIN Visit v 
    ON p.Patient_ID = v.Patient_ID
WHERE YEAR(v.Visit_Date) = (
    SELECT MAX(YEAR(Visit_Date)) 
    FROM Visit
)
GROUP BY p.Patient_ID, p.First_Name, p.LastName, YEAR(v.Visit_Date)
HAVING COUNT(v.Visit_ID) > 3
ORDER BY NoOfVisits DESC;
---------------------------------------------------------------------------------------------------------
----- Retrieve the top 5 oldest patients along with their assigned doctor.
select top 5 * from Doctor;
  select top 5 * from Patient ;
  select top 5 * from Visit;

  -----------------------------------------------------------------------------------------------
  SELECT TOP 5
    p.Patient_ID,
    CONCAT(p.First_Name, ' ', p.LastName) AS FullName,
    p.DateOfBirth,
    D.Doctor_ID,
    D.Doctor_Name,
    D.Specialty
FROM Patient p
JOIN Visit v 
    ON p.Patient_ID = v.Patient_ID
JOIN Doctor d 
    ON v.Doctor_ID = d.Doctor_ID
ORDER BY p.DateOfBirth ASC;  
---------------------------------------------------------------------------------------------------------------------------
--                                                           3. Lab Test Table

-- List all patients who had a Blood Test in the last 6 months.
Select * from 

  SELECT 
    p.Patient_ID,
    CONCAT(p.First_Name, ' ', p.LastName) AS [Full Name],
    l.Test_Name,
    l.Test_Date
FROM Patient p
JOIN Visit v 
    ON p.Patient_ID = v.Patient_ID
JOIN[dbo].[Lab Test] l 
    ON v.Visit_ID = l.Visit_ID
WHERE l.Test_Name = 'Blood Test'
  AND l.Test_Date >= DATEADD(MONTH, -6, GETDATE())

ORDER BY l.Test_Date DESC;
----------------------------------------------------------------------------------------------------------------------
-- Check if any Blood Tests exist
SELECT TOP 10 *
FROM [dbo].[Lab Test] 
WHERE Test_Name = 'Blood Test';

-- Check the date range of Blood Tests
SELECT MIN(Test_Date) AS Earliest, MAX(Test_Date) AS Latest
FROM [dbo].[Lab Test] 
WHERE Test_Name = 'Blood Test';
-- Find the average test cost for each type of lab test.
select * from [dbo].[Lab Test] 
select * from Treatment;
select
    l.Test_Name,round(avg(t.Treatment_Cost),2) as [Average test Cost] 
    from
        [dbo].[Lab Test] l join Visit v 
            on l.visit_id = V.Visit_ID 
    Join Treatment t
       on t.visit_id = V.Visit_ID 
       group by  l.Test_Name 
-----------------------------------------------------------------------------------------------------------------------

-- Identify patients who had abnormal results in more than 2 different tests.

select * from [dbo].[Lab Test]
select p.Patient_ID,CONCAT(first_name,' ',Lastname)as [Full_Name] ,count(distinct l.test_name) as Test_count
from Patient p 
join Visit v
on p.Patient_ID =v.Patient_ID
join [Lab Test] l
on  l.Visit_ID = v.Visit_ID
where Test_Result ='Abnornal'
group by  p.Patient_ID,First_Name,LastName
having count(distinct l.test_name)>2;

-------------------------------------------------------------------------------------------------------------
/*                                      4. Treatment Table                                               */
--  Show the most common treatment prescribed for Cardiology patients.
select * from Treatment

select top 1 d.Specialty,t.Medication_Prescribed,COUNT(t.Medication_Prescribed) as most_common_prescribtion from Doctor d 
join Visit V 
ON d.Doctor_ID = V.Doctor_ID
join Treatment t 
on t.Visit_ID =V.Visit_ID  where d.Specialty ='cardiology'
group by d.Specialty,t.Medication_Prescribed
order by most_common_prescribtion desc

--  Find the total cost of treatments per patient.
select * from patient ;
select * from Treatment; 

select 
p.Patient_ID ,CONCAT(p.first_name,' ',LastName)as [Full Name],round(sum(t.cost),2) as [Total Cost]
from Patient p 
join Visit v
    on p.Patient_ID = v.Patient_ID
join Treatment t
    on v.Visit_ID= t.Visit_ID
group by p.Patient_ID ,p.first_name,LastName;


-- List patients who received treatments from more than 2 different doctors.
SELECT 
    p.Patient_ID,
    CONCAT(p.First_Name, ' ', p.LastName) AS FullName,
    COUNT(DISTINCT v.Doctor_ID) AS DoctorCount
FROM Patient p
JOIN Visit v 
    ON p.Patient_ID = v.Patient_ID
GROUP BY p.Patient_ID, p.First_Name, p.LastName
HAVING COUNT(DISTINCT v.Doctor_ID) > 2
ORDER BY DoctorCount DESC;
-------------------------------------------------------------------------------------------------------------------
/*                                        5. Visit Table                          */
-- Count the number of visits per specialty (e.g., Pediatrics, Neurology).
select d.Specialty,count(v.Visit_ID) as [No Of Visit]
    from Doctor d 
    join Visit v 
        on d.Doctor_ID =v.Doctor_ID 
group by d.Specialty; 


------------------------------------------------------------------------------------------------------

-- Find patients who visited multiple doctors in the same hospital.
select p.Patient_ID ,CONCAT(p.First_Name,' ',p.LastName),d.Hospital_Clinic,
    count(v.patient_id) as xyz
from Patient p 
join Visit v 
    on p.Patient_ID = v.Patient_ID 
join Doctor d 
    on v.Doctor_ID =d.Doctor_ID
group by p.Patient_ID ,p.First_Name,p.LastName,d.Hospital_Clinic
having count(v.patient_id)>=1 order by xyz desc
-- ------------------------------------------------------------------------------------------------------------
-- Retrieve the doctor names who had the highest number of patient visits.
select * from Doctor
select d.Doctor_ID,Doctor_Name,count(v.patient_id) as [No of Patients Visit] from doctor d 
    join visit v 
        on d.Doctor_ID =v.Doctor_ID
group by d.Doctor_ID,Doctor_Name 
order by [No of Patients Visit] desc ;
----------------------------------------------------------------------------------------------------------------

--                     exceler  Tasks  -------- >
-- QA Queries
-- 1. Data Count Validation
-- Ensure record counts match between the database and Power BI reports.
SELECT COUNT(*) as Total_Records FROM Patient;
SELECT COUNT(*) as Total_Records FROM Visit;
SELECT COUNT(*) as Total_Records  FROM Treatment;
SELECT COUNT(*)as Total_Records FROM [Lab Test];
-- 2. Data Completeness Check
-- Identify missing or null values in key columns.
SELECT * FROM Patient WHERE First_Name IS NULL OR LastName IS NULL;
SELECT * FROM Visit WHERE Visit_Type IS NULL OR Visit_Date IS NULL;
SELECT * FROM Treatment WHERE Treatment_Name IS NULL OR Status IS NULL;
SELECT * FROM [Lab Test] WHERE Test_Name IS NULL OR Test_result IS NULL;
------------------------------------------------------------------------------------------------------------
-- 3. Data Consistency Check
-- Ensure data relationships are consistent across tables.
SELECT v.Visit_ID, v.Patient_ID, p.Patient_ID
FROM Visit v
LEFT JOIN Patient p ON v.Patient_ID = p.Patient_ID
WHERE p.Patient_ID IS NULL;  -- Should return 0 rows
----------------------------------------------------------------------------------------

SELECT t.Treatment_ID, t.Visit_ID, v.Visit_ID
FROM Treatment t
LEFT JOIN Visit v ON t.Visit_ID = v.Visit_ID
WHERE v.Visit_ID IS NULL;  -- Should return 0 rows
-----------------------------------------------------------------------------------------
-- 4. Duplicate Records Check
-- Identify duplicate entries in key tables.
SELECT Patient_ID, COUNT(*)
FROM Patient
GROUP BY Patient_ID
HAVING COUNT(*) > 1;
---------------------------------------------------------------------
SELECT Visit_ID, COUNT(*)
FROM Visit
GROUP BY Visit_ID
HAVING COUNT(*) > 1;


-- 5. Dashboard Aggregation Check
-- Compare sum or average values between SQL and Power BI.
SELECT SUM(Treatment_Cost) FROM Treatment  -- Compare with Power BI total cost
SELECT AVG(Age) FROM Patient;  -- Compare with Power BI average age
--------------------------------------------------------------------------------------
--6. Performance Testing (Query Execution Time)
-- Check query performance and optimize if needed.
-- XPLAIN ANALYZE


-- SELECT * FROM Visit WHERE Visit_Date BETWEEN '2023-01-01' AND '2023-12-31';

8

