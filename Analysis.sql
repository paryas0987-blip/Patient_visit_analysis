CREATE DATABASE IF NOT EXISTS patient_visits;
USE patient_visits;
SELECT * 
FROM patient_visits;

-- Total Visits --
SELECT 
	COUNT(*) AS total_visits 
FROM patient_visits;

-- Total Patients --
SELECT 
	COUNT(DISTINCT patient_id) AS 'Total Patients' 
FROM patient_visits;

-- Youngest Patients --
SELECT 
	min(patient_age) AS 'Youngest Patient'
FROM patient_visits; 

-- Oldest Patients --
SELECT 
	max(patient_age) AS 'Oldest Patient'
FROM patient_visits; 
;

-- Gender Distribution by Visit --
SELECT 
	patient_sex AS gender,
	COUNT(*) AS 'No. of Visit' 
FROM patient_visits 
GROUP BY patient_sex;

-- Age Distribution by Visits --
SELECT 
	CASE 
		WHEN patient_age BETWEEN 0 AND 17 THEN '0-17'
        WHEN patient_age BETWEEN 18 AND 39 THEN '18-39'
        WHEN patient_age BETWEEN 40 AND 64 THEN '40-64'
        ELSE '65+'
		END AS Age_Group,
	COUNT(*) AS 'No. Of Visits'
FROM patient_visits
GROUP BY Age_Group
ORDER BY Age_Group;


-- Top 10 Diagonis --
SELECT
	icd_code,
    COUNT(*) AS digonosis_count
FROM patient_visits
GROUP BY icd_code 
ORDER BY digonosis_count DESC
LIMIT 10;

-- Top Diagonosis by Age Group --
SELECT
	Age_Group,
    icd_code, 
    diagnosis_count
FROM (
		SELECT 
			CASE 
				WHEN patient_age BETWEEN 0 AND 17 THEN '0-17'
				WHEN patient_age BETWEEN 18 AND 39 THEN '18-39'
				WHEN patient_age BETWEEN 40 AND 64 THEN '40-64'
				ELSE '65+'
				END AS Age_Group,
			icd_code,
			COUNT(*) AS diagnosis_count,
			ROW_NUMBER() OVER(PARTITION BY
											CASE 
												WHEN patient_age BETWEEN 0 AND 17 THEN '0-17'
												WHEN patient_age BETWEEN 18 AND 39 THEN '18-39'
												WHEN patient_age BETWEEN 40 AND 64 THEN '40-64'
												ELSE '65+'
												END 
												ORDER BY COUNT(*) DESC) AS diagonosis_rank
		FROM patient_visits
		GROUP BY Age_Group, icd_code 
		ORDER BY Age_Group, diagnosis_count DESC
        ) AS agegroup_diagonosis_rank
WHERE diagonosis_rank = 1;

-- Top Diagonosis by Gender ---
SELECT 
	Gender, 
    icd_code,
    diagonosis_count
FROM (
		SELECT 
			patient_sex AS Gender,
			icd_code,
			COUNT(*) AS diagonosis_count,
			ROW_NUMBER() OVER(
								PARTITION BY patient_sex 
								ORDER BY COUNT(*) DESC
								) AS gender_diagonosis_rank
		FROM patient_visits
		GROUP BY patient_sex, icd_code
		ORDER BY Gender, diagonosis_count DESC
       ) AS gender_diagonosis_rank_sq
WHERE gender_diagonosis_rank = 1;


-- Top 10 Procedure  --
SELECT
	cpt_code,
    COUNT(*) AS treatment_count
FROM patient_visits
GROUP BY cpt_code 
ORDER BY treatment_count DESC
LIMIT 10