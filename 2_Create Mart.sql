-- ==========================================================================================================================================
-- Tracking Hotel Cancellations Across Booking Channels (Create Mart) +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- ==========================================================================================================================================


CREATE OR REPLACE TABLE hotel_bi.mart_channel_monthly AS
SELECT
  d.month_start AS arrival_month,
  f.hotel,
  c.channel_group,
  f.lead_time_group,
  f.is_repeated_row,
  COUNT(*) AS bookings,
  SUM(f.is_canceled) AS lost_bookings,
  SUM(f.room_value) AS room_value,
  SUM(f.lost_room_value) AS lost_room_value
FROM hotel_bi.fact_booking AS f
JOIN hotel_bi.dim_date AS d ON f.arrival_date = d.arrival_date
JOIN hotel_bi.dim_channel AS c ON f.market_segment = c.market_segment
GROUP BY arrival_month, hotel, channel_group, lead_time_group, is_repeated_row;