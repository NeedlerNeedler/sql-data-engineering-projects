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
