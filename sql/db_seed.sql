USE movie_db;

SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE Ratings;
TRUNCATE TABLE Bookings;
TRUNCATE TABLE Shows;
TRUNCATE TABLE Theaters;
TRUNCATE TABLE Movies;
TRUNCATE TABLE Users;
SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO Movies (title, genre, language, release_date, duration_mins) VALUES
('Dune: Part Two', 'Sci-Fi/Adventure', 'English', '2024-03-01', 166),
('Oppenheimer', 'Biography/Drama', 'English', '2023-07-21', 180),
('Spider-Man: Across the Spider-Verse', 'Animation/Action', 'English', '2023-06-02', 140),
('Kalki 2898 AD', 'Sci-Fi/Action', 'Telugu', '2024-05-09', 170),
('Deadpool & Wolverine', 'Action/Comedy', 'English', '2024-07-26', 127),
('Jawan', 'Action/Thriller', 'Hindi', '2023-09-07', 169),
('Avatar: The Way of Water', 'Sci-Fi/Fantasy', 'English', '2022-12-16', 192),
('Animal', 'Action/Drama', 'Hindi', '2023-12-01', 201),
('12th Fail', 'Biography/Drama', 'Hindi', '2023-10-27', 147);

INSERT INTO Theaters (name, location, total_screens) VALUES
('PVR Directors Cut', 'Vasant Kunj, New Delhi', 4),
('INOX Megaplex', 'Malad, Mumbai', 6),
('Cinepolis VIP', 'Andheri, Mumbai', 5),
('IMAX Nexus', 'Koramangala, Bangalore', 2),
('PVR Superplex', 'Noida', 15);

INSERT INTO Shows (movie_id, theater_id, show_time, price, available_seats) VALUES
(1, 4, DATE_ADD(NOW(), INTERVAL 1 DAY), 750.00, 120),
(1, 1, DATE_ADD(NOW(), INTERVAL 2 DAY), 850.00, 100),
(2, 2, DATE_ADD(NOW(), INTERVAL 1 DAY), 450.00, 150),
(3, 3, DATE_ADD(NOW(), INTERVAL 1 DAY), 350.00, 80),
(4, 4, DATE_ADD(NOW(), INTERVAL 3 DAY), 950.00, 120),
(5, 5, DATE_ADD(NOW(), INTERVAL 1 DAY), 550.00, 200),
(5, 1, DATE_ADD(NOW(), INTERVAL 2 DAY), 600.00, 100),
(6, 2, DATE_ADD(NOW(), INTERVAL 4 DAY), 300.00, 150),
(7, 4, DATE_ADD(NOW(), INTERVAL 5 DAY), 800.00, 120),
(8, 3, DATE_ADD(NOW(), INTERVAL 1 DAY), 400.00, 90),
(9, 5, DATE_ADD(NOW(), INTERVAL 2 DAY), 250.00, 250);

INSERT INTO Users (user_id, username, password_hash, email) VALUES
(1, 'akshat_2474', 'e8b29f59a0083ebcde17296727d4e73472ea914ae05cf82a43ee8230382affcd', 'akshat_singh@gmail.com');

INSERT INTO Ratings (user_id, movie_id, rating_score, review) VALUES
(1, 1, 5, 'Absolute cinema! Visuals are stunning.'),
(1, 2, 5, 'Masterpiece by Nolan. Fantastic pacing.'),
(1, 9, 5, 'Very inspiring and grounded story.');
