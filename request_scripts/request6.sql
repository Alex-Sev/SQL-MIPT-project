--Найти всех игроков, которые получали мьюты за оскорбления (статья 4.1.1), с указанием количества мьютов

SELECT p.nickname, COUNT(m.muted_uuid) as mute_count
FROM players p
LEFT JOIN mutes m ON p.uuid = m.muted_uuid AND m.article = '4.1.1'
WHERE p.uuid IN (
    SELECT muted_uuid
    FROM mutes
    WHERE article = '4.1.1'
)
GROUP BY p.nickname
ORDER BY mute_count DESC;