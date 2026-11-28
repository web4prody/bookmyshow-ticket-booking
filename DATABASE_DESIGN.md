# BookMyShow - Database Design Documentation

## 1. Project Objective

Design a normalized MySQL database for a movie ticket booking platform that supports theatres, screens, movies, showtimes, seat inventory, bookings, and payments.

The database must support showtime retrieval and protect against conflicting seat holds.

## 2. Database Entities and Attributes

### Table 1: cities

| Attribute | Data Type | Constraint |
|---|---|---|
| city_id | INT | Primary Key, Auto Increment |
| city_name | VARCHAR(100) | NOT NULL, UNIQUE |

Example: `1, Hyderabad`

### Table 2: theatres

| Attribute | Data Type | Constraint |
|---|---|---|
| theatre_id | INT | Primary Key |
| theatre_name | VARCHAR(150) | NOT NULL |
| city_id | INT | Foreign Key |
| address | VARCHAR(255) | NOT NULL |

Example: `1, PVR Cinemas, 1, Hitech City`

### Table 3: screens

| Attribute | Data Type | Constraint |
|---|---|---|
| screen_id | INT | Primary Key |
| theatre_id | INT | Foreign Key |
| screen_name | VARCHAR(50) | NOT NULL |

Example: `1, 1, Screen 1`

### Table 4: seats

| Attribute | Data Type | Constraint |
|---|---|---|
| seat_id | INT | Primary Key |
| screen_id | INT | Foreign Key |
| seat_row | VARCHAR(5) | NOT NULL |
| seat_number | INT | NOT NULL |
| seat_type | VARCHAR(30) | NOT NULL |

Example: `1, 1, A, 1, REGULAR`

### Table 5: movies

| Attribute | Data Type | Constraint |
|---|---|---|
| movie_id | INT | Primary Key |
| movie_name | VARCHAR(150) | NOT NULL |
| language | VARCHAR(50) | NOT NULL |
| duration_minutes | INT | NOT NULL |

Example: `1, Kantara, Kannada, 150`

### Table 6: shows

| Attribute | Data Type | Constraint |
|---|---|---|
| show_id | INT | Primary Key |
| movie_id | INT | Foreign Key |
| screen_id | INT | Foreign Key |
| show_date | DATE | NOT NULL |
| start_time | TIME | NOT NULL |
| end_time | TIME | NOT NULL |

Example: `1, 1, 1, 2026-11-28, 10:00:00, 12:30:00`

### Table 7: show_seats

| Attribute | Data Type | Constraint |
|---|---|---|
| show_id | INT | Composite Primary Key |
| screen_id | INT | Foreign Key component |
| seat_id | INT | Composite Primary Key |
| status | ENUM | AVAILABLE, HELD, BOOKED |
| hold_token | VARCHAR(100) | Nullable |
| hold_expires_at | DATETIME(6) | Nullable |

Example: `1, 1, 1, AVAILABLE, NULL, NULL`

The primary key is `(show_id, seat_id)`.

### Table 8: users

| Attribute | Data Type | Constraint |
|---|---|---|
| user_id | INT | Primary Key |
| full_name | VARCHAR(100) | NOT NULL |
| email | VARCHAR(150) | UNIQUE |

Example: `1, Rahul Sharma, rahul@example.com`

### Table 9: bookings

| Attribute | Data Type | Constraint |
|---|---|---|
| booking_id | INT | Primary Key |
| user_id | INT | Foreign Key |
| show_id | INT | Foreign Key |
| booking_status | ENUM | PENDING, CONFIRMED, CANCELLED, EXPIRED |
| total_amount | DECIMAL(10,2) | NOT NULL |
| created_at | DATETIME(6) | Default current timestamp |

Example: `1, 1, 1, PENDING, 250.00, 2026-11-28 10:00:00`

This is an illustrative booking row; the provided sample data does not insert a booking.

### Table 10: booking_seats

| Attribute | Data Type | Constraint |
|---|---|---|
| booking_id | INT | Composite Primary Key |
| show_id | INT | Foreign Key component |
| seat_id | INT | Composite Primary Key |
| price | DECIMAL(10,2) | NOT NULL |

Example: `1, 1, 1, 250.00`

This is an illustrative row, not an inserted sample record.

### Table 11: payments

| Attribute | Data Type | Constraint |
|---|---|---|
| payment_id | INT | Primary Key |
| booking_id | INT | Foreign Key |
| provider_payment_id | VARCHAR(150) | UNIQUE |
| amount | DECIMAL(10,2) | NOT NULL |
| payment_status | ENUM | INITIATED, SUCCESS, FAILED, REFUNDED |

Example: `1, 1, PAY001, 250.00, SUCCESS`

This is an illustrative row, not an inserted sample record.

### Table 12: payment_webhook_events

| Attribute | Data Type | Constraint |
|---|---|---|
| event_id | VARCHAR(150) | Primary Key |
| payment_id | INT | Foreign Key |
| event_type | VARCHAR(100) | NOT NULL |
| processed_at | DATETIME(6) | Default current timestamp |

Example: `EVT001, 1, payment.success, 2026-11-28 10:05:00`

This is an illustrative row, not an inserted sample record.

## 3. Database Normalization

**First Normal Form (1NF):** All columns contain atomic values, and each table has a key.

**Second Normal Form (2NF):** Non-key attributes depend on complete candidate keys rather than only part of a composite key.

**Third Normal Form (3NF):** Movie, theatre, city, and screen information is separated to reduce transitive dependencies.

**Boyce-Codd Normal Form (BCNF):** Under the intended business rules, nontrivial functional dependencies are determined by candidate keys. For example, a physical seat is identified by `(screen_id, seat_row, seat_number)`.

The design assumes that screen identifiers and seat identifiers are globally unique, and that the declared uniqueness constraints represent the relevant business keys.

## 4. P1 - SQL Implementation

The executable table creation statements are available in `schema.sql`.

Sample INSERT statements are available in `sample_data.sql`.

The schema includes primary keys, foreign keys, unique constraints, and indexes.

## 5. P2 - Show Listing Query

The executable SQL is available in `queries.sql`.

Example theatre: PVR Cinemas

Example date: 2026-11-28

| Movie | Showtime |
|---|---|
| Kantara | 10:00 AM |
| Kantara | 06:00 PM |
| Pushpa 2 | 11:00 AM |
| Pushpa 2 | 04:00 PM |

The project also includes a recursive SQL query to generate the next seven calendar dates.

## 6. Concurrency and Seat Locking

The `show_seats` table maintains availability separately for each show.

A conditional SQL UPDATE acquires a seat hold only when the seat is available or its previous hold has expired.

### Test Results

- User A attempts to hold seat A1: Success (`1` row updated).
- User B attempts to hold the same seat: Rejected (`0` rows updated).
- Seat remains HELD by User A.

This test verifies sequential hold protection. It does not constitute a simultaneous load test.

### Expired Holds

Each hold has an expiry timestamp. A cleanup SQL statement can release expired holds. A production system requires a scheduled worker for automatic cleanup.

### Payment Idempotency

The `payment_webhook_events` table has a unique event ID to support duplicate-event detection.

A complete webhook implementation must combine event insertion, payment updates, and booking confirmation in a single transaction.

### Production Considerations

A full production implementation would additionally require Redis integration, atomic multi-seat booking transactions, webhook workers, and load testing with multiple concurrent clients.

## 7. SQL Files

- `schema.sql` - Database table creation
- `sample_data.sql` - Sample entries
- `queries.sql` - Showtime and seven-day queries
- `concurrency.sql` - Seat locking
- `README.md` - Project instructions

## 8. Conclusion

The project demonstrates normalized database design, successful theatre-specific showtime queries, and foundational seat-hold protection using MySQL transactions.

The SQL submission covers P1 and P2, while full production-scale concurrency and payment processing remain outside the implemented scope.
