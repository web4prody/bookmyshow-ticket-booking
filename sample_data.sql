
INSERT INTO cities (city_name)
VALUES ('Hyderabad'), ('Bengaluru');

INSERT INTO theatres (theatre_name, city_id, address)
VALUES
('PVR Cinemas', 1, 'Hitech City'),
('INOX Cinemas', 1, 'Gachibowli');

INSERT INTO screens (theatre_id, screen_name)
VALUES
(1, 'Screen 1'),
(1, 'Screen 2'),
(2, 'Screen 1');

INSERT INTO seats
(screen_id, seat_row, seat_number, seat_type)
VALUES
(1, 'A', 1, 'REGULAR'),
(1, 'A', 2, 'REGULAR'),
(1, 'A', 3, 'PREMIUM'),
(2, 'A', 1, 'REGULAR'),
(2, 'A', 2, 'REGULAR');

INSERT INTO movies
(movie_name, language, duration_minutes)
VALUES
('Kantara', 'Kannada', 150),
('Pushpa 2', 'Telugu', 200),
('Interstellar', 'English', 169);

INSERT INTO shows
(movie_id, screen_id, show_date, start_time, end_time)
VALUES
(1, 1, '2026-11-28', '10:00:00', '12:30:00'),
(2, 2, '2026-11-28', '11:00:00', '14:20:00'),
(1, 1, '2026-11-28', '18:00:00', '20:30:00'),
(2, 2, '2026-11-28', '16:00:00', '19:20:00'),
(3, 3, '2026-11-28', '20:00:00', '22:49:00'),
(1, 1, '2026-11-29', '10:00:00', '12:30:00');

INSERT INTO show_seats (show_id, screen_id, seat_id)
SELECT sh.show_id, sh.screen_id, s.seat_id
FROM shows sh
JOIN seats s ON s.screen_id = sh.screen_id;

INSERT INTO users (full_name, email)
VALUES
('Rahul Sharma', 'rahul@example.com'),
('Priya Reddy', 'priya@example.com');

SELECT * FROM movies;
SELECT * FROM shows;
SELECT * FROM show_seats;
