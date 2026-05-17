-- ============================================================
-- Query 1: User Funnel by Age Group 
-- Identifies the drop-off rates at each stage of the customer journey, segmented by age demographics.
-- ============================================================
SELECT 
    funnel_step,
    funnel_name,
    SUM(CASE WHEN age_range = 'Unknown' THEN number_of_users ELSE 0 END) AS "unknown",
    SUM(CASE WHEN age_range = '18-24' THEN number_of_users ELSE 0 END) AS "18-24",
    SUM(CASE WHEN age_range = '25-34' THEN number_of_users ELSE 0 END) AS "25-34",
    SUM(CASE WHEN age_range = '35-44' THEN number_of_users ELSE 0 END) AS "35-44",
    SUM(CASE WHEN age_range = '45-54' THEN number_of_users ELSE 0 END) AS "45-54",
    SUM(number_of_users) AS total_users
FROM funnel_analysis
GROUP BY 1, 2
ORDER BY funnel_step;

-- ============================================================
-- Query 2: Ride Requests and Completed Trips by Location 
-- Compares service efficiency and fulfillment rates across New York and New Jersey.
-- ============================================================
SELECT 
    pickup_location, 
    COUNT(ride_id) AS request_count,
    COUNT(dropoff_ts) AS completed_rides,
    ROUND(COUNT(dropoff_ts) * 100.0 / COUNT(ride_id), 2) AS fulfillment_rate
FROM ride_requests
GROUP BY pickup_location
ORDER BY request_count DESC

-- ============================================================
-- Query 3: Customer Dissatisfaction by Location.
-- Calculates the average customer service rating based on the trip's pickup point to identify geographical service gaps.
-- ============================================================
SELECT 
    rr.pickup_location,
    ROUND(AVG(rev.rating),1) AS avg_location_rating,
    COUNT(rev.review_id) AS reviews_count
FROM ride_requests rr
JOIN reviews rev ON rr.ride_id = rev.ride_id
GROUP BY rr.pickup_location
HAVING COUNT(rev.review_id) > 5
ORDER BY avg_location_rating ASC;

-- ============================================================
-- Query 4: Text Reviews with Ratings from 1 to 3.
-- Extracts customer feedback to identify and categorize the primary drivers of dissatisfaction.
-- ============================================================
SELECT distinct
    rating, 
    review
FROM reviews 
WHERE rating <= 3 AND review IS NOT NULL
order by rating 
  
-- ============================================================
-- Query 5: Accepted vs. Canceled Rides.
-- Differentiates between operational bottlenecks and driver shortages by analyzing trip status transitions.
-- ============================================================
SELECT 
    CASE 
        WHEN accept_ts IS NULL AND cancel_ts IS NOT NULL THEN 'Not Accepted & Cancelled'
        WHEN accept_ts IS NOT NULL AND cancel_ts IS NOT NULL AND dropoff_ts IS NULL THEN 'Accepted & Cancelled'
        WHEN dropoff_ts IS NOT NULL THEN 'Completed'
        ELSE 'Other'
    END AS ride_status_category,
    COUNT(ride_id) AS total_rides,
    ROUND(COUNT(ride_id) * 100.0 / SUM(COUNT(ride_id)) OVER(), 2) AS percentage
FROM ride_requests
GROUP BY 1
ORDER BY 1;
```

