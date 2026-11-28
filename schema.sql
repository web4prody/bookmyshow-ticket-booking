
CREATE TABLE cities (
    city_id INT PRIMARY KEY AUTO_INCREMENT,
    city_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE theatres (
    theatre_id INT PRIMARY KEY AUTO_INCREMENT,
    theatre_name VARCHAR(150) NOT NULL,
    city_id INT NOT NULL,
    address VARCHAR(255) NOT NULL,
    FOREIGN KEY (city_id) REFERENCES cities(city_id)
);

CREATE TABLE screens (
    screen_id INT PRIMARY KEY AUTO_INCREMENT,
    theatre_id INT NOT NULL,
    screen_name VARCHAR(50) NOT NULL,
    FOREIGN KEY (theatre_id) REFERENCES theatres(theatre_id),
    UNIQUE (theatre_id, screen_name)
);

CREATE TABLE seats (
    seat_id INT PRIMARY KEY AUTO_INCREMENT,
    screen_id INT NOT NULL,
    seat_row VARCHAR(5) NOT NULL,
    seat_number INT NOT NULL,
    seat_type VARCHAR(30) NOT NULL,
    FOREIGN KEY (screen_id) REFERENCES screens(screen_id),
    UNIQUE (screen_id, seat_row, seat_number),
    UNIQUE (screen_id, seat_id)
);

CREATE TABLE movies (
    movie_id INT PRIMARY KEY AUTO_INCREMENT,
    movie_name VARCHAR(150) NOT NULL,
    language VARCHAR(50) NOT NULL,
    duration_minutes INT NOT NULL
);

CREATE TABLE shows (
    show_id INT PRIMARY KEY AUTO_INCREMENT,
    movie_id INT NOT NULL,
    screen_id INT NOT NULL,
    show_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id),
    FOREIGN KEY (screen_id) REFERENCES screens(screen_id),
    UNIQUE (screen_id, show_date, start_time),
    UNIQUE (show_id, screen_id),
    INDEX idx_show_schedule (show_date, screen_id, start_time)
);

CREATE TABLE show_seats (
    show_id INT NOT NULL,
    screen_id INT NOT NULL,
    seat_id INT NOT NULL,
    status ENUM('AVAILABLE','HELD','BOOKED')
        NOT NULL DEFAULT 'AVAILABLE',
    hold_token VARCHAR(100) NULL,
    hold_expires_at DATETIME(6) NULL,
    PRIMARY KEY (show_id, seat_id),
    FOREIGN KEY (show_id, screen_id)
        REFERENCES shows(show_id, screen_id),
    FOREIGN KEY (screen_id, seat_id)
        REFERENCES seats(screen_id, seat_id),
    INDEX idx_seat_status (show_id, status)
);

CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE
);

CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    show_id INT NOT NULL,
    booking_status ENUM(
        'PENDING','CONFIRMED','CANCELLED','EXPIRED'
    ) NOT NULL DEFAULT 'PENDING',
    total_amount DECIMAL(10,2) NOT NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (show_id) REFERENCES shows(show_id),
    UNIQUE (booking_id, show_id)
);

CREATE TABLE booking_seats (
    booking_id INT NOT NULL,
    show_id INT NOT NULL,
    seat_id INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (booking_id, seat_id),
    FOREIGN KEY (booking_id, show_id)
        REFERENCES bookings(booking_id, show_id),
    FOREIGN KEY (show_id, seat_id)
        REFERENCES show_seats(show_id, seat_id),
    INDEX idx_booking_seat (show_id, seat_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT NOT NULL,
    provider_payment_id VARCHAR(150) NOT NULL UNIQUE,
    amount DECIMAL(10,2) NOT NULL,
    payment_status ENUM(
        'INITIATED','SUCCESS','FAILED','REFUNDED'
    ) NOT NULL DEFAULT 'INITIATED',
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);

CREATE TABLE payment_webhook_events (
    event_id VARCHAR(150) PRIMARY KEY,
    payment_id INT NOT NULL,
    event_type VARCHAR(100) NOT NULL,
    processed_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    FOREIGN KEY (payment_id) REFERENCES payments(payment_id)
);

SELECT 'All 12 tables created successfully' AS result;
