-- ==========================================================================================================================================
-- Tracking Hotel Cancellations Across Booking Channels (Validation) ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- ==========================================================================================================================================

SELECT
  '1. bookings' AS table_name,
  COUNT(*) AS total_bookings,
  SUM(is_canceled) AS lost_bookings,
  ROUND(SUM(room_value)) AS room_value,
  ROUND(SUM(lost_room_value)) AS lost_room_value
FROM hotel_bi.bookings

UNION ALL

SELECT
  '2. fact_booking',
  COUNT(*),
  SUM(is_canceled),
  ROUND(SUM(room_value)),
  ROUND(SUM(lost_room_value))
FROM hotel_bi.fact_booking

UNION ALL

SELECT
  '3. mart_channel_monthly',
  SUM(bookings),
  SUM(lost_bookings),
  ROUND(SUM(room_value)),
  ROUND(SUM(lost_room_value))
FROM hotel_bi.mart_channel_monthly

ORDER BY table_name;