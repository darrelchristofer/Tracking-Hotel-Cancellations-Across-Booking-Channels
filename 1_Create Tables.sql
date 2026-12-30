-- ==========================================================================================================================================
-- Tracking Hotel Cancellations Across Booking Channels (Create Tables) +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- ==========================================================================================================================================

-- 1. Dates: one row per arrival date
CREATE OR REPLACE TABLE hotel_bi.dim_date AS
SELECT DISTINCT
  arrival_date,
  EXTRACT(YEAR FROM arrival_date) AS year,
  EXTRACT(MONTH FROM arrival_date) AS month,
  DATE_TRUNC(arrival_date, MONTH) AS month_start   -- take the first day of the month
FROM hotel_bi.bookings;

-- 2. Channels: one row per market segment
CREATE OR REPLACE TABLE hotel_bi.dim_channel AS
SELECT DISTINCT
  market_segment,
  CASE
    WHEN market_segment = 'Online TA' THEN 'OTA'
    WHEN market_segment = 'Offline TA/TO' THEN 'Offline agents'
    WHEN market_segment = 'Direct' THEN 'Direct'
    WHEN market_segment = 'Groups' THEN 'Groups'
    WHEN market_segment = 'Corporate' THEN 'Corporate'
    ELSE 'Other'
  END AS channel_group
FROM hotel_bi.bookings;

-- 3. Bookings: one row per booking, only the columns we need
CREATE OR REPLACE TABLE hotel_bi.fact_booking AS
SELECT
  booking_id,
  arrival_date,      -- connects to dim_date
  market_segment,    -- connects to dim_channel
  hotel,
  country,
  lead_time_group,
  total_nights,
  room_value,
  lost_room_value,
  is_canceled,       -- 1 = lost booking (cancelled or no-show)
  is_repeated_row
FROM hotel_bi.bookings;