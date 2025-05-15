CREATE OR REPLACE VIEW currently_banned_users AS
SELECT 
    p.uuid,
    p.nickname,
    p.first_entry_time,
    p.sub_type,
    p.team,
    b.article,
    b.time AS ban_time,
    b.exp_time AS ban_expiration,
    b.message AS ban_reason,
    b.adm_uuid AS banned_by,
    (SELECT COUNT(*) FROM bans WHERE banned_uuid = p.uuid AND time < b.time) AS previous_bans_count
FROM 
    players p
JOIN 
    bans b ON p.uuid = b.banned_uuid
WHERE 
    (b.exp_time > NOW())
    AND b.time = (
        SELECT MAX(time) 
        FROM bans 
        WHERE banned_uuid = p.uuid
    );