# Write your MySQL query statement below
SELECT
    *
FROM (
    SELECT user_id,
        CONCAT(
            UPPER(LEFT(name, 1)),
            LOWER(SUBSTRING(name, 2))
        ) AS name
    FROM Users
) AS t
ORDER BY user_id;