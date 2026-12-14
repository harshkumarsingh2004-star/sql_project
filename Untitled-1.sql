DROP DATABASE IF EXISTS social_network_v2;
CREATE DATABASE social_network_v2;
USE social_network_v2;

-- ==========================================
-- 1. USERS TABLE
-- ==========================================

CREATE TABLE Users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    joined_on DATE NOT NULL,
    is_private BOOLEAN DEFAULT FALSE
);

-- ==========================================
-- 2. POST TABLE
-- ==========================================

CREATE TABLE Post (
    post_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    caption TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
    ON DELETE CASCADE
);

-- ==========================================
-- 3. FOLLOW TABLE
-- ==========================================

CREATE TABLE Follow (
    follower_id INT NOT NULL,
    following_id INT NOT NULL,
    followed_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (follower_id, following_id),

    FOREIGN KEY (follower_id) REFERENCES Users(user_id)
    ON DELETE CASCADE,

    FOREIGN KEY (following_id) REFERENCES Users(user_id)
    ON DELETE CASCADE
);

-- ==========================================
-- 4. POSTLIKE TABLE
-- ==========================================

CREATE TABLE PostLike (
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    liked_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (user_id, post_id),

    FOREIGN KEY (user_id) REFERENCES Users(user_id)
    ON DELETE CASCADE,

    FOREIGN KEY (post_id) REFERENCES Post(post_id)
    ON DELETE CASCADE
);

-- ==========================================
-- 5. TRIGGER: PREVENT SELF FOLLOW
-- ==========================================

DELIMITER $$

CREATE TRIGGER prevent_self_follow
BEFORE INSERT ON Follow
FOR EACH ROW
BEGIN
    IF NEW.follower_id = NEW.following_id THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'User cannot follow himself';
    END IF;
END$$

-- ==========================================
-- 6. TRIGGER: PREVENT LIKING OWN POST
-- ==========================================

CREATE TRIGGER prevent_self_like
BEFORE INSERT ON PostLike
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Post
        WHERE post_id = NEW.post_id
        AND user_id = NEW.user_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'User cannot like his own post';
    END IF;
END$$

DELIMITER ;

-- ==========================================
-- 7. INSERT SAMPLE USERS
-- ==========================================

INSERT INTO Users
(username, email, joined_on, is_private)
VALUES
('aarav', 'aarav@example.com', '2025-01-10', FALSE),
('diya', 'diya@example.com', '2025-02-14', FALSE),
('kabir', 'kabir@example.com', '2025-03-05', TRUE),
('meera', 'meera@example.com', '2025-04-20', FALSE),
('rohan', 'rohan@example.com', '2025-05-12', FALSE),
('ananya', 'ananya@example.com', '2025-06-01', TRUE);

-- ==========================================
-- 8. INSERT SAMPLE POSTS
-- ==========================================

INSERT INTO Post (user_id, caption, created_at)
VALUES
(1, 'First day on the app!', '2026-01-01 09:00:00'),
(1, 'Morning coffee and code', '2026-01-05 10:30:00'),
(1, 'Weekend trek to Nandi Hills', '2026-01-10 07:15:00'),
(1, 'Learning SQL joins today', '2026-01-15 14:00:00'),
(1, 'Sunset from campus', '2026-01-20 18:10:00'),
(1, 'Mini project almost done!', '2026-01-25 20:00:00'),
(2, 'New sketchbook haul', '2026-01-12 11:45:00'),
(3, 'Late night debugging session', '2026-01-18 23:30:00'),
(4, 'Homemade pasta recipe', '2026-01-22 13:20:00'),
(6, 'Quiet Sunday reading', '2026-01-26 16:00:00');

-- ==========================================
-- 9. INSERT SAMPLE FOLLOWS
-- ==========================================

INSERT INTO Follow (follower_id, following_id)
VALUES
(2, 1),
(3, 1),
(4, 1),
(5, 1),
(1, 2),
(2, 3),
(2, 4);

-- ==========================================
-- 10. INSERT SAMPLE LIKES
-- ==========================================

INSERT INTO PostLike (user_id, post_id, liked_at)
VALUES
(2, 1, '2026-01-01 09:30:00'),
(3, 1, '2026-01-01 10:00:00'),
(4, 1, '2026-01-01 11:00:00'),
(5, 1, '2026-01-01 12:00:00'),
(2, 2, '2026-01-05 11:00:00'),
(3, 2, '2026-01-05 12:00:00'),
(2, 3, '2026-01-10 08:00:00'),
(3, 3, '2026-01-10 09:00:00'),
(4, 3, '2026-01-10 10:00:00'),
(5, 4, '2026-01-15 15:00:00'),
(6, 5, '2026-01-20 19:00:00'),
(2, 6, '2026-01-25 21:00:00'),
(1, 7, '2026-01-12 12:00:00'),
(3, 7, '2026-01-12 13:00:00'),
(4, 7, '2026-01-12 14:00:00'),
(1, 8, '2026-01-19 00:10:00'),
(1, 9, '2026-01-22 14:00:00'),
(2, 9, '2026-01-22 15:00:00');

-- ==========================================
-- 11. DISPLAY ALL TABLES AND RECORDS
-- ==========================================

SHOW TABLES;

SELECT * FROM Users;

SELECT * FROM Post;

SELECT * FROM Follow;

SELECT * FROM PostLike;

-- ==========================================
-- 12. DISPLAY ALL TRIGGERS
-- ==========================================

SHOW TRIGGERS;

-- ==========================================
-- 13. VERIFY RECORD COUNTS
-- ==========================================

SELECT COUNT(*) AS total_users FROM Users;

SELECT COUNT(*) AS total_posts FROM Post;

SELECT COUNT(*) AS total_follows FROM Follow;

SELECT COUNT(*) AS total_likes FROM PostLike;

-- ==========================================
-- 14. TRIGGER TESTING (RUN SEPARATELY)
-- ==========================================

-- INSERT INTO Follow (follower_id, following_id)
-- VALUES (1, 1);

-- INSERT INTO PostLike (user_id, post_id)
-- VALUES (1, 1);