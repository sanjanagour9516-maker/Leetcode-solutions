# Write your MySQL query statement below
WITH Departmentcount AS(
    SELECT employee_id,
        COUNT(*) AS total
    FROM Employee
    GROUP BY employee_id
)
SELECT
    e.employee_id ,
    e.department_id
FROM Employee e
JOIN Departmentcount d
ON e.employee_id = d.employee_id
WHERE e.primary_flag = 'Y'
OR d.total = 1;