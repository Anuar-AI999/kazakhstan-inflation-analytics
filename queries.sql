-- 1. Средний CPI по регионам
SELECT
    r.name AS region_name,
    ROUND(AVG(o.value), 2) AS avg_cpi
FROM observations o
JOIN regions r ON r.id = o.region_id
JOIN indicators i ON i.id = o.indicator_id
WHERE i.code = 'cpi_overall'
GROUP BY r.name
ORDER BY avg_cpi DESC;

-- 2. Динамика CPI по регионам месяц к месяцу
WITH t AS (
    SELECT
        r.name AS region_name,
        o.period,
        o.value,
        LAG(o.value) OVER (
            PARTITION BY o.region_id
            ORDER BY o.period
        ) AS prev_value
    FROM observations o
    JOIN regions r ON r.id = o.region_id
    JOIN indicators i ON i.id = o.indicator_id
    WHERE i.code = 'cpi_overall'
)
SELECT
    region_name,
    period,
    value,
    prev_value,
    ROUND(value - prev_value, 2) AS diff
FROM t
WHERE prev_value IS NOT NULL
ORDER BY region_name, period;

-- 3. Рейтинг регионов по последнему периоду
WITH latest_period AS (
    SELECT MAX(period) AS period
    FROM observations
)
SELECT
    r.name AS region_name,
    o.value,
    RANK() OVER (ORDER BY o.value DESC) AS value_rank
FROM observations o
JOIN regions r ON r.id = o.region_id
JOIN indicators i ON i.id = o.indicator_id
JOIN latest_period lp ON lp.period = o.period
WHERE i.code = 'cpi_overall'
ORDER BY value_rank;

-- 4. Регионы выше среднего по стране
WITH latest_period AS (
    SELECT MAX(period) AS period
    FROM observations
),
national_avg AS (
    SELECT AVG(o.value) AS avg_value
    FROM observations o
    JOIN indicators i ON i.id = o.indicator_id
    JOIN latest_period lp ON lp.period = o.period
    WHERE i.code = 'cpi_overall'
)
SELECT
    r.name AS region_name,
    o.value,
    na.avg_value
FROM observations o
JOIN regions r ON r.id = o.region_id
JOIN indicators i ON i.id = o.indicator_id
JOIN latest_period lp ON lp.period = o.period
CROSS JOIN national_avg na
WHERE i.code = 'cpi_overall'
  AND o.value > na.avg_value
ORDER BY o.value DESC;

-- 5. Резкие скачки CPI больше 0.50 пункта
WITH t AS (
    SELECT
        r.name AS region_name,
        o.period,
        o.value,
        LAG(o.value) OVER (
            PARTITION BY o.region_id
            ORDER BY o.period
        ) AS prev_value
    FROM observations o
    JOIN regions r ON r.id = o.region_id
    JOIN indicators i ON i.id = o.indicator_id
    WHERE i.code = 'cpi_overall'
)
SELECT
    region_name,
    period,
    value,
    prev_value,
    ROUND(ABS(value - prev_value), 2) AS abs_diff
FROM t
WHERE prev_value IS NOT NULL
  AND ABS(value - prev_value) > 0.50
ORDER BY abs_diff DESC;

-- 6. Проверка плана выполнения
EXPLAIN
SELECT *
FROM observations
WHERE region_id = 1;
