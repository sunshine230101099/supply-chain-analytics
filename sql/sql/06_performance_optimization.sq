-- Supply Chain Analytics | PostgreSQL

-- Run once on a fresh recommendations table; repeating the INSERT creates duplicates.

-- Query 26: Create business recommendations table

CREATE TABLE IF NOT EXISTS business_recommendations (
    recommendation_id SERIAL PRIMARY KEY,
    market VARCHAR(100) NOT NULL,
    region VARCHAR(100) NOT NULL,
    risk_level VARCHAR(30) NOT NULL,
    recommendation TEXT NOT NULL,
    status VARCHAR(30) DEFAULT 'Pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CHECK (
        risk_level IN (
            'Critical Risk',
            'High Risk',
            'Medium Risk',
            'Low Risk'
        )
    ),

    CHECK (
        status IN (
            'Pending',
            'In Progress',
            'Completed'
        )
    )
);

-- Query 27: Insert business recommendations

INSERT INTO business_recommendations (
    market,
    region,
    risk_level,
    recommendation
)
VALUES
(
    'Europe',
    'Western Europe',
    'Critical Risk',
    'Investigate delivery delays and low profit margin'
),
(
    'Africa',
    'Central Africa',
    'High Risk',
    'Review pricing, discounts and operating costs'
),
(
    'Pacific Asia',
    'Southeast Asia',
    'High Risk',
    'Improve delivery performance'
)
RETURNING *;

-- Query 28: Update recommendation status

UPDATE business_recommendations
SET status = 'In Progress'
WHERE market = 'Europe'
    AND region = 'Western Europe'
RETURNING *;

-- Query 29: Safe deletion using transaction

BEGIN;

DELETE FROM business_recommendations
WHERE market = 'Africa'
    AND region = 'Central Africa'
RETURNING *;

ROLLBACK;

SELECT *
FROM business_recommendations
ORDER BY recommendation_id;

-- Query 30: Commit recommendation update

BEGIN;

UPDATE business_recommendations
SET status = 'In Progress'
WHERE market = 'Pacific Asia'
    AND region = 'Southeast Asia'
RETURNING *;
COMMIT;

SELECT *
FROM business_recommendations
ORDER BY recommendation_id;
