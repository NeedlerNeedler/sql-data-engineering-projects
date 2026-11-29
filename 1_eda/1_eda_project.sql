/*
Question: What are the most in-demand skills for data engineers?
- Join job postings to the skills bridge table and the skills dimension
- Focus on remote Data Engineer postings
- Identify the top 10 most in-demand skills
- Why? Shows which skills remote employers ask for most often,
  giving data engineers a clear list of what to learn first

Tables used:
    job_postings_fact  (job_id, job_title_short, job_work_from_home, ...)
    skills_job_dim     (job_id, skill_id)    -- bridge table
    skills_dim         (skill_id, skills, type)
*/

SELECT
    sd.skills,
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
ORDER BY
    demand_count DESC
LIMIT 10;

/*
Summary:
- SQL (29,221) and Python (28,776) are the core skills, each appearing in
  about two thirds of the 43,853 remote Data Engineer postings
- Cloud platforms come next: AWS and Azure rank 3rd and 4th, with GCP 10th
- Modern data stack tools follow closely: Spark, Airflow, Snowflake and
  Databricks each appear in thousands of postings
- Java is the only other programming language in the top 10

Results:
┌────────────┬──────────────┐
│   skills   │ demand_count │
├────────────┼──────────────┤
│ sql        │ 29221        │
│ python     │ 28776        │
│ aws        │ 17823        │
│ azure      │ 14143        │
│ spark      │ 12799        │
│ airflow    │ 9996         │
│ snowflake  │ 8639         │
│ databricks │ 8183         │
│ java       │ 7267         │
│ gcp        │ 6446         │
└────────────┴──────────────┘
*/
