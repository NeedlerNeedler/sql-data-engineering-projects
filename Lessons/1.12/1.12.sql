EXPLAIN ANALYZE
SELECT 
    cd.name as company_name,
    COUNT(*) AS posting_count
FROM job_postings_fact as JPF
LEFT JOIN company_dim as CD
ON JPF.company_id = CD.company_id
WHERE job_country = 'United States'
GROUP BY cd.name
HAVING COUNT(jpf.job_id) > 3000
ORDER BY posting_count DESC;

duckdb md:data_jobs