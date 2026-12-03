# Write your MySQL query statement below
-- Split every string into one character per row


WITH RECURSIVE pos AS (
    SELECT content_id, content_text, 1 AS i
    FROM user_content
    WHERE CHAR_LENGTH(content_text) > 0
    UNION ALL
    SELECT content_id, content_text, i + 1
    FROM pos
    WHERE i < CHAR_LENGTH(content_text)
),
chars AS (
    SELECT
        content_id,
        content_text,
        i,
        SUBSTRING(content_text, i, 1) AS c,
        SUBSTRING(content_text, i - 1, 1) AS p,
        -- the whole word that contains position i
        CONCAT(
            SUBSTRING_INDEX(LEFT(content_text, i), ' ', -1),
            SUBSTRING_INDEX(SUBSTRING(content_text, i + 1), ' ', 1)
        ) AS w
    FROM pos
),
converted AS (
    SELECT
        content_id,
        content_text,
        i,
        CASE
            WHEN c = ' ' THEN c
            -- word starts with a non-letter: unchanged
            WHEN w NOT REGEXP '^[A-Za-z]' THEN c
            -- letters joined by hyphens: capitalize each part
            WHEN w REGEXP '^[A-Za-z]+(-[A-Za-z]+)+$' THEN
                CASE WHEN i = 1 OR p = ' ' OR p = '-' THEN UPPER(c) ELSE LOWER(c) END
            -- otherwise: capitalize only the first letter of the word
            ELSE
                CASE WHEN i = 1 OR p = ' ' THEN UPPER(c) ELSE LOWER(c) END
        END AS nc
    FROM chars
)
SELECT
    u.content_id,
    u.content_text AS original_text,
    COALESCE(
        (SELECT GROUP_CONCAT(cv.nc ORDER BY cv.i SEPARATOR '')
         FROM converted cv
         WHERE cv.content_id = u.content_id),
        ''
    ) AS converted_text
FROM user_content u
ORDER BY u.content_id;
