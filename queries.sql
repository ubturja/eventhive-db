-- Query 1: Booking history
-- Returns every booking (confirmed and cancelled) across all three tables.
-- Required columns: booking_id, attendee_name, event_id, event_title,
--                   tickets_booked, total_price, status

SELECT
    b.id AS booking_id,         -- Unique booking ID
    u.name AS attendee_name,    -- Name of the user who placed the booking
    e.id AS event_id,           -- ID of the booked event
    e.title AS event_title,     -- Title of the booked event
    b.tickets_booked,           -- Number of tickets reserved
    b.total_price,              -- Original price snapshot stored at booking time
    b.status                    -- Booking status ('confirmed' or 'cancelled')
FROM bookings AS b
INNER JOIN users AS u ON b.attendee_id = u.id   -- Match each booking to its attendee
INNER JOIN events AS e ON b.event_id = e.id     -- Match each booking to its event
ORDER BY b.id ASC;                              -- Lowest booking ID first


-- Query 2: Events with no booking history
-- Returns events that have zero rows in bookings (cancelled bookings still count).
-- Required columns: event_id, title, category

SELECT
    e.id AS event_id,           -- Unique event ID
    e.title,                    -- Event title
    e.category                  -- Event category
FROM events AS e
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings AS b
    WHERE b.event_id = e.id     -- Intentionally no status filter: cancelled rows count as history
)
ORDER BY e.id ASC;              -- Ascending event ID order


-- Query 3: Available tech events
-- Returns tech events with >= 1 open seat starting at or after the fixed Dhaka cutoff.
-- Required columns: event_id, title, available_seats, price

SELECT
    e.id AS event_id,           -- Unique event ID
    e.title,                    -- Event title
    e.available_seats,          -- Remaining unbooked seats
    e.price                     -- Current price per ticket
FROM events AS e
WHERE e.category = 'tech'                               -- Tech events only
  AND e.available_seats >= 1                            -- At least one seat still available
  AND e.date >= '2027-02-01 09:00:00+06'::TIMESTAMPTZ   -- Fixed Dhaka (UTC+06) cutoff, inclusive
ORDER BY e.date ASC, e.id ASC;                          -- Earliest start time, then smallest event ID


-- Query 4: Ticket sales and revenue
-- Reports events with strictly more than two confirmed bookings.
-- Required columns: event_id, title, confirmed_bookings, tickets_sold, revenue

SELECT
    e.id AS event_id,                       -- Unique event ID (keeps duplicate titles separate)
    e.title,                                -- Event title
    COUNT(b.id) AS confirmed_bookings,      -- Count of confirmed booking rows (not tickets)
    SUM(b.tickets_booked) AS tickets_sold,  -- Total confirmed tickets sold
    SUM(b.total_price) AS revenue           -- Revenue from snapshotted booking totals
FROM events AS e
INNER JOIN bookings AS b ON b.event_id = e.id
WHERE b.status = 'confirmed'                -- Exclude cancelled bookings before grouping
GROUP BY e.id, e.title                      -- Group by event ID so identical titles never merge
HAVING COUNT(b.id) > 2                      -- Strictly more than two confirmed bookings
ORDER BY revenue DESC, e.id ASC;            -- Highest revenue first; smaller event ID breaks ties