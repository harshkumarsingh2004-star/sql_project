# Social Network Database

A MySQL mini project that models a social network. It includes users, posts, follows, likes, triggers, sample data, queries, a view, and stored procedures.

## Database schema

The database is named `social_network_v2` and contains four tables:

- **Users** — usernames, email addresses, join dates, and account privacy.
- **Post** — posts and their authors.
- **Follow** — follower and following relationships.
- **PostLike** — users’ likes on posts.

Foreign keys keep relationships consistent, and `ON DELETE CASCADE` removes related records when a user or post is deleted.

## Features

- Triggers prevent users from following themselves or liking their own posts.
- Queries demonstrate joins, aggregation, subqueries, views, and window functions.
- The `vw_post_engagement` view summarizes likes for each post.
- Stored procedures retrieve a user’s posts, followers, total likes, and feed.
- Sample users, posts, follows, and likes are included.

## Files

| File | Purpose |
|---|---|
| `Untitled-1.sql` | Creates the database and tables, adds triggers and sample data, and includes basic checks. |
| `02_queries.sql` | Runs example queries and creates the view and stored procedures. |
| `triggerss_q.sql` | Contains statements that test the triggers’ rejection of self-follows and likes on one’s own posts. |

## Requirements

- MySQL 8.0 or later

## Run the scripts

Run these files in MySQL Workbench or another MySQL client, in this order:

1. `Untitled-1.sql`
2. `02_queries.sql`

To test the triggers, run each `INSERT` in `triggerss_q.sql` separately. Each should be rejected with an error from its corresponding trigger.

> **Note:** `Untitled-1.sql` starts with `DROP DATABASE IF EXISTS social_network_v2`. Running it will delete and recreate that database if it already exists.
