/*
Question: What are the highest-paying skills for data engineers?
- Calculate the median salary for each skill in remote Data Engineer postings
- Include the demand count to show how common each skill is
- Only keep skills with more than 100 postings, so rare skills don't skew the ranking
- Why? Shows which skills command the highest pay, alongside how often they're
  requested, giving a fuller picture for choosing what to learn
*/

SELECT
    sd.skills,
    ROUND(MEDIAN(jpf.salary_year_avg), 0) AS median_salary,
    COUNT(jpf.job_id) AS demand_count
FROM job_postings_fact AS jpf
    INNER JOIN skills_job_dim AS sjd
        ON jpf.job_id = sjd.job_id
    INNER JOIN skills_dim AS sd
        ON sjd.skill_id = sd.skill_id
WHERE jpf.job_title_short = 'Data Engineer'
    AND jpf.job_work_from_home = TRUE
GROUP BY
    sd.skills
HAVING
    COUNT(jpf.job_id) > 100
ORDER BY
    median_salary DESC,
    demand_count DESC
LIMIT 25;
