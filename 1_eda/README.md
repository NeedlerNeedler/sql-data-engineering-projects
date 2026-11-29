# Remote Data Engineer Skills: Exploratory Data Analysis in SQL

Which skills should a data engineer learn to land a well-paid remote role?

This project answers that with SQL. It analyses **1.6 million job postings** from January 2023 to June 2025. It focuses on the **43,853 remote Data Engineer postings** in that set.

| Question | Query |
|---|---|
| Which skills are most in demand? | [`1_eda_project.sql`](1_eda_project.sql) |
| Which skills pay the most? | [`1.1_top_paying_skills.sql`](1.1_top_paying_skills.sql) |
| Which skills give the best balance of pay and demand? | [`1.3_most_optimal_skills.sql`](1.3_most_optimal_skills.sql) |

---

## Tech Stack

- **SQL**, for all analysis
- **DuckDB**, as the analytical query engine
- **MotherDuck**, as the cloud host for the `data_jobs` database
- **VS Code** and **Git**, for development and version control

---

## Data Model

The data uses a **star schema**. A central fact table of job postings links to dimension tables for companies and skills. One posting can need many skills, and one skill appears in many postings. A bridge table, `skills_job_dim`, resolves that many-to-many relationship.

```mermaid
erDiagram
    company_dim ||--o{ job_postings_fact : "posts"
    job_postings_fact ||--o{ skills_job_dim : "requires"
    skills_dim ||--o{ skills_job_dim : "appears in"

    job_postings_fact {
        int job_id PK
        int company_id FK
        varchar job_title_short
        varchar job_location
        boolean job_work_from_home
        double salary_year_avg
        timestamp job_posted_date
    }
    company_dim {
        int company_id PK
        varchar name
    }
    skills_job_dim {
        int job_id FK
        int skill_id FK
    }
    skills_dim {
        int skill_id PK
        varchar skills
        varchar type
    }
```

Every query follows the same path through the model. It starts at the job postings, goes through the bridge table, and ends at the skill names.

---

## 1. Most In-Demand Skills

**Approach.** The query filters to remote Data Engineer postings and counts how many postings mention each skill.

```sql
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
```

| Skill | Postings |
|---|---:|
| sql | 29,221 |
| python | 28,776 |
| aws | 17,823 |
| azure | 14,143 |
| spark | 12,799 |
| airflow | 9,996 |
| snowflake | 8,639 |
| databricks | 8,183 |
| java | 7,267 |
| gcp | 6,446 |

**Takeaways**

- **SQL and Python are essential.** Each appears in about two thirds of remote Data Engineer postings.
- **Cloud skills come next.** AWS and Azure are the most common platforms, and GCP is in the top 10.
- **The modern data stack is close behind.** Spark, Airflow, Snowflake and Databricks all appear in thousands of postings.

---

## 2. Highest-Paying Skills

**Approach.** The query calculates the **median** annual salary for each skill. A median resists the extreme salaries that would skew an average. A `HAVING` filter drops skills with 100 postings or fewer, so rare skills can't top the list on a handful of jobs.

```sql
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
```

| Skill | Median salary | Postings |
|---|---:|---:|
| rust | $210,000 | 232 |
| terraform | $184,000 | 3,248 |
| golang | $184,000 | 912 |
| spring | $175,500 | 364 |
| neo4j | $170,000 | 277 |
| gdpr | $169,616 | 582 |
| zoom | $168,438 | 127 |
| graphql | $167,500 | 445 |
| mongo | $162,250 | 265 |
| fastapi | $157,500 | 204 |

*The top 10 of 25 results are shown.*

**Takeaways**

- **Software engineering skills pay the most.** Rust, Go and Spring point to well-paid roles that sit between data and backend engineering.
- **Terraform is the strongest result here.** It ties for second on salary and has far more postings than the rest of the top 10.
- **Some high-paying skills have few postings.** Zoom has only 127, which shows why salary alone is a weak guide to what to learn.

---

## 3. Most Optimal Skills: Pay and Demand Together

**Approach.** The query combines median salary and demand into one `optimal_score`. Only postings with a stated salary count toward it. The score is median salary multiplied by posting count, divided by one million to make it easier to read. The query also shows the natural log of demand, which makes the large gaps between demand counts easier to compare.

```sql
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
```

| Skill | Median salary | Log of demand | Optimal score |
|---|---:|---:|---:|
| python | $135,000 | 7.0 | 152.96 |
| sql | $130,000 | 7.0 | 146.64 |
| aws | $137,320 | 6.7 | 107.52 |
| spark | $140,000 | 6.2 | 70.42 |
| azure | $128,000 | 6.2 | 60.80 |
| snowflake | $135,500 | 6.1 | 59.35 |
| airflow | $150,000 | 6.0 | 57.90 |
| kafka | $145,000 | 5.7 | 42.34 |
| java | $135,000 | 5.7 | 40.91 |
| redshift | $130,000 | 5.6 | 35.62 |

*The top 10 of 25 results are shown.*

**Takeaways**

- **Python, SQL and AWS are the best investment.** They pay well and appear in far more postings than anything else.
- **Airflow and Kafka are strong second choices.** They pay more than the core languages and are still widely requested.
- **Terraform just misses the top 10.** It ranks 11th, because its very high pay comes with fewer salaried postings.

---

## What I Learned

- **Data modelling.** I learned how a star schema separates facts from dimensions, and how a bridge table handles many-to-many relationships.
- **Multi-table joins.** I chained `INNER JOIN`s across a fact table, a bridge table and a dimension table.
- **Aggregation and filtering.** I used `GROUP BY` with `COUNT` and `MEDIAN`, and learned when to filter with `WHERE` versus `HAVING`.
- **Analytical judgement.** I chose medians over averages, set minimum sample sizes, and built a combined metric instead of trusting one number.
- **Cloud analytics.** I queried a cloud-hosted DuckDB database through MotherDuck.

## Next Steps

- **Weight demand with a log in the optimal score.** Multiplying salary by the log of demand would stop the most common skills from dominating the ranking. It would also let well-paid specialist skills like Terraform rise.
- **Track trends over time.** The data covers two and a half years, so skill demand could be compared by quarter.
- **Compare roles.** The same queries could rank skills for Data Analysts and Data Scientists.
