SELECT 
    jpf.job_id,
    jpf.job_title_short,
    cd.name AS company_name,
    jpf.job_location
FROM
    job_postings_fact as jpf
FULL OUTER JOIN company_dim as cd
    ON jpf.company_id = cd.company_id
LIMIT 10;


select 
    jpf.job_id,
    jpf.job_title_short,
    sd.skill_id,
    sd.skills
FROM
    job_postings_fact as jpf
LEFT JOIN skills_job_dim AS sjd
ON jpf.job_id


SELECT 
    jpf.job_id,
    jpf.job_title_short,
    sjd.skill_id,
    sjd.skills
FROM
    job_postings_fact as jpf
LEFT JOIN company_dim as cd
    ON jpf.company_id = cd.company_id
LEFT JOIN skills_job_dim AS sjd
ON jpf.job_id = sjd.job_id