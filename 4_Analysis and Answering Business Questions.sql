-- ==========================================================================================================================================
-- Tracking Hotel Cancellations Across Booking Channels (Answering Business Questions) ++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- ==========================================================================================================================================

-- Q1. Which booking channels lose the most bookings?
SELECT
  channel_group,
  SUM(bookings) AS bookings,
  SUM(lost_bookings) AS lost_bookings,
  ROUND(100 * SUM(lost_bookings) / SUM(bookings), 1) AS cancellation_rate,
  ROUND(100 * SUM(lost_room_value) / SUM(room_value), 1) AS lost_value_share
FROM hotel_bi.mart_channel_monthly
WHERE is_repeated_row = FALSE
GROUP BY channel_group
ORDER BY lost_bookings DESC;

-- Q2. Are OTA bookings made far in advance cancelled more often?
SELECT
  lead_time_group,
  SUM(bookings) AS bookings,
  ROUND(100 * SUM(lost_bookings) / SUM(bookings), 1) AS cancellation_rate
FROM hotel_bi.mart_channel_monthly
WHERE is_repeated_row = FALSE
  AND channel_group = 'OTA'
GROUP BY lead_time_group
ORDER BY cancellation_rate;

-- Q3. Which hotel loses more OTA bookings?
SELECT
  hotel,
  SUM(bookings) AS bookings,
  ROUND(100 * SUM(lost_bookings) / SUM(bookings), 1) AS cancellation_rate,
  ROUND(SUM(lost_room_value)) AS lost_room_value
FROM hotel_bi.mart_channel_monthly
WHERE is_repeated_row = FALSE
  AND channel_group = 'OTA'
GROUP BY hotel
ORDER BY cancellation_rate DESC;

-- Q4. How does the OTA cancellation rate change each month?
WITH monthly AS (
  SELECT
    arrival_month,
    SUM(bookings) AS bookings,
    ROUND(100 * SUM(lost_bookings) / SUM(bookings), 1) AS cancellation_rate,
    ROUND(SUM(lost_room_value)) AS lost_room_value
  FROM hotel_bi.mart_channel_monthly
  WHERE is_repeated_row = FALSE
    AND channel_group = 'OTA'
  GROUP BY arrival_month
)
SELECT
  arrival_month,
  bookings,
  cancellation_rate,
  ROUND(cancellation_rate - LAG(cancellation_rate) OVER (ORDER BY arrival_month), 1) AS change_from_last_month,
  lost_room_value
FROM monthly
ORDER BY arrival_month;

-- Q5. Which OTA bookings should the team act on first?
WITH segments AS (
  SELECT
    hotel,
    lead_time_group,
    SUM(bookings) AS bookings,
    ROUND(100 * SUM(lost_bookings) / SUM(bookings), 1) AS cancellation_rate,
    SUM(lost_room_value) AS lost_room_value
  FROM hotel_bi.mart_channel_monthly
  WHERE is_repeated_row = FALSE
    AND channel_group = 'OTA'
  GROUP BY hotel, lead_time_group
)
SELECT
  RANK() OVER (ORDER BY lost_room_value DESC) AS priority,
  hotel,
  lead_time_group,
  bookings,
  cancellation_rate,
  ROUND(lost_room_value) AS lost_room_value,
  ROUND(100 * lost_room_value / SUM(lost_room_value) OVER (), 1) AS share_of_ota_loss
FROM segments
ORDER BY priority;

-- Q6. Do the results change if we keep the repeated rows?
SELECT
  channel_group,
  ROUND(100 * SUM(lost_bookings) / SUM(bookings), 1) AS rate_all_rows,
  ROUND(100 * SUM(CASE WHEN is_repeated_row = FALSE THEN lost_bookings ELSE 0 END)
            / SUM(CASE WHEN is_repeated_row = FALSE THEN bookings ELSE 0 END), 1) AS rate_without_repeated
FROM hotel_bi.mart_channel_monthly
GROUP BY channel_group
ORDER BY rate_all_rows DESC;