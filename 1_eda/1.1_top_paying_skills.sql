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

/*
Summary:
- Rust has the highest median salary ($210,000), but only 232 postings
- Terraform is the standout: it ties 2nd on pay ($184,000) and has
  3,248 postings, far more than the rest of the top 10
- Software engineering skills (Rust, Go, Spring, GraphQL, FastAPI, Django)
  pay the most, pointing to well-paid roles between data and backend work
- Some high earners rest on few postings (e.g. Zoom, 127), so salary alone
  is a weak guide to what to learn
- Airflow (9,996 postings) and Kubernetes (4,202) pay about $150,000 with
  much higher demand, making them the best all-round picks in this list

Results:
┌────────────┬───────────────┬──────────────┐
│   skills   │ median_salary │ demand_count │
├────────────┼───────────────┼──────────────┤
│ rust       │ 210000.0      │ 232          │
│ terraform  │ 184000.0      │ 3248         │
│ golang     │ 184000.0      │ 912          │
│ spring     │ 175500.0      │ 364          │
│ neo4j      │ 170000.0      │ 277          │
│ gdpr       │ 169616.0      │ 582          │
│ zoom       │ 168438.0      │ 127          │
│ graphql    │ 167500.0      │ 445          │
│ mongo      │ 162250.0      │ 265          │
│ fastapi    │ 157500.0      │ 204          │
│ bitbucket  │ 155000.0      │ 478          │
│ django     │ 155000.0      │ 265          │
│ crystal    │ 154224.0      │ 129          │
│ c          │ 151500.0      │ 444          │
│ atlassian  │ 151500.0      │ 249          │
│ typescript │ 151000.0      │ 388          │
│ kubernetes │ 150500.0      │ 4202         │
│ airflow    │ 150000.0      │ 9996         │
│ ruby       │ 150000.0      │ 736          │
│ css        │ 150000.0      │ 262          │
│ node       │ 150000.0      │ 179          │
│ redis      │ 149000.0      │ 605          │
│ ansible    │ 148798.0      │ 475          │
│ vmware     │ 148798.0      │ 136          │
│ jupyter    │ 147500.0      │ 400          │
└────────────┴───────────────┴──────────────┘
*/
