--Найти все баны сроком не менее года с указанием ника забаненного и администратора

SELECT p.nickname as banned_player, a.nickname as admin, b.article, b.message
FROM bans b
JOIN players p ON b.banned_uuid = p.uuid
JOIN players a ON b.adm_uuid = a.uuid
WHERE (b.exp_time - b.time) >= INTERVAL '1 year';