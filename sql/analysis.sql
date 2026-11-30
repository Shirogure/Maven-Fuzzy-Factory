use toy_store;

-- 1
SELECT
        DATE_FORMAT(s.created_at, '%Y-%m')   AS luna,
        COUNT(DISTINCT s.website_session_id) AS sesiuni,
        COUNT(o.order_id)                    AS comenzi,
        SUM(o.price_usd)                     AS venit_usd
FROM website_sessions s
LEFT JOIN orders o ON o.website_session_id = s.website_session_id
GROUP BY DATE_FORMAT(s.created_at, '%Y-%m')
ORDER BY luna;

-- 2 Doar lunile complete, cu variații procentuale (window function LAG)
WITH lunar AS (
    SELECT
        DATE_FORMAT(s.created_at, '%Y-%m')   AS luna,
        COUNT(DISTINCT s.website_session_id) AS sesiuni,
        COUNT(o.order_id)                    AS comenzi,
        SUM(o.price_usd)                     AS venit_usd
    FROM website_sessions s
    LEFT JOIN orders o ON o.website_session_id = s.website_session_id
    WHERE s.created_at >= '2012-04-01' AND s.created_at < '2015-03-01'
    GROUP BY DATE_FORMAT(s.created_at, '%Y-%m')
)

SELECT
    luna, sesiuni, comenzi, venit_usd,
    ROUND(100 * (sesiuni   / LAG(sesiuni, 1)    OVER (ORDER BY luna) - 1), 1) AS sesiuni_mom_pct,
    ROUND(100 * (venit_usd / LAG(venit_usd, 1)  OVER (ORDER BY luna) - 1), 1) AS venit_mom_pct,
    ROUND(100 * (sesiuni   / LAG(sesiuni, 12)   OVER (ORDER BY luna) - 1), 1) AS sesiuni_yoy_pct,
    ROUND(100 * (venit_usd / LAG(venit_usd, 12) OVER (ORDER BY luna) - 1), 1) AS venit_yoy_pct
FROM lunar
ORDER BY luna;

-- 3 Zi a săptămânii (lunile complete)
SELECT
    WEEKDAY(s.created_at)                AS zi_nr,           -- 0 = luni ... 6 = duminică
    DAYNAME(s.created_at)                AS zi,
    COUNT(DISTINCT s.website_session_id) AS sesiuni,
    COUNT(DISTINCT DATE(s.created_at))   AS zile_in_perioada,
    ROUND(COUNT(DISTINCT s.website_session_id) / COUNT(DISTINCT DATE(s.created_at)), 0) AS sesiuni_pe_zi,
    COUNT(o.order_id)                    AS comenzi,
    SUM(o.price_usd)                     AS venit_usd,
    ROUND(100 * COUNT(o.order_id) / COUNT(DISTINCT s.website_session_id), 2) AS conv_pct
FROM website_sessions s
LEFT JOIN orders o ON o.website_session_id = s.website_session_id
WHERE s.created_at >= '2012-04-01' AND s.created_at < '2015-03-01'
GROUP BY WEEKDAY(s.created_at), DAYNAME(s.created_at)
ORDER BY zi_nr;

-- 4 Ora din zi (lunile complete)
SELECT
    HOUR(s.created_at)                   AS ora,
    COUNT(DISTINCT s.website_session_id) AS sesiuni,
    ROUND(100 * COUNT(DISTINCT s.website_session_id)
          / SUM(COUNT(DISTINCT s.website_session_id)) OVER (), 1) AS pct_din_sesiuni,
    COUNT(o.order_id)                    AS comenzi,
    ROUND(100 * COUNT(o.order_id) / COUNT(DISTINCT s.website_session_id), 2) AS conv_pct
FROM website_sessions s
LEFT JOIN orders o ON o.website_session_id = s.website_session_id
WHERE s.created_at >= '2012-04-01' AND s.created_at < '2015-03-01'
GROUP BY HOUR(s.created_at)
ORDER BY ora;

-- 5 168 de rânduri: 7 zile x 24 de ore
SELECT
    WEEKDAY(created_at) AS zi_nr,
    DAYNAME(created_at) AS zi,
    HOUR(created_at)    AS ora,
    COUNT(*)            AS sesiuni
FROM website_sessions
WHERE created_at >= '2012-04-01' AND created_at < '2015-03-01'
GROUP BY WEEKDAY(created_at), DAYNAME(created_at), HOUR(created_at)
ORDER BY zi_nr, ora;

