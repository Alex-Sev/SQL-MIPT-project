--Найти игроков с наибольшим количеством нарушений (баны+варны+мьюты+кики)

SELECT p.nickname,
       (SELECT COUNT(*) FROM bans WHERE banned_uuid = p.uuid) +
       (SELECT COUNT(*) FROM warnings WHERE warned_uuid = p.uuid) +
       (SELECT COUNT(*) FROM mutes WHERE muted_uuid = p.uuid) +
       (SELECT COUNT(*) FROM kicks WHERE kicked_uuid = p.uuid) as total_violations
FROM players p
ORDER BY total_violations DESC
LIMIT 8 OFFSET 0;