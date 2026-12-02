# SQL Portfolio

Analytical MySQL queries on two relational databases, written to practice
turning business questions into SQL.

## Contents

| File | Database | Queries |
|---|---|---|
| `sql/video_game_sales.sql` | Video game sales by platform, genre, publisher and region | 6 |
| `sql/dvd_rental.sql` | DVD rental store (customers, rentals, films, actors, payments) | 5 |

Each query starts with a comment that states the question it answers.

## Skills demonstrated

- Multi-table `JOIN` (up to 6 tables)
- `GROUP BY` and `HAVING`
- Window functions: `RANK()`, `DENSE_RANK()` with `PARTITION BY`
- Top-N per group using derived tables
- Self-join (actor pairs)
- Date and string functions: `DATEDIFF`, `INTERVAL`, `CONCAT`, `GROUP_CONCAT`
- Calculated metrics (customer loyalty score, late returns)

## How to run

1. Install MySQL 8.0+ (window functions need 8.0 or newer).
2. Load the matching database (the databases were provided with the exercises and are not included here).
3. Open a `.sql` file in MySQL Workbench and run the queries one by one.

## Author

Romina Kavi · [LinkedIn](https://linkedin.com/in/romina-kavi) · [GitHub](https://github.com/RominaKavi)
