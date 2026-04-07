USE movie_db;

INSERT INTO Movies (title, genre, language, release_date, duration_mins) VALUES
('Inception', 'Sci-Fi/Action', 'English', '2010-07-16', 148),
('The Matrix', 'Sci-Fi/Action', 'English', '1999-03-31', 136),
('Parasite', 'Thriller/Drama', 'Korean', '2019-05-30', 132),
('Spirited Away', 'Animation/Fantasy', 'Japanese', '2001-07-20', 125),
('The Dark Knight', 'Action/Drama', 'English', '2008-07-18', 152),
('Interstellar', 'Sci-Fi/Drama', 'English', '2014-11-07', 169),
('Dangal', 'Biography/Drama', 'Hindi', '2016-12-23', 161),
('3 Idiots', 'Comedy/Drama', 'Hindi', '2009-12-25', 170);

INSERT INTO Theaters (name, location, total_screens) VALUES
('PVR Cinemas', 'MG Road, Bangalore', 5),
('INOX', 'Brigade Road, Bangalore', 4),
('Cinepolis', 'Bannerghatta Road, Bangalore', 6),
('IMAX', 'Koramangala, Bangalore', 1);

INSERT INTO Shows (movie_id, theater_id, show_time, price, available_seats) VALUES
(1, 1, DATE_ADD(NOW(), INTERVAL 1 DAY), 250.00, 100),
(1, 2, DATE_ADD(NOW(), INTERVAL 1 DAY), 200.00, 80),
(2, 3, DATE_ADD(NOW(), INTERVAL 2 DAY), 180.00, 120),
(3, 4, DATE_ADD(NOW(), INTERVAL 1 DAY), 350.00, 50),
(4, 1, DATE_ADD(NOW(), INTERVAL 3 DAY), 220.00, 100),
(5, 2, DATE_ADD(NOW(), INTERVAL 1 DAY), 300.00, 80),
(6, 4, DATE_ADD(NOW(), INTERVAL 2 DAY), 400.00, 50),
(7, 3, DATE_ADD(NOW(), INTERVAL 1 DAY), 200.00, 150),
(8, 1, DATE_ADD(NOW(), INTERVAL 2 DAY), 150.00, 200);

INSERT INTO Users (username, password_hash, email) VALUES
('alice_smith', 'hash123', 'alice@example.com'),
('bob_jones', 'hash456', 'bob@example.com'),
('charlie_brown', 'hash789', 'charlie@example.com');

INSERT INTO Ratings (user_id, movie_id, rating_score, review) VALUES
(1, 1, 5, 'Masterpiece! Mind blown.'),
(2, 1, 4, 'Great concept, slightly long.'),
(1, 5, 5, 'Best Batman movie ever.'),
(3, 8, 5, 'All is well. Loved it.'),
(2, 7, 4, 'Very inspiring.');

