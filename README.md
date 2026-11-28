# BookMyShow Ticket Booking System

## Project Overview

This project implements the MySQL database design for a movie ticket booking platform similar to BookMyShow.

It supports movie listings, theatre screens, showtimes, seat availability, bookings, payments, and seat-hold management.

## Technologies Used

- MySQL 8
- OneCompiler (Online MySQL Editor)
- Visual Studio Code
- GitHub

## P1 - Database Design

The project contains 12 normalized tables:

1. cities
2. theatres
3. screens
4. seats
5. movies
6. shows
7. show_seats
8. users
9. bookings
10. booking_seats
11. payments
12. payment_webhook_events

### Database Normalization

- **1NF:** Each column contains atomic values.
- **2NF:** Non-key attributes depend on complete candidate keys.
- **3NF:** Transitive dependencies are separated into related tables.
- **BCNF:** The design uses candidate keys and functional dependencies to avoid redundant relationships.

### Seat Locking

Seat availability is maintained in the `show_seats` table.

A conditional SQL UPDATE is used to acquire a seat hold.

A seat can be:

- AVAILABLE
- HELD
- BOOKED

Each hold includes a token and an expiry timestamp.

### Concurrency Test Results

Test 1: User A attempts to acquire seat A1.

Result: `seats_acquired = 1`

Test 2: User B attempts to acquire the same seat while User A's hold is active.

Result: `user_b_seats_acquired = 0`

The sequential test confirms that the second request cannot overwrite an active hold. Simultaneous load testing is not included.

## P2 - Show Listing

The project includes a SQL query to display all movies and showtimes for a selected theatre and date.

Example:

- Theatre: PVR Cinemas
- Date: 2026-11-28
- Movies: Kantara and Pushpa 2

The query successfully returns the corresponding showtimes.

An additional query generates the next seven dates using a recursive common table expression.

## Project Files

- `schema.sql` - Database tables and constraints
- `sample_data.sql` - Sample database records
- `queries.sql` - Show listing and date queries
- `concurrency.sql` - Seat-hold transaction
- `README.md` - Project documentation

## How to Run

1. Open https://onecompiler.com/mysql
2. Select MySQL.
3. Paste and execute `schema.sql`.
4. Append and execute `sample_data.sql`.
5. Execute the queries from `queries.sql`.
6. Execute the seat-locking tests.
7. Verify the results.

In OneCompiler, combining the scripts in order is recommended when each run starts with a fresh database.

## Scope and Limitations

The project demonstrates normalized database design, show listing queries, and basic seat-hold protection.

Redis-based holds, automatic background cleanup, complete payment webhook processing, and high-volume load testing are architectural considerations and have not been implemented.

## Conclusion

The project demonstrates a normalized MySQL schema for movie ticket booking, successful showtime retrieval, and foundational protection against duplicate active seat holds.


## Submission Information

This project contains the MySQL database design,
sample data, show listing queries, and seat locking tests
for the BookMyShow ticket booking scenario.