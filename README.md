# EventHive - Event Booking System

## Project Overview

EventHive is a PostgreSQL database project for an event booking platform.
This repository stores users, events and bookings SQL queries, such as which bookings were made for which events, which events have never been booked, which upcoming tech events still have seats, and how much revenue the most popular events have earned.

The project shows relational design (primary keys, foreign keys, constraints) together with the four core SQL query types: joins, existence checks, filtering and grouping.

## Design Considerations

- The database has three tables: `users`, `events` and `bookings`.
- Foreign keys use ON DELETE RESTRICT, so a user or an event that still has related records cannot be deleted by mistake.
- Every table has created_at and updated_at timestamps with the time zone that fill in automatically.
- One user can book the same event more than once, and one event can be booked by many users.

## Database Tables

### Users Table

Stores the users information.

**Attributes:**

- `id` (Primary Key, auto-generated)
- `name` (required, up to 100 characters)
- `email` (Unique, required)
- `password` (required)
- `role` (`attendee` or `organizer`, default `attendee`)
- `created_at`, `updated_at`

### Events Table

Stores the events created by organizers. It links users table.

**Attributes:**

- `id` (Primary Key, auto-generated)
- `title` (required)
- `description`
- `category` (required)
- `date` (event date and time, with time zone)
- `location` (required)
- `total_seats` (greater than 0)
- `available_seats` (between 0 and `total_seats`)
- `price` (0 or more, two decimal places)
- `organizer_id` (Foreign Key referencing Users)
- `created_at`, `updated_at`

### Bookings Table

Stores every time a user books tickets for an event. It links users and events table.

**Attributes:**

- `id` (Primary Key, auto-generated)
- `event_id` (Foreign Key referencing Events)
- `attendee_id` (Foreign Key referencing Users)
- `tickets_booked` (1 or more)
- `total_price` (0 or more, fixed at booking time)
- `status` (`confirmed` or `cancelled`, default `confirmed`)
- `created_at`, `updated_at`

## Table Relationships

| Relationship               | Forward | Reverse | Meaning                                                                           |
| -------------------------- | ------- | ------- | --------------------------------------------------------------------------------- |
| Organizer (User) → Events  | 1:N     | N:1     | An organizer can create zero or more events. Each event belongs to one organizer. |
| Attendee (User) → Bookings | 1:N     | N:1     | An attendee can have zero or more bookings. Each booking belongs to one attendee. |
| Event → Bookings           | 1:N     | N:1     | An event can have zero or more bookings. Each booking is for one event.           |
| Users ↔ Events             | M:N     | M:N     | An attendee can book many events and an event can be booked by many attendees.    |

## ERD

[EventHive ERD](https://drawsql.app/teams/abushamacd/diagrams/eventhive)

## queries.sql Explanation

All four queries are written in the `queries.sql` file, in order, and each one is labelled with a comment.

### Query 1: Booking history

**Requirement:**
Find every booking return with the booking ID, attendee’s name, event ID, event title, ticket quantity, original booking total, and status. Include cancelled bookings and order by booking ID from lowest to highest.

**Explanation:**
The `bookings` table is joined to `users` through `attendee_id` and to `events` through `event_id`, both with `INNER JOIN`.
Every booking has a valid attendee and a valid event because of the foreign keys, so no booking is lost. Confirmed and cancelled bookings both appear, and sorted by booking ID

### Query 2: Events with no booking history

**Requirement:**
Find events that have never received a booking. An event with only cancelled bookings still has booking history. Return the event ID, title, and category in ascending event ID order.

**Explanation:**
For each event, the inner `SELECT` looks for any row in `bookings` that points to it.
`NOT EXISTS` keeps the event only when that search finds nothing.
An event whose only booking was cancelled still has booking history, so it is not listed. The result is sorted by event ID.

### Query 3: Available tech events

**Requirement:**
Find events in the tech category that have at least one available seat and start on or after 1 February 2027 at 09:00 in Dhaka (2027-02-01 09:00:00+06). Use this fixed cutoff even if you run the query on another day. Return the event ID, title, available seats, and price. Sort by start time, then event ID, both ascending.

**Explanation:**
Three conditions are joined with `AND`: the category is `tech`, `available_seats` is at least 1, and the event `date` is on or after `2027-02-01 09:00:00+06`.
A sold-out event is filtered out, and so is any event that starts before the given time. The result is sorted by event date, then by event ID.

### Query 4: Ticket sales and revenue

**Requirement:**
Find only events with more than two confirmed bookings. For each qualifying event, show its ID, title, number of confirmed bookings, total tickets sold, and revenue from confirmed bookings. Keep events with the same title separate. Show the highest revenue first. If two events have the same revenue, show the smaller event ID first.

**Explanation:**
`WHERE bookings.status = 'confirmed'` removes cancelled bookings before the grouping happens, because `WHERE` filters rows.
`GROUP BY events.id, events.title` makes one group per event, so each event is counted separately.
`COUNT` and `SUM` then calculate the confirmed bookings, tickets sold and revenue of each group.
`HAVING COUNT(bookings.id) > 2` removes groups with two or fewer confirmed bookings, because `HAVING` filters groups after the aggregates are calculated.
The result is sorted by revenue (highest first), then by event ID.

## Key Features

- Clean three-table design with proper keys and constraints
- Role, total_seats, available_seats, price, tickets_booked, total_price, booking status protected by a `CHECK` constraint
- Apply table join, condition check, subquires, aggregate functions in quires.
- Use of `INNER JOIN`, `NOT EXISTS`, `WHERE`, `GROUP BY`, `HAVING`, `COUNT` and `SUM`
- Queries tested in PostgreSQL against a sample dataset

## Viva Video

[Viva Video](https://drive.google.com/drive/folders/1rkK1tbZLWNBjv3Xx9K20v6XmlzpF_Mex?usp=sharing)

## Conclusion

EventHive shows how an event booking platform can be modelled with three related tables and queried with joins, existence checks, filters and grouped reports.
