-- Query 1

SELECT
  bookings.id AS booking_id,
  users.name AS attendee_name,
  events.id AS event_id,
  events.title AS event_title,
  bookings.tickets_booked,
  bookings.total_price,
  bookings.status
FROM
  bookings
  INNER JOIN users ON users.id = bookings.attendee_id
  INNER JOIN events ON events.id = bookings.event_id
ORDER BY
  bookings.id ASC;

  -- query 2
SELECT
    events.id AS event_id,
    events.title,
    events.category
FROM events

ORDER BY events.id ASC;