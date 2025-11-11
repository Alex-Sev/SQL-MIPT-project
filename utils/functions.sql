--Возвращаем текущий статус игрока
CREATE OR REPLACE FUNCTION get_player_status(p_uuid UUID)
RETURNS TABLE (
    is_banned BOOLEAN,
    ban_reason TEXT,
    ban_expires TIMESTAMP,
    is_muted BOOLEAN,
    mute_expires TIMESTAMP,
    warnings_count INTEGER
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        EXISTS(SELECT 1 FROM bans WHERE banned_uuid = p_uuid AND (exp_time IS NULL OR exp_time > NOW())),
        (SELECT message FROM bans WHERE banned_uuid = p_uuid ORDER BY time DESC LIMIT 1),
        (SELECT exp_time FROM bans WHERE banned_uuid = p_uuid ORDER BY time DESC LIMIT 1),
        EXISTS(SELECT 1 FROM mutes WHERE muted_uuid = p_uuid AND (exp_time IS NULL OR exp_time > NOW())),
        (SELECT exp_time FROM mutes WHERE muted_uuid = p_uuid ORDER BY time DESC LIMIT 1),
        (SELECT COUNT(*) FROM warnings WHERE warned_uuid = p_uuid);
END;
$$ LANGUAGE plpgsql;

--Добавляем наказание в базу данных
CREATE OR REPLACE PROCEDURE add_punishment(
    p_type VARCHAR(10),
    p_player_uuid UUID,
    p_admin_uuid UUID,
    p_reason TEXT,
    p_duration INTERVAL DEFAULT NULL
)
AS $$
DECLARE
    v_previous_bans INT;
    v_new_exp_time TIMESTAMP;
BEGIN
    IF p_type = 'BAN' THEN
        SELECT COUNT(*) INTO v_previous_bans
        FROM bans
        WHERE banned_uuid = p_player_uuid;

        IF v_previous_bans > 0 AND p_duration IS NOT NULL THEN
            p_duration := p_duration * (1 + LEAST(v_previous_bans * 0.5, 3));
        END IF;
    END IF;

    v_new_exp_time := NOW() + p_duration;

    CASE p_type
        WHEN 'BAN' THEN
            INSERT INTO bans(banned_uuid, adm_uuid, article, time, exp_time, message)
            VALUES (p_player_uuid, p_admin_uuid, 'AUTO', NOW(), v_new_exp_time, p_reason);
        WHEN 'MUTE' THEN
            INSERT INTO mutes(muted_uuid, adm_uuid, article, time, exp_time, message)
            VALUES (p_player_uuid, p_admin_uuid, 'AUTO', NOW(), v_new_exp_time, p_reason);
        WHEN 'WARN' THEN
            INSERT INTO warnings(warned_uuid, adm_uuid, article, time, exp_time, message)
            VALUES (p_player_uuid, p_admin_uuid, 'AUTO', NOW(), v_new_exp_time, p_reason);
        WHEN 'KICK' THEN
            INSERT INTO kicks(kicked_uuid, adm_uuid, article, time, message)
            VALUES (p_player_uuid, p_admin_uuid, 'AUTO', NOW(), p_reason);
        ELSE
            RAISE EXCEPTION 'Unknown punishment type: %', p_type;
    END CASE;
END;
$$ LANGUAGE plpgsql;

--Возваращаем имя статьи по её номеру
CREATE OR REPLACE FUNCTION get_article_name(article_number VARCHAR)
RETURNS TEXT AS $$
DECLARE
    article_name TEXT;
BEGIN
    SELECT name INTO article_name
    FROM violation_articles
    WHERE number = article_number;

    IF NOT FOUND THEN
        RETURN NULL;
    END IF;

    RETURN article_name;
END;
$$ LANGUAGE plpgsql;