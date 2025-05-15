--Вывести среднее количество нарушений (баны+варны+мьють) по командам

SELECT team,
       COUNT(*) as violations,
       AVG(COUNT(*)) OVER () as avg_violations_per_team
FROM (
    SELECT p.team, b.banned_uuid FROM bans b JOIN players p ON b.banned_uuid = p.uuid
    UNION ALL
    SELECT p.team, w.warned_uuid FROM warnings w JOIN players p ON w.warned_uuid = p.uuid
    UNION ALL
    SELECT p.team, m.muted_uuid FROM mutes m JOIN players p ON m.muted_uuid = p.uuid
) as violations
WHERE team IS NOT NULL
GROUP BY team
ORDER BY violations DESC;