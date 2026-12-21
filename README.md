# EventHive_db Event & Ticket Booking System

## Project Overview
EventHive_db is a PostgreSQL database project for an event and ticket booking platform.  
It stores users, events and bookings, and answers practical questions such as which events have never received a booking, which upcoming tech events still have open seats, and how much each popular event has earned.

The project shows relational design (primary keys, foreign keys, constraints) together with the four core SQL query types: joins, existence checks, filtering and grouping.

---

## Design Considerations
- The database has three tables: users, events and bookings.
- One user can book the same event more than once, and one event can be booked by many users.
- Both attendees and organizers can book tickets, except an organizer can only book tickets for events run by someone else.
- Roles and booking statuses use CHECK constraints instead of ENUM types, so the allowed values are easy to change later.
- A booking keeps its total price as calculated at the time of booking. A later change to an event's ticket price does not change earlier bookings.
- Cancelling a booking restores its seats and keeps the record in the booking history, while excluding it from ticket sales and revenue.
- The number of available seats for an event always stays between zero and total seats.
- Passwords are stored as hashes, never as plain text.
- Every table has `created_at` and `updated_at` timestamps that fill in automatically, and `updated_at` refreshes whenever a row changes.
- SQL keywords are written in UPPERCASE and every table has a short alias to keep the queries readable.

---

## Database Tables

### Users Table
Stores the accounts that use EventHive as attendees or organizers.

Attributes:
- id (Primary Key, auto-generated)
- name (required)
- email (Unique, required)
- password (required, hashed)
- role (attendee or organizer, default attendee)
- created_at, updated_at

---

### Events Table
Stores the events created by organizers, including capacity, seat availability and ticket price.

Attributes:
- id (Primary Key, auto-generated)
- title (required, not unique because different events can share a title)
- description (required)
- category (required)
- date (required, date and time with timezone)
- location (required)
- total_seats (required, greater than 0)
- available_seats (required, between 0 and total_seats, starts equal to total_seats)
- price (required, 0 or more, two decimal places)
- organizer_id (Foreign Key referencing Users)
- created_at, updated_at

---

### Bookings Table
Stores every ticket reservation and keeps the booking history. It links users and events.

Attributes:
- id (Primary Key, auto-generated)
- event_id (Foreign Key referencing Events)
- attendee_id (Foreign Key referencing Users)
- tickets_booked (required, at least 1)
- total_price (required, 0 or more, two decimal places, fixed at booking time)
- status (confirmed or cancelled, default confirmed)
- created_at, updated_at

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| User organizes events | 1:N | N:1 | An organizer can run zero or more events. Each event has one organizer. |
| User makes bookings | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one user. |
| Event receives bookings | 1:N | N:1 | An event can have zero or more bookings. Each booking is for one event. |
| Users ↔ Events (Attendance) | M:N | M:N | A user can attend many events and an event can have many attendees. The bookings table sits in the middle and holds the extra data such as ticket count, total price and status. The organizer relationship is separate. |

---

## ERD
Your viewable ERD diagram link (Lucidchart, diagrams.net, DrawSQL, or another ERD tool. Make sure viewers have read access, then paste it here)

```mermaid
erDiagram
    users ||--o{ events : "User organizes events (1:N / N:1)"
    users ||--o{ bookings : "User makes bookings (1:N / N:1)"
    events ||--o{ bookings : "Event receives bookings (1:N / N:1)"

    users {
        int id PK
        varchar name "NOT NULL"
        varchar email UK "NOT NULL"
        text password "NOT NULL, hashed"
        varchar role "NOT NULL, default attendee, attendee or organizer"
        timestamptz created_at "NOT NULL, auto"
        timestamptz updated_at "NOT NULL, auto"
    }

    events {
        int id PK
        varchar title "NOT NULL, not unique"
        text description "NOT NULL"
        varchar category "NOT NULL"
        timestamptz date "NOT NULL"
        varchar location "NOT NULL"
        int total_seats "NOT NULL, > 0"
        int available_seats "NOT NULL, 0 to total_seats"
        numeric price "NOT NULL, >= 0, 2 decimals"
        int organizer_id FK "NOT NULL"
        timestamptz created_at "NOT NULL, auto"
        timestamptz updated_at "NOT NULL, auto"
    }

    bookings {
        int id PK
        int event_id FK "NOT NULL"
        int attendee_id FK "NOT NULL"
        int tickets_booked "NOT NULL, >= 1"
        numeric total_price "NOT NULL, >= 0, 2 decimals"
        varchar status "NOT NULL, default confirmed, confirmed or cancelled"
        timestamptz created_at "NOT NULL, auto"
        timestamptz updated_at "NOT NULL, auto"
    }