USE movie_db;

DROP VIEW IF EXISTS vw_top_movies;
CREATE VIEW vw_top_movies AS
SELECT movie_id, title, genre, language, average_rating
FROM Movies
WHERE average_rating > 0
ORDER BY average_rating DESC
LIMIT 10;

DROP VIEW IF EXISTS vw_available_shows;
CREATE VIEW vw_available_shows AS
SELECT 
    s.show_id, 
    m.movie_id,
    m.title AS movie_title, 
    m.language,
    t.name AS theater_name, 
    t.location, 
    s.show_time, 
    s.price, 
    s.available_seats
FROM Shows s
JOIN Movies m ON s.movie_id = m.movie_id
JOIN Theaters t ON s.theater_id = t.theater_id
WHERE s.show_time > NOW() AND s.available_seats > 0
ORDER BY s.show_time ASC;


DROP TRIGGER IF EXISTS after_rating_insert;
DELIMITER //
CREATE TRIGGER after_rating_insert
AFTER INSERT ON Ratings
FOR EACH ROW
BEGIN
    UPDATE Movies 
    SET average_rating = (
        SELECT AVG(rating_score) FROM Ratings WHERE movie_id = NEW.movie_id
    )
    WHERE movie_id = NEW.movie_id;
END //
DELIMITER ;


DROP PROCEDURE IF EXISTS BookTicket;
DELIMITER //
CREATE PROCEDURE BookTicket(
    IN p_user_id INT,
    IN p_show_id INT,
    IN p_seat_count INT,
    OUT p_status VARCHAR(50)
)
BEGIN
    DECLARE v_seats INT;
    DECLARE v_price DECIMAL(10, 2);

    START TRANSACTION;

    SELECT available_seats, price INTO v_seats, v_price
    FROM Shows WHERE show_id = p_show_id FOR UPDATE;

    IF v_seats >= p_seat_count THEN
        UPDATE Shows 
        SET available_seats = available_seats - p_seat_count
        WHERE show_id = p_show_id;

        INSERT INTO Bookings (user_id, show_id, seat_count, total_amount)
        VALUES (p_user_id, p_show_id, p_seat_count, v_price * p_seat_count);

        COMMIT;
        SET p_status = 'SUCCESS: Booking confirmed.';
    ELSE
        ROLLBACK;
        SET p_status = 'ERROR: Not enough seats available.';
    END IF;
END //
DELIMITER ;
