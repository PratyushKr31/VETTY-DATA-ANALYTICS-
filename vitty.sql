'''Question 1'''
SELECT
DATE_FORMAT(purchase_time, '%Y-%m') AS month,
COUNT(*) AS purchase_count
FROM transactions
WHERE refund_time IS NULL
GROUP BY month
ORDER BY month;
'''Only non-refunded rows (refund_time IS NULL) are counted.
DATE_FORMAT('%Y-%m') groups by year-month.'''

'''question 2'''

SELECT store_id, COUNT(*) AS txn_count
FROM transactions
WHERE YEAR(purchase_time) = 2020 AND MONTH(purchase_time) = 10
GROUP BY store_id
HAVING COUNT(*) >= 5;
'''Only one transaction exists in Oct 2020. No store has ≥5 transactions.'''

'''question 3'''
SELECT
store_id,
MIN(TIMESTAMPDIFF(MINUTE, purchase_time, refund_time)) AS shortest_interval_min
FROM transactions
WHERE refund_time IS NOT NULL
GROUP BY store_id;
'''Calculates the shortest refund interval (in minutes) for each store where refunds occurred.'''

'''question 4'''
WITH first_order AS (
SELECT store_id,
gross_transaction_value,
ROW_NUMBER() OVER (PARTITION BY store_id ORDER BY purchase_time ASC) AS rn
FROM transactions
)
SELECT store_id, gross_transaction_value
FROM first_order
WHERE rn = 1;
'''Finds the gross transaction value of the first purchase for each store.'''

'''question 5'''
WITH first_purchase AS (
    SELECT
buyer_id,
item_id,
        store_id,
        ROW_NUMBER() OVER (PARTITION BY buyer_id ORDER BY purchase_time ASC) AS rn
    FROM transactions
)
SELECT i.item_name, COUNT(*) AS freq
FROM first_purchase fp
JOIN items i
    ON fp.store_id = i.store_id
   AND fp.item_id = i.item_id
WHERE rn = 1
GROUP BY i.item_name
ORDER BY freq DESC
LIMIT 1;
'''Finds the most frequently purchased item among first-time buyers.'''

'''question 6'''
SELECT
    *,
    CASE
        WHEN refund_time IS NOT NULL
             AND TIMESTAMPDIFF(HOUR, purchase_time, refund_time) <= 72
        THEN 1 ELSE 0
    END AS refund_processable_flag
FROM transactions;

'''Adds a flag indicating if a refund was processed within 72 hours of purchase.'''

'''question 7'''
WITH ranked AS (
    SELECT *,
        ROW_NUMBER() OVER (PARTITION BY buyer_id ORDER BY purchase_time ASC) AS rn
    FROM transactions
    WHERE refund_time IS NULL
)
SELECT *
FROM ranked
WHERE rn = 2;
'''Finds the second purchase made by each buyer, excluding refunded transactions.'''

'''question 8'''
WITH ranked AS (
    SELECT
        buyer_id,
        purchase_time,
        ROW_NUMBER() OVER (PARTITION BY buyer_id ORDER BY purchase_time ASC) AS rn
    FROM transactions
)
SELECT buyer_id, purchase_time AS second_transaction_time
FROM ranked
WHERE rn = 2;
'''Finds the purchase time of the second transaction for each buyer.'''
