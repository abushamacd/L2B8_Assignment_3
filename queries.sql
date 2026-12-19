-- Query 1

SELECT
  *
FROM
  bookings
  INNER JOIN users ON users.id = bookings.attendee_id
  INNER JOIN events ON events.id = bookings.event_id
ORDER BY
  bookings.id ASC;