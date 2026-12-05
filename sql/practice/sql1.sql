SELECT * FROM company_dim;

SELECT * FROM job_postings_fact
LIMIT 10;

SELECT * FROM skills_dim;

SELECT * FROM skills_job_dim;


SELECT 
	COUNT(job_id) AS number_of_job_postings,
	/*job_posted_date:: DATE AS date,*/
	EXTRACT(MONTH FROM job_posted_date) AS posted_month
FROM 
	job_postings_fact
WHERE job_title_short = 'Data Analyst'
GROUP BY posted_month
ORDER BY number_of_job_postings DESC;

SELECT
	job_schedule_type,
	AVG(salary_year_avg) AS yearly_avg,
	AVG(salary_hour_avg) AS hourly_avg
FROM job_postings_fact
WHERE (job_posted_date > '2023-06-01') AND ((salary_year_avg IS NOT NULL) OR (salary_hour_avg IS NOT NULL ))
GROUP BY job_schedule_type;


SELECT
	EXTRACT(MONTH FROM job_posted_date) AS month_posted
FROM job_postings_fact
WHERE job_posted_date > '31-12-2022' AND job_posted_date < '01-01-2024'
GROUP sda
LIMIT 10;


SELECT 
	job_title_short,
	job_location,
	CASE
		WHEN job_location = 'Anywhere' THEN 'Remote'
		WHEN job_location = 'New York, NY'  THEN 'Local'
		ELSE 'On-Site'
	END AS location_category
FROM job_postings_fact;

SELECT * FROM company_dim;

SELECT * FROM job_postings_fact
LIMIT 10;

SELECT * FROM skills_dim;

SELECT * FROM skills_job_dim;


WITH jobs_per_company AS (
	SELECT 
		company_id,
		COUNT(company_id) AS job_count
	FROM job_postings_fact
	GROUP BY company_id
)

SELECT company_dim.name, jobs_per_company.job_count, 
	ROW_NUMBER() OVER (ORDER BY jobs_per_company.job_count DESC) AS row1,
	RANK() OVER (ORDER BY jobs_per_company.job_count DESC) AS rank_1,
	DENSE_RANK() OVER (ORDER BY jobs_per_company.job_count DESC) AS dense_rank_1
FROM company_dim
LEFT JOIN jobs_per_company ON company_dim.company_id = jobs_per_company.company_id
ORDER BY jobs_per_company.job_count DESC;


SELECT job_postings_fact.job_id, job_title_short FROM job_postings_fact
LEFT JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id;




SELECT * FROM company_dim;

SELECT job_id FROM job_postings_fact
UNION
SELECT job_id FROM skills_job_dim;

SELECT * FROM skills_dim;

SELECT * FROM skills_job_dim;

SELECT job_id, company_id, job_title_short, salary_year_avg FROM job_postings_fact
WHERE salary_year_avg > 70000 AND (( SELECT EXTRACT(MONTH FROM job_posted_date) FROM job_postings_fact)< 4);

SELECT job_id, EXTRACT(MONTH FROM job_posted_date) AS month_num FROM job_postings_fact
WHERE (EXTRACT(MONTH FROM job_posted_date) < 4) AND salary_year_avg > 70000 AND (EXTRACT(YEAR FROM job_posted_date)= 2023)




WITH jobs_per_company AS (
	SELECT 
		company_id,
		COUNT(company_id) AS job_count
	FROM job_postings_fact
	GROUP BY company_id
)

SELECT company_dim.name, jobs_per_company.job_count
FROM company_dim
LEFT JOIN jobs_per_company ON company_dim.company_id = jobs_per_company.company_id
ORDER BY jobs_per_company.job_count DESC;