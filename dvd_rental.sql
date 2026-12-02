-- =============================================================================
-- DVD Rental Analysis (MySQL)
-- Database: DVD rental store data (Sakila-style schema, see README)
-- Tables used: customer, rental, inventory, film, film_actor, actor,
--              store, payment
-- =============================================================================


-- -----------------------------------------------------------------------------
-- Query 1: Customers with the most late returns
-- Question: Which 10 customers returned DVDs late most often?
-- Definition: a rental is late when the return date is later than
--             rental date + the film's allowed rental_duration (in days).
--             Rentals that are not returned yet (NULL return_date) are ignored.
-- -----------------------------------------------------------------------------
SELECT
    CONCAT(customer.first_name, ' ', customer.last_name) AS name,
    COUNT(*)                                             AS count
FROM customer
    JOIN rental    ON customer.customer_id = rental.customer_id
    JOIN inventory ON rental.inventory_id = inventory.inventory_id
    JOIN film      ON inventory.film_id = film.film_id
WHERE DATE(rental.return_date) > DATE(rental.rental_date) + INTERVAL film.rental_duration DAY
GROUP BY customer.customer_id
ORDER BY count DESC, name ASC
LIMIT 10;



-- -----------------------------------------------------------------------------
-- Query 2: Actor pairs who worked together most often
-- Question: Which 10 pairs of actors appear in the most films together?
-- Technique: self-join on film_actor; the condition actor_id1 < actor_id2
--            avoids duplicate pairs (A,B) / (B,A) and pairing an actor
--            with themselves.
-- -----------------------------------------------------------------------------
SELECT
    CONCAT(a1.first_name, ' ', a1.last_name) AS actor1,
    CONCAT(a2.first_name, ' ', a2.last_name) AS actor2,
    T1.film_count
FROM (
    SELECT
        fa1.actor_id AS actor_id1,
        fa2.actor_id AS actor_id2,
        COUNT(*)     AS film_count
    FROM film_actor AS fa1
        JOIN film_actor AS fa2
            ON fa1.film_id = fa2.film_id
           AND fa1.actor_id < fa2.actor_id
    GROUP BY fa1.actor_id, fa2.actor_id
) AS T1
    JOIN actor AS a1 ON T1.actor_id1 = a1.actor_id
    JOIN actor AS a2 ON T1.actor_id2 = a2.actor_id
ORDER BY T1.film_count DESC, actor1 ASC
LIMIT 10;


-- -----------------------------------------------------------------------------
-- Query 3: Customer loyalty score
-- Question: Which 50 customers rent most frequently relative to the period
--           between their first and last rental?
-- Definition: loyalty_score = number of rentals / (days between first and
--             last rental + 1). The +1 avoids division by zero for customers
--             whose rentals all happened on the same day.
-- -----------------------------------------------------------------------------
SELECT
    CONCAT(customer.first_name, ' ', customer.last_name) AS customer_name,
    MIN(rental.rental_date)                              AS first_rental_date,
    MAX(rental.rental_date)                              AS last_rental_date,
    COUNT(rental.rental_date)
        / (DATEDIFF(MAX(rental.rental_date), MIN(rental.rental_date)) + 1) AS loyalty_score
FROM customer
    JOIN rental ON customer.customer_id = rental.customer_id
GROUP BY customer.customer_id
ORDER BY loyalty_score DESC, customer_name ASC
LIMIT 50;


-- -----------------------------------------------------------------------------
-- Query 4: Number of films per actor
-- Question: How many films has each actor appeared in?
-- -----------------------------------------------------------------------------
SELECT
    CONCAT(actor.first_name, ' ', actor.last_name) AS name,
    COUNT(film_actor.film_id)                      AS count
FROM actor
    JOIN film_actor ON actor.actor_id = film_actor.actor_id
GROUP BY actor.actor_id
ORDER BY count DESC, name ASC;


-- -----------------------------------------------------------------------------
-- Query 5: Top 10 films by revenue in each store
-- Question: Which films generate the most payment revenue in each store?
-- Technique: RANK() per store inside a derived table, then filter on the rank.
-- Note: RANK() keeps ties, so a store can return more than 10 rows when films
--       share the same revenue. LIMIT 20 caps the output (2 stores x 10).
-- -----------------------------------------------------------------------------
SELECT
    store_id,
    title,
    total_sales,
    rank_in_store
FROM (
    SELECT
        store.store_id          AS store_id,
        film.title              AS title,
        SUM(payment.amount)     AS total_sales,
        RANK() OVER (
            PARTITION BY store.store_id
            ORDER BY SUM(payment.amount) DESC
        )                       AS rank_in_store
    FROM store
        JOIN inventory ON store.store_id = inventory.store_id
        JOIN rental    ON inventory.inventory_id = rental.inventory_id
        JOIN payment   ON rental.rental_id = payment.rental_id
        JOIN film      ON inventory.film_id = film.film_id
    GROUP BY store.store_id, film.film_id
) AS ranked
WHERE rank_in_store <= 10
ORDER BY store_id, total_sales DESC, title
LIMIT 20;
