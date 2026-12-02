-- =============================================================================
-- Video Game Sales Analysis (MySQL)
-- Database: normalized video game sales data (see README for the schema)
-- Tables used: game, genre, platform, publisher, region, game_publisher,
--              game_platform, region_sales
-- =============================================================================


-- -----------------------------------------------------------------------------
-- Query 1: Average sales per platform
-- Question: Which platforms have the highest average sales per sales record?
-- Note: num_sales is stored per region, so this is the average over
--       (game on platform x region) records, not per game.
-- -----------------------------------------------------------------------------
SELECT
    platform.platform_name,
    AVG(region_sales.num_sales) AS Average
FROM platform
    JOIN game_platform ON platform.id = game_platform.platform_id
    JOIN region_sales  ON game_platform.id = region_sales.game_platform_id
GROUP BY platform.platform_name
ORDER BY Average DESC;


-- -----------------------------------------------------------------------------
-- Query 2: Top 20 best-selling releases worldwide
-- Question: Which 20 game / platform / publisher releases have the highest
--           total sales across all regions?
-- -----------------------------------------------------------------------------
SELECT
    game.game_name                  AS game_name,
    platform.platform_name          AS platform_name,
    game_platform.release_year      AS release_year,
    publisher.publisher_name,
    SUM(region_sales.num_sales)     AS global_sales
FROM game
    JOIN game_publisher ON game.id = game_publisher.game_id
    JOIN publisher      ON game_publisher.publisher_id = publisher.id
    JOIN game_platform  ON game_publisher.id = game_platform.game_publisher_id
    JOIN platform       ON game_platform.platform_id = platform.id
    JOIN region_sales   ON game_platform.id = region_sales.game_platform_id
GROUP BY
    game.game_name,
    platform.platform_name,
    game_platform.release_year,
    publisher.publisher_name
ORDER BY global_sales DESC
LIMIT 20;


-- -----------------------------------------------------------------------------
-- Query 3: Games available on many platforms
-- Question: Which games were released on more than 5 different platforms?
-- -----------------------------------------------------------------------------
SELECT
    game.game_name                              AS game_name,
    COUNT(DISTINCT game_platform.platform_id)   AS platform_count
FROM game
    JOIN game_publisher ON game.id = game_publisher.game_id
    JOIN game_platform  ON game_publisher.id = game_platform.game_publisher_id
GROUP BY game.game_name
HAVING platform_count > 5
ORDER BY platform_count DESC, game_name ASC;


-- -----------------------------------------------------------------------------
-- Query 4: Genre ranking per platform and overall
-- Question: For every platform, how do the genres rank by sales, and how does
--           each platform/genre pair rank against all other pairs?
-- Technique: two DENSE_RANK() window functions (partitioned and global).
-- -----------------------------------------------------------------------------
SELECT
    platform.platform_name  AS platform,
    genre.genre_name        AS genre,
    DENSE_RANK() OVER (
        PARTITION BY platform.platform_name
        ORDER BY SUM(region_sales.num_sales) DESC
    )                       AS genre_in_platform_rank,
    SUM(region_sales.num_sales) AS genre_sale,
    DENSE_RANK() OVER (
        ORDER BY SUM(region_sales.num_sales) DESC
    )                       AS total_rank
FROM genre
    JOIN game          ON genre.id = game.genre_id
    JOIN game_publisher ON game.id = game_publisher.game_id
    JOIN game_platform ON game_publisher.id = game_platform.game_publisher_id
    JOIN platform      ON game_platform.platform_id = platform.id
    JOIN region_sales  ON game_platform.id = region_sales.game_platform_id
GROUP BY platform.platform_name, genre.genre_name
ORDER BY total_rank, platform, genre;


-- -----------------------------------------------------------------------------
-- Query 5: Top 10 games in each region
-- Question: What are the 10 best-selling games in every sales region?
-- Technique: DENSE_RANK() per region inside a derived table, then filter
--            on the rank (Top-N per group).
-- -----------------------------------------------------------------------------
SELECT
    game_name,
    region_name,
    total_sales,
    rank_in_region
FROM (
    SELECT
        game.game_name              AS game_name,
        region.region_name          AS region_name,
        SUM(region_sales.num_sales) AS total_sales,
        DENSE_RANK() OVER (
            PARTITION BY region.region_name
            ORDER BY SUM(region_sales.num_sales) DESC
        )                           AS rank_in_region
    FROM game
        JOIN game_publisher ON game.id = game_publisher.game_id
        JOIN game_platform  ON game_publisher.id = game_platform.game_publisher_id
        JOIN region_sales   ON game_platform.id = region_sales.game_platform_id
        JOIN region         ON region_sales.region_id = region.id
    GROUP BY game.game_name, region.region_name
) AS ranked
WHERE rank_in_region <= 10
ORDER BY region_name, total_sales DESC, game_name;


-- -----------------------------------------------------------------------------
-- Query 6: Games with more than one publisher
-- Question: Which games were published by multiple publishers, and who are they?
-- Technique: GROUP_CONCAT to list publisher names in one column.
-- -----------------------------------------------------------------------------
SELECT
    game.game_name AS game_name,
    GROUP_CONCAT(publisher.publisher_name ORDER BY publisher.publisher_name ASC SEPARATOR ',') AS publishers
FROM game
    JOIN game_publisher ON game.id = game_publisher.game_id
    JOIN publisher      ON game_publisher.publisher_id = publisher.id
GROUP BY game.game_name
HAVING COUNT(DISTINCT publisher.publisher_name) > 1
ORDER BY game_name;
