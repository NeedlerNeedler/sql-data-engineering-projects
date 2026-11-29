/*
Question: What are the most optimal skills for data engineers, balancing demand and salary?
- Create a score that combines median salary and demand count
- Focus on remote Data Engineer postings with a stated annual salary
- Only keep skills with more than 100 postings, so rare skills don't skew the ranking
- Why?
    - Highlights skills that offer both strong demand and strong pay,
      rather than letting rare, outlier skills top the list
    - The natural log of demand is shown to make large gaps in demand easier to compare
*/

SELECT
    sd.skills,
    ROUND(MEDIAN(jpf.salary_year_avg), 0) AS median_salary,
    ROUND(LN(COUNT(jpf.job_id)), 1) AS ln_demand_count,
    ROUND((MEDIAN(jpf.salary_year_avg) * COUNT(jpf.job_id)) / 1_000_000, 2) AS optimal_score
FROM job_postings_fact AS jpf
    INNER JOIN skills_job_dim AS sjd
        ON jpf.job_id = sjd.job_id
    INNER JOIN skills_dim AS sd
        ON sjd.skill_id = sd.skill_id
WHERE jpf.job_title_short = 'Data Engineer'
    AND jpf.job_work_from_home = TRUE
    AND jpf.salary_year_avg IS NOT NULL
GROUP BY
    sd.skills
HAVING
    COUNT(jpf.job_id) > 100
ORDER BY
    optimal_score DESC
LIMIT 25;

/*
Summary:
- Python, SQL and AWS lead clearly: solid pay ($130,000 to $137,000) with
  far more salaried postings than any other skill
- Spark, Azure, Snowflake and Airflow form the next tier; Airflow has the
  highest median pay of the top 7 ($150,000)
- Kafka ($145,000) is a strong specialist pick in 8th place
- Terraform has the top median pay in this list ($184,000) but ranks 11th
  because it has fewer salaried postings
- The score multiplies salary by raw demand, so very common skills dominate;
  weighting demand with LN() instead would let well-paid specialist skills
  like Terraform rise

Results:
┌────────────┬───────────────┬─────────────────┬───────────────┐
│   skills   │ median_salary │ ln_demand_count │ optimal_score │
├────────────┼───────────────┼─────────────────┼───────────────┤
│ python     │ 135000.0      │ 7.0             │ 152.96        │
│ sql        │ 130000.0      │ 7.0             │ 146.64        │
│ aws        │ 137320.0      │ 6.7             │ 107.52        │
│ spark      │ 140000.0      │ 6.2             │ 70.42         │
│ azure      │ 128000.0      │ 6.2             │ 60.8          │
│ snowflake  │ 135500.0      │ 6.1             │ 59.35         │
│ airflow    │ 150000.0      │ 6.0             │ 57.9          │
│ kafka      │ 145000.0      │ 5.7             │ 42.34         │
│ java       │ 135000.0      │ 5.7             │ 40.91         │
│ redshift   │ 130000.0      │ 5.6             │ 35.62         │
│ terraform  │ 184000.0      │ 5.3             │ 35.51         │
│ databricks │ 132750.0      │ 5.6             │ 35.31         │
│ scala      │ 137290.0      │ 5.5             │ 33.91         │
│ git        │ 140000.0      │ 5.3             │ 29.12         │
│ hadoop     │ 135000.0      │ 5.3             │ 26.73         │
│ gcp        │ 136000.0      │ 5.3             │ 26.66         │
│ nosql      │ 134415.0      │ 5.3             │ 25.94         │
│ kubernetes │ 150500.0      │ 5.0             │ 22.12         │
│ pyspark    │ 140000.0      │ 5.0             │ 21.28         │
│ docker     │ 135000.0      │ 5.0             │ 19.44         │
│ tableau    │ 115000.0      │ 5.1             │ 18.86         │
│ mongodb    │ 135750.0      │ 4.9             │ 18.46         │
│ r          │ 134775.0      │ 4.9             │ 17.93         │
│ github     │ 135000.0      │ 4.8             │ 17.15         │
│ sql server │ 120000.0      │ 4.9             │ 16.68         │
└────────────┴───────────────┴─────────────────┴───────────────┘
*/
