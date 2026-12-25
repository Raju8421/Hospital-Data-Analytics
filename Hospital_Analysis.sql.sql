CREATE TABLE hosp (
    Patient_ID VARCHAR,
Patient_Name varchar(60) ,
Age int ,
Gender varchar(20),
City varchar(50),
Hospital_Name varchar(100),
Doctor_Name varchar(100) ,
Department varchar(100),
Admission_Date date,
Discharge_Date date,
Length_of_Stay int,
Bill_Amount NUMERIC,
Payment_Mode varchar(20),
Discharge_Status varchar(59)
);


--Q1. How many patients does each hospital have?

select hospital_name, count(*) as total_patient
from hosp
group by hospital_name
order by total_patient desc


--Q2. What is the average length of stay in each department?
select department, round(avg(length_of_stay), 2) as avg_stay_day
from hosp
group by department
order by avg_stay_day desc

--Q3. What is the total revenue of each hospital?
select hospital_name,
 sum(bill_amount) as total_revenue
from hosp
group by hospital_name
order by total_revenue desc

--Q4. Who are the top 5 doctors by number of patients?
select  doctor_name, hospital_name, count(*) as patients_treated
from hosp
group by doctor_name, hospital_name
order by  patients_treated desc
limit 5 

--Q5. How many patients were admitted in each month of 2025?

SELECT EXTRACT(MONTH FROM admission_date) AS month_no, COUNT(*) AS admissions
FROM hosp
WHERE EXTRACT(YEAR FROM admission_date) = 2025
GROUP BY EXTRACT(MONTH FROM admission_date)
ORDER BY month_no;

--Q6. Which patients have a bill higher than the overall average bill?
select patient_id, 
patient_name, age, department, bill_amount 
from hosp
where bill_amount > (select avg(bill_amount) from hosp)
order by bill_amount desc

--Q7. What percentage of patients use each payment mode?
SELECT payment_mode,
       COUNT(*) AS patients,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM hosp), 2) AS percentage
FROM hosp
GROUP BY payment_mode
ORDER BY patients DESC;

--Q8. How many patients are in each age group? 
--'Child (0-17)','Young Adult (18-40)','Middle Age (41-60)','Senior (60+)'
  
SELECT CASE
         WHEN age < 18 THEN 'Child (0-17)'
         WHEN age BETWEEN 18 AND 40 THEN 'Young Adult (18-40)'
         WHEN age BETWEEN 41 AND 60 THEN 'Middle Age (41-60)'
         ELSE 'Senior (60+)'
       END AS age_group,
       COUNT(*) AS patients
FROM hosp
GROUP BY age_group
ORDER BY patients DESC;

--Q9. What is the death rate (percentage of patients with "Deceased" status) in each department?

SELECT department,
       COUNT(*) AS total_patients,
       SUM(CASE WHEN discharge_status = 'Deceased' THEN 1 ELSE 0 END) AS deceased,
       ROUND(SUM(CASE WHEN discharge_status = 'Deceased' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS death_rate_pct
FROM hosp
GROUP BY department
ORDER BY death_rate_pct DESC;

--Q10. Which is the top doctor (by revenue) in each hospital? This is the hardest one and uses a window function.

SELECT hospital_name, doctor_name, total_revenue
FROM (
    SELECT hospital_name, doctor_name,
           SUM(bill_amount) AS total_revenue,
           ROW_NUMBER() OVER (PARTITION BY hospital_name ORDER BY SUM(bill_amount) DESC) AS rn
    FROM hosp
    GROUP BY hospital_name, doctor_name
) ranked
WHERE rn = 1;