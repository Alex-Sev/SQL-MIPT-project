--Найти всех игроков из команды Minetopia с вечной подпиской, отсортированных по дате первого входа

SELECT nickname, first_entry_time
FROM players
WHERE team = 'Minetopia' AND sub_type = 'lifetime'
ORDER BY first_entry_time;