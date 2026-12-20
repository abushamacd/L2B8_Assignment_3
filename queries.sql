-- EventHive Lending · queries.sql
-- Database: PostgreSQL
-- Tables used: Users, Events, Bookings

-- Query 1
-- Find every booking with the attendee's name and the event's title, oldest booking first. Using inner join with all tables.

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


-- Query 2
-- Find events that have never been booked. Filter by subquery NOT EXISTS.

SELECT
  events.id AS event_id,
  events.title,
  events.category
FROM
  events
WHERE
  NOT EXISTS (
    SELECT
      *
    FROM
      bookings
    WHERE
      bookings.event_id = events.id
  )
ORDER BY
  events.id ASC;


-- Query 3
-- List tech events on or after 1 February 2027, 09:00 (UTC+6), that still have at least one available seat using multipale condition.

SELECT
  events.id AS event_id,
  events.title,
  events.available_seats,
  events.price
FROM
  events
WHERE
  events.category = 'tech'
  AND events.available_seats >= 1
  AND events.date >= '2027-02-01 09:00:00+06'
ORDER BY
  events.date ASC,
  events.id ASC;


-- Query 4
-- Find events with more than two confirmed bookings and show how many confirmed bookings, tickets sold and revenue each one has using aggregate function.

SELECT
  events.id AS event_id,
  events.title,
  COUNT(bookings.id) AS confirmed_bookings,
  SUM(bookings.tickets_booked) AS tickets_sold,
  SUM(bookings.total_price) AS revenue
FROM
  events
  INNER JOIN bookings ON bookings.event_id = events.id
WHERE
  bookings.status = 'confirmed'
GROUP BY
  events.id,
  events.title
HAVING
  COUNT(bookings.id) > 2
ORDER BY
  revenue DESC,
  events.id ASC;