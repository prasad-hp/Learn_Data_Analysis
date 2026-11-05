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

	

