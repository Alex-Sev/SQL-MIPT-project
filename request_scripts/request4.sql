--Найти игроков, которые получали варны за гриферство (статья 3.1)

SELECT nickname
FROM players p
WHERE EXISTS (
    SELECT 1
    FROM warnings w
    WHERE w.warned_uuid = p.uuid AND w.article = '3.1'
);