-- queries.sql : sample queries for the demonstration (run after schema.sql and data.sql)
USE healthlens;

-- Q1. List all districts of Kerala (JOIN)
SELECT d.district_id, d.district_name, s.state_name
FROM district d JOIN state s ON s.state_code = d.state_code
WHERE s.state_name = 'Kerala'
ORDER BY d.district_name;

-- Q2. Number of districts in each state (GROUP BY, COUNT)
SELECT s.state_name, COUNT(*) AS districts
FROM state s JOIN district d ON d.state_code = s.state_code
GROUP BY s.state_code, s.state_name
ORDER BY districts DESC;

-- Q3. Average health insurance coverage (indicator 12) per state in NFHS-5 (JOIN of 3 tables, AVG)
SELECT s.state_name, ROUND(AVG(v.value), 1) AS avg_insurance_pct
FROM indicator_value v
JOIN district d ON d.district_id = v.district_id
JOIN state s    ON s.state_code  = d.state_code
WHERE v.indicator_no = 12 AND v.round_name = 'NFHS-5'
GROUP BY s.state_code, s.state_name
ORDER BY avg_insurance_pct DESC;

-- Q4. Top 5 districts by out-of-pocket expenditure per public delivery (indicator 39, NFHS-5)
SELECT d.district_name, s.state_name, v.value AS oope_rs
FROM indicator_value v
JOIN district d ON d.district_id = v.district_id
JOIN state s    ON s.state_code  = d.state_code
WHERE v.indicator_no = 39 AND v.round_name = 'NFHS-5'
ORDER BY v.value DESC
LIMIT 5;

-- Q5. Districts whose OOPE is above the overall NFHS-5 average (SUBQUERY)
SELECT d.district_name, s.state_name, v.value AS oope_rs
FROM indicator_value v
JOIN district d ON d.district_id = v.district_id
JOIN state s    ON s.state_code  = d.state_code
WHERE v.indicator_no = 39 AND v.round_name = 'NFHS-5'
  AND v.value > (SELECT AVG(value) FROM indicator_value
                 WHERE indicator_no = 39 AND round_name = 'NFHS-5')
ORDER BY v.value DESC;

-- Q6. States whose average insurance coverage is below the national district average (GROUP BY + HAVING + subquery)
SELECT s.state_name, ROUND(AVG(v.value), 1) AS avg_insurance_pct
FROM indicator_value v
JOIN district d ON d.district_id = v.district_id
JOIN state s    ON s.state_code  = d.state_code
WHERE v.indicator_no = 12 AND v.round_name = 'NFHS-5'
GROUP BY s.state_code, s.state_name
HAVING AVG(v.value) < (SELECT AVG(value) FROM indicator_value
                       WHERE indicator_no = 12 AND round_name = 'NFHS-5')
ORDER BY avg_insurance_pct;

-- Q7. Change in insurance coverage from NFHS-4 to NFHS-5 for each district (SELF JOIN)
SELECT d.district_name, s.state_name,
       a.value AS nfhs4, b.value AS nfhs5, ROUND(b.value - a.value, 1) AS change_pp
FROM indicator_value a
JOIN indicator_value b ON b.district_id = a.district_id AND b.indicator_no = a.indicator_no
JOIN district d ON d.district_id = a.district_id
JOIN state s    ON s.state_code  = d.state_code
WHERE a.indicator_no = 12 AND a.round_name = 'NFHS-4' AND b.round_name = 'NFHS-5'
ORDER BY change_pp DESC
LIMIT 10;

-- Q8. Districts surveyed in NFHS-5 but not in NFHS-4 (NOT EXISTS)
SELECT d.district_name, s.state_name
FROM district d JOIN state s ON s.state_code = d.state_code
WHERE NOT EXISTS (SELECT 1 FROM indicator_value v
                  WHERE v.district_id = d.district_id AND v.round_name = 'NFHS-4')
ORDER BY s.state_name, d.district_name;

-- Q9. Rank of each district inside its state by OOPE, NFHS-5 (WINDOW FUNCTION)
SELECT s.state_name, d.district_name, v.value AS oope_rs,
       RANK() OVER (PARTITION BY s.state_code ORDER BY v.value DESC) AS rank_in_state
FROM indicator_value v
JOIN district d ON d.district_id = v.district_id
JOIN state s    ON s.state_code  = d.state_code
WHERE v.indicator_no = 39 AND v.round_name = 'NFHS-5'
ORDER BY s.state_name, rank_in_state;

-- Q10. Indicators grouped by unit (JOIN with lookup table)
SELECT u.unit_name, COUNT(*) AS indicators
FROM indicator i JOIN unit u ON u.unit_id = i.unit_id
GROUP BY u.unit_id, u.unit_name;

-- Q11. Indicators with the fewest observations (data coverage check)
SELECT i.indicator_no, i.indicator_name, COUNT(*) AS observations
FROM indicator i JOIN indicator_value v ON v.indicator_no = i.indicator_no
GROUP BY i.indicator_no, i.indicator_name
ORDER BY observations ASC
LIMIT 5;

-- Q12. District name used in more than one state
SELECT district_name, COUNT(*) AS states_using_name
FROM district GROUP BY district_name HAVING COUNT(*) > 1;

-- Q13. View: one row per district for NFHS-5 with key indicators, then query it
CREATE OR REPLACE VIEW v_district_nfhs5 AS
SELECT d.district_id, d.district_name, s.state_name,
       MAX(CASE WHEN v.indicator_no = 12 THEN v.value END) AS insurance_pct,
       MAX(CASE WHEN v.indicator_no = 39 THEN v.value END) AS oope_rs,
       MAX(CASE WHEN v.indicator_no = 42 THEN v.value END) AS institutional_births_pct,
       MAX(CASE WHEN v.indicator_no = 73 THEN v.value END) AS stunted_pct
FROM indicator_value v
JOIN district d ON d.district_id = v.district_id
JOIN state s    ON s.state_code  = d.state_code
WHERE v.round_name = 'NFHS-5'
GROUP BY d.district_id, d.district_name, s.state_name;

SELECT * FROM v_district_nfhs5 WHERE insurance_pct > 70 ORDER BY oope_rs DESC;

-- Q14. DML demo inside a transaction (rolled back so the data stays unchanged)
START TRANSACTION;
UPDATE indicator_value SET value = value + 1
WHERE district_id = 1 AND indicator_no = 12 AND round_name = 'NFHS-5';
SELECT district_id, value FROM indicator_value
WHERE district_id = 1 AND indicator_no = 12 AND round_name = 'NFHS-5';
ROLLBACK;

-- Q15. Constraint demonstrations (each statement below is EXPECTED to fail; run one at a time)
-- INSERT INTO district (district_name, state_code) VALUES ('Test', 'ZZ');        -- FK violation
-- INSERT INTO state (state_code, state_name) VALUES ('k1', 'Test State');         -- CHECK (code must be 2 capital letters)
-- INSERT INTO indicator_value VALUES (1, 12, 'NFHS-5', -5, DEFAULT);             -- CHECK value >= 0 (and duplicate PK)
-- INSERT INTO state (state_code, state_name) VALUES ('XX', 'Kerala');            -- UNIQUE state_name
-- DELETE FROM state WHERE state_code = 'KL';                                     -- blocked by FK (ON DELETE RESTRICT)
