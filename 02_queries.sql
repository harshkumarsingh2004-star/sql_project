USE social_network_v2;

-- ==========================================
-- QUERY 1: LATEST 5 POSTS OF A USER
-- ==========================================

SELECT post_id, caption, created_at
FROM Post
WHERE user_id = 1
ORDER BY created_at DESC
LIMIT 5;

-- ==========================================
-- QUERY 2: NUMBER OF LIKES PER POST
-- ==========================================

SELECT p.post_id, p.caption,
       COUNT(pl.user_id) AS like_count
FROM Post p
LEFT JOIN PostLike pl
ON p.post_id = pl.post_id
GROUP BY p.post_id, p.caption;

-- ==========================================
-- QUERY 3: USERS WITH MORE THAN 3 FOLLOWERS
-- ==========================================

SELECT u.user_id, u.username,
       COUNT(f.follower_id) AS follower_count
FROM Users u
JOIN Follow f
ON u.user_id = f.following_id
GROUP BY u.user_id, u.username
HAVING COUNT(f.follower_id) > 3;

-- ==========================================
-- QUERY 4: FEED OF USER 2
-- ==========================================

SELECT u.username AS author,
       p.post_id, p.caption, p.created_at
FROM Follow f
JOIN Post p
ON f.following_id = p.user_id
JOIN Users u
ON p.user_id = u.user_id
WHERE f.follower_id = 2
ORDER BY p.created_at DESC;

-- ==========================================
-- QUERY 5: POSTS WITH ZERO LIKES
-- ==========================================

SELECT p.post_id, p.caption
FROM Post p
LEFT JOIN PostLike pl
ON p.post_id = pl.post_id
WHERE pl.post_id IS NULL;

-- ==========================================
-- QUERY 6: USERS WHO NEVER POSTED
-- ==========================================

SELECT u.user_id, u.username
FROM Users u
WHERE NOT EXISTS (
    SELECT 1
    FROM Post p
    WHERE p.user_id = u.user_id
);

-- ==========================================
-- QUERY 7: POSTS WITH ABOVE AVERAGE LIKES
-- ==========================================

SELECT p.post_id, p.caption,
       COUNT(pl.user_id) AS like_count
FROM Post p
LEFT JOIN PostLike pl
ON p.post_id = pl.post_id
GROUP BY p.post_id, p.caption
HAVING COUNT(pl.user_id) > (
    SELECT AVG(like_cnt)
    FROM (
        SELECT COUNT(pl2.user_id) AS like_cnt
        FROM Post p2
        LEFT JOIN PostLike pl2
        ON p2.post_id = pl2.post_id
        GROUP BY p2.post_id
    ) AS avg_table
);

-- ==========================================
-- QUERY 8: FOLLOWERS NOT FOLLOWED BACK
-- ==========================================

SELECT u.user_id, u.username
FROM Follow f
JOIN Users u
ON f.follower_id = u.user_id
WHERE f.following_id = 1
AND f.follower_id NOT IN (
    SELECT following_id
    FROM Follow
    WHERE follower_id = 1
);

-- ==========================================
-- QUERY 9: CREATE VIEW FOR POST ENGAGEMENT
-- ==========================================

CREATE OR REPLACE VIEW vw_post_engagement AS
SELECT p.post_id,
       u.username,
       p.caption,
       p.created_at,
       COUNT(pl.user_id) AS total_likes
FROM Post p
JOIN Users u
ON p.user_id = u.user_id
LEFT JOIN PostLike pl
ON p.post_id = pl.post_id
GROUP BY p.post_id, u.username,
         p.caption, p.created_at;

SELECT *
FROM vw_post_engagement
ORDER BY total_likes DESC;

-- ==========================================
-- QUERY 10: RANK EACH USER'S POSTS BY LIKES
-- ==========================================

SELECT u.username,
       p.post_id,
       p.caption,
       COUNT(pl.user_id) AS total_likes,
       RANK() OVER (
           PARTITION BY p.user_id
           ORDER BY COUNT(pl.user_id) DESC
       ) AS post_rank
FROM Post p
JOIN Users u
ON p.user_id = u.user_id
LEFT JOIN PostLike pl
ON p.post_id = pl.post_id
GROUP BY u.username, p.post_id,
         p.user_id, p.caption;

-- ==========================================
-- PROCEDURE 1: GET POSTS OF A SPECIFIC USER
-- ==========================================

DROP PROCEDURE IF EXISTS GetUserPosts;

CREATE PROCEDURE GetUserPosts(IN uid INT)
SELECT *
FROM Post
WHERE user_id = uid
ORDER BY created_at DESC;

CALL GetUserPosts(1);

-- ==========================================
-- PROCEDURE 2: GET FOLLOWERS OF A USER
-- ==========================================

DROP PROCEDURE IF EXISTS GetFollowers;

CREATE PROCEDURE GetFollowers(IN uid INT)
SELECT u.user_id, u.username
FROM Users u
JOIN Follow f
ON u.user_id = f.follower_id
WHERE f.following_id = uid;

CALL GetFollowers(1);

-- ==========================================
-- PROCEDURE 3: GET TOTAL LIKES OF A USER
-- ==========================================

DROP PROCEDURE IF EXISTS GetTotalLikes;

CREATE PROCEDURE GetTotalLikes(IN uid INT)
SELECT COUNT(pl.user_id) AS total_likes
FROM Post p
JOIN PostLike pl
ON p.post_id = pl.post_id
WHERE p.user_id = uid;

CALL GetTotalLikes(1);

-- ==========================================
-- PROCEDURE 4: GENERATE USER FEED
-- ==========================================

DROP PROCEDURE IF EXISTS GetUserFeed;

CREATE PROCEDURE GetUserFeed(IN uid INT)
SELECT u.username,
       p.post_id,
       p.caption,
       p.created_at
FROM Follow f
JOIN Post p
ON f.following_id = p.user_id
JOIN Users u
ON p.user_id = u.user_id
WHERE f.follower_id = uid
ORDER BY p.created_at DESC;

CALL GetUserFeed(2);

-- ==========================================
-- DISPLAY ALL TRIGGERS
-- ==========================================

SHOW TRIGGERS;

-- ==========================================
-- DISPLAY ALL STORED PROCEDURES
-- ==========================================

SHOW PROCEDURE STATUS
WHERE Db = 'social_network_v2';

-- ==========================================
-- DISPLAY ALL VIEWS
-- ==========================================

SHOW FULL TABLES WHERE Table_type = 'VIEW';

-- ==========================================
-- VERIFY NUMBER OF RECORDS
-- ==========================================

SELECT COUNT(*) AS total_users FROM Users;

SELECT COUNT(*) AS total_posts FROM Post;

SELECT COUNT(*) AS total_follows FROM Follow;

SELECT COUNT(*) AS total_likes FROM PostLike;

-- ==========================================
-- TEST TRIGGER 1: PREVENT SELF FOLLOW
-- RUN SEPARATELY
-- ==========================================

-- INSERT INTO Follow (follower_id, following_id)
-- VALUES (1, 1);

-- ==========================================
-- TEST TRIGGER 2: PREVENT LIKING OWN POST
-- RUN SEPARATELY
-- ==========================================

-- INSERT INTO PostLike (user_id, post_id)
-- VALUES (1, 1);

-- ==========================================
-- DEMONSTRATE ON DELETE CASCADE
-- RUN SEPARATELY
-- ==========================================

-- SELECT * FROM PostLike WHERE post_id = 1;

-- DELETE FROM Post WHERE post_id = 1;

-- SELECT * FROM PostLike WHERE post_id = 1;