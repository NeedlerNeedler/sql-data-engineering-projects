/* =========================================================
   1.12 - JOIN PRACTICE (super basic)
   Tables:
     job_postings_fact  (job_id, company_id, job_title_short, job_location, salary_year_avg, ...)
     company_dim        (company_id, name)
     skills_job_dim     (job_id, skill_id)        <- the "bridge" table
     skills_dim         (skill_id, skills, type)
   ========================================================= */


/* ---------------------------------------------------------
   TIPS
   ---------------------------------------------------------
   1. Find the shared column first. Joins match rows on a key
      that lives in BOTH tables (e.g. company_id, job_id, skill_id).

   2. Use short aliases (jpf, cd, sjd, sd) and ALWAYS prefix
      columns with them: jpf.job_id, not just job_id.

   3. Check which table a column actually lives in.
      "skills" is in skills_dim, NOT skills_job_dim.
      skills_job_dim only has job_id + skill_id.

   4. INNER JOIN = only rows that match in both tables.
      LEFT JOIN  = every row from the left (FROM) table,
                   NULLs where there is no match.

   5. Getting from jobs to skill names takes TWO joins:
      job_postings_fact -> skills_job_dim -> skills_dim

   6. Add LIMIT 10 while testing so results stay small.

   7. Every ON needs a full condition: ON a.id = b.id
      (writing just "ON jpf.job_id" will error).
   --------------------------------------------------------- */


/* Q1. Show job_id, job_title_short and the company name
       for 10 job postings. (INNER JOIN to company_dim)    */

SELECT
       jpf.job_id,
       jpf.job_title_short,
       cd.name
FROM 
       job_postings_fact as jpf
INNER JOIN 
       company_dim as cd
       ON jpf.company_id = cd.company_id
LIMIT 10;

/* Q2. Same as Q1, but only for 'Data Analyst' jobs.      */

SELECT
       jpf.job_id,
       jpf.job_title_short,
       cd.name
FROM 
       job_postings_fact as jpf
INNER JOIN 
       company_dim as cd
       ON jpf.company_id = cd.company_id
WHERE jpf.job_title_short = 'Data Analyst'
LIMIT 10;


/* Q3. Show company name and salary_year_avg for jobs
       where salary_year_avg is NOT NULL, highest first.  */

SELECT
       jpf.salary_year_avg,
       cd.name
FROM 
       job_postings_fact as jpf
INNER JOIN 
       company_dim as cd
       ON jpf.company_id = cd.company_id
WHERE jpf.salary_year_avg IS NOT NULL
ORDER BY jpf.salary_year_avg DESC
LIMIT 10;


/* Q4. Show job_id and skill_id for 10 job postings.
       (join job_postings_fact to skills_job_dim)          */


SELECT
       jpf.job_id,
       sk.skill_id
FROM 
       job_postings_fact as jpf
INNER JOIN 
       skills_job_dim as sk
       ON jpf.job_id = sk.job_id
LIMIT 10;


/* Q5. Show job_id, job_title_short and the skill NAME.
       Hint: you need two joins (see tip 5).               */

SELECT
       jpf.job_id,
       jpf.job_title_short,
       skd.skills
FROM 
       job_postings_fact as jpf
INNER JOIN 
       skills_job_dim as sk
       ON jpf.job_id = sk.job_id
INNER JOIN
       skills_dim as skd
       ON sk.skill_id = skd.skill_id
LIMIT 10;

/* Q6. List all skills required for job_id = 1.
       (Pick another id if 1 has no skills.)               */

SELECT
       skd.skills
FROM 
       skills_job_dim as sk

INNER JOIN
       skills_dim as skd
       ON sk.skill_id = skd.skill_id
WHERE sk.job_id = 1
LIMIT 10;

/* Q7. Using a LEFT JOIN, show jobs alongside their skills
       and find jobs that have NO skills listed.
       Hint: WHERE sjd.skill_id IS NULL                    */

       /* =========================================================
   1.12 - JOIN PRACTICE (super basic)
   Tables:
     job_postings_fact  (job_id, company_id, job_title_short, job_location, salary_year_avg, ...)
     company_dim        (company_id, name)
     skills_job_dim     (job_id, skill_id)        <- the "bridge" table
     skills_dim         (skill_id, skills, type)
   ========================================================= */

SELECT
       jpf.job_id,
       jpf.job_title_short,
       sjd.skill_id
FROM
       job_postings_fact AS jpf
LEFT JOIN
       skills_job_dim AS sjd
       ON jpf.job_id = sjd.job_id
WHERE sjd.skill_id IS NULL
LIMIT 10;


/* Q8. Count how many job postings each company has.
       Show company name + count, top 10 first.
       Hint: GROUP BY cd.name, COUNT(jpf.job_id)           */

SELECT
       cd.name AS company_name,
       COUNT(jpf.job_id) AS job_count
FROM
       job_postings_fact AS jpf
INNER JOIN
       company_dim AS cd
       ON jpf.company_id = cd.company_id
GROUP BY ______
ORDER BY ______ DESC
LIMIT 10;


/* Q9. Count how many job postings mention each skill.
       Show the top 10 most common skills.                 */

SELECT
       sd.______,
       COUNT(______) AS skill_count
FROM
       skills_job_dim AS sjd
INNER JOIN
       ______ AS sd
       ON ______ = ______
GROUP BY ______
ORDER BY ______ DESC
LIMIT 10;


/* Q10. BONUS: Top 5 skills for 'Data Analyst' jobs only.
        (Combine Q2's filter with Q9's count.)             */

-- Hint: job_title_short lives in job_postings_fact, so you need 3 tables here.
SELECT
       sd.______,
       COUNT(______) AS skill_count
FROM
       job_postings_fact AS jpf
INNER JOIN
       ______ AS sjd
       ON ______ = ______
INNER JOIN
       ______ AS sd
       ON ______ = ______
WHERE ______ = '______'
GROUP BY ______
ORDER BY ______ DESC
LIMIT __;


