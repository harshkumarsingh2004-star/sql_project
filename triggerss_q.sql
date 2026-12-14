USE social_network_v2;
SHOW TRIGGERS;

INSERT INTO Follow (follower_id, following_id)
VALUES (1, 1);

INSERT INTO PostLike (user_id, post_id)
VALUES (1, 1);
