








SELECT *
FROM information_schema.key_column_usage
WHERE table_catalog = 'data_jobs';

PRAGMA show_tables_expanded;

DESCRIBE job_postings_fact;



SELECT 
    sd.skills,
    COUNT(jpf.*) AS total_jobs
FROM job_postings_fact AS jpf
LEFT JOIN skills_job_dim AS sjd

ON jpf.job_id = sjd.job_id

INNER JOIN skills_dim AS sd

ON sjd.skill_id = sd.skill_id
GROUP BY sd.skills

HAVING COUNT(jpf.*) > 80000
ORDER BY total_jobs DESC; 


EXPLAIN
SELECT 
     jpf.job_title_short,
     sd.skills,
     COUNT(sd.skill_id) AS total_job_count
FROM job_postings_fact AS jpf
LEFT JOIN skills_job_dim AS sjd
ON
  jpf.job_id = sjd.job_id

LEFT JOIN skills_dim AS sd
ON 
   sd.skill_id = sjd.skill_id

GROUP BY sd.skills, jpf.job_title_short
HAVING COUNT(sd.skill_id) > 10000;  



SELECT DISTINCT
     sd.skills,
     ROUND(MEDIAN(jpf.salary_year_avg),0) AS median_salary,
     ROUND(LN(COUNT(jpf.*)),1) AS ln_demand_count,
     COUNT(jpf.*) AS demand_count,
     ROUND(MEDIAN(jpf.salary_year_avg) * LN(COUNT(jpf.*)) / 1_000_000,2) AS optimal_score
FROM job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjd
ON
  jpf.job_id = sjd.job_id

INNER JOIN skills_dim AS sd
ON
  sjd.skill_id = sd.skill_id

WHERE jpf.job_title_short = 'Data Engineer' AND jpf.job_work_from_home = TRUE AND jpf.salary_year_avg IS NOT NULL
GROUP BY sd.skills
HAVING COUNT(jpf.*) > 100
ORDER BY optimal_score DESC
LIMIT 25;





