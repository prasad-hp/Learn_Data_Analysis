SELECT * FROM company_dim;

SELECT * FROM job_postings_fact;

SELECT * FROM skills_dim;

SELECT * FROM skills_job_dim;

SELECT 
	COUNT(job_posted_date:: DATE AS date)
FROM 
	job_postings_fact;

