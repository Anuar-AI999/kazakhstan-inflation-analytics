INSERT INTO regions (name) VALUES
('Almaty city'),
('Astana city'),
('Shymkent city'),
('Akmola region'),
('Aktobe region'),
('Karaganda region'),
('Kostanay region'),
('Pavlodar region'),
('Mangystau region'),
('Turkistan region');

INSERT INTO indicators (code, name, unit) VALUES
('cpi_overall', 'Consumer price index, overall', 'percent'),
('cpi_food', 'Consumer price index, food products', 'percent'),
('cpi_nonfood', 'Consumer price index, non-food products', 'percent'),
('cpi_services', 'Consumer price index, paid services', 'percent');

WITH months AS (
    SELECT
        gs::date AS period,
        ROW_NUMBER() OVER (ORDER BY gs) - 1 AS month_n
    FROM generate_series(date '2024-01-01', date '2025-12-01', interval '1 month') AS gs
)
INSERT INTO observations (region_id, indicator_id, period, value)
SELECT
    r.id,
    i.id,
    m.period,
    ROUND(
        CASE i.code
            WHEN 'cpi_overall'  THEN 100 + (r.id * 0.35) + (m.month_n * 0.28)
            WHEN 'cpi_food'     THEN 100 + (r.id * 0.42) + (m.month_n * 0.33)
            WHEN 'cpi_nonfood'  THEN 100 + (r.id * 0.30) + (m.month_n * 0.22)
            WHEN 'cpi_services' THEN 100 + (r.id * 0.48) + (m.month_n * 0.26)
        END,
        2
    ) AS value
FROM regions r
CROSS JOIN indicators i
CROSS JOIN months m;
