CREATE VIEW vw_master AS
SELECT 
    s.state_name,
    s.region,
    f.year,
    g.arm_name,

    f.total_budget,
    f.federal_allocation,
    f.igr,
    f.salary_budget,
    f.project_budget,

    e.salaries,
    e.allowances,
    e.bonuses,
    e.projects,

    l.estimated_leakage,
    l.leakage_channel,

    emp.employee_count,
    emp.avg_salary

FROM airegin_fact_state_finance f
JOIN airegin_dim_states s 
    ON f.state_id = s.state_id

JOIN airegin_fact_expenditure e 
    ON f.state_id = e.state_id 
    AND f.year = e.year

JOIN airegin_dim_government_arms g 
    ON e.arm_id = g.arm_id

LEFT JOIN airegin_fact_leakages l 
    ON e.state_id = l.state_id 
    AND e.arm_id = l.arm_id 
    AND e.year = l.year

LEFT JOIN airegin_fact_employment emp 
    ON e.state_id = emp.state_id 
    AND e.arm_id = emp.arm_id;
    
    
    
    SELECT 
    arm_name,
    SUM(salaries + allowances + bonuses) AS total_compensation
FROM vw_master
GROUP BY arm_name
ORDER BY total_compensation DESC;

SELECT 
    state_name,
    year,
    SUM(estimated_leakage) AS total_leakage,
    SUM(total_budget) AS total_budget,
    ROUND(SUM(estimated_leakage) / SUM(total_budget) * 100, 2) AS leakage_pct
FROM vw_master
GROUP BY state_name, year
ORDER BY leakage_pct DESC;


SELECT 
    region,
    SUM(igr) AS total_igr,
    SUM(federal_allocation) AS total_allocation,
    ROUND(SUM(igr)/SUM(federal_allocation),2) AS independence_ratio
FROM vw_master
GROUP BY region;



SELECT 
    state_name,
    arm_name,
    SUM(employee_count) AS total_staff,
    SUM(salaries) AS total_salary,
    ROUND(SUM(salaries)/SUM(employee_count),2) AS salary_per_person
FROM vw_master
GROUP BY state_name, arm_name
ORDER BY salary_per_person DESC;


SELECT 
    state_name,
    year,
    SUM(project_budget) AS project_budget,
    SUM(estimated_leakage) AS leakage,
    ROUND(SUM(estimated_leakage)/SUM(project_budget)*100,2) AS leakage_to_project_pct
FROM vw_master
GROUP BY state_name, year
ORDER BY leakage_to_project_pct DESC;



SELECT 
    leakage_channel,
    SUM(estimated_leakage) AS total_leakage
FROM vw_master
GROUP BY leakage_channel
ORDER BY total_leakage DESC;


SELECT 
    year,
    SUM(estimated_leakage) AS total_leakage,
    SUM(total_budget) AS total_budget
FROM vw_master
GROUP BY year
ORDER BY year;