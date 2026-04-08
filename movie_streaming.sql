-- ============================================================
-- MOVIE STREAMING PLATFORM DATABASE
-- Full Implementation: DDL, DML, Views, Indexes, Triggers,
-- Stored Procedures, and DCL
-- ============================================================

-- ============================================================
-- 1. DDL - CREATE DATABASE AND TABLES
-- ============================================================

CREATE DATABASE IF NOT EXISTS MovieStreamingDB;
USE MovieStreamingDB;

-- USERS TABLE
CREATE TABLE Users (
    user_id       INT AUTO_INCREMENT PRIMARY KEY,
    username      VARCHAR(50)  NOT NULL UNIQUE,
    email         VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name     VARCHAR(100) NOT NULL,
    date_of_birth DATE,
    country       VARCHAR(50),
    profile_pic   VARCHAR(255),
    created_at    DATETIME     DEFAULT CURRENT_TIMESTAMP,
    is_active     BOOLEAN      DEFAULT TRUE
);

-- SUBSCRIPTION PLANS TABLE
CREATE TABLE SubscriptionPlans (
    plan_id      INT AUTO_INCREMENT PRIMARY KEY,
    plan_name    VARCHAR(50)    NOT NULL UNIQUE,
    price        DECIMAL(8,2)   NOT NULL,
    max_screens  INT            NOT NULL DEFAULT 1,
    video_quality VARCHAR(10)   NOT NULL DEFAULT 'HD',
    description  TEXT
);

-- SUBSCRIPTIONS TABLE
CREATE TABLE Subscriptions (
    subscription_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id         INT          NOT NULL,
    plan_id         INT          NOT NULL,
    start_date      DATE         NOT NULL,
    end_date        DATE         NOT NULL,
    status          ENUM('active','expired','cancelled') DEFAULT 'active',
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (plan_id) REFERENCES SubscriptionPlans(plan_id)
);

-- GENRES TABLE
CREATE TABLE Genres (
    genre_id   INT AUTO_INCREMENT PRIMARY KEY,
    genre_name VARCHAR(50) NOT NULL UNIQUE
);

-- LANGUAGES TABLE
CREATE TABLE Languages (
    language_id   INT AUTO_INCREMENT PRIMARY KEY,
    language_name VARCHAR(50) NOT NULL UNIQUE,
    language_code CHAR(5)     NOT NULL UNIQUE
);

-- MOVIES TABLE
CREATE TABLE Movies (
    movie_id      INT AUTO_INCREMENT PRIMARY KEY,
    title         VARCHAR(200) NOT NULL,
    description   TEXT,
    release_year  YEAR,
    duration_min  INT,
    rating        DECIMAL(3,1) DEFAULT 0.0,
    age_rating    VARCHAR(10),
    poster_url    VARCHAR(255),
    trailer_url   VARCHAR(255),
    country       VARCHAR(50),
    language_id   INT,
    created_at    DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (language_id) REFERENCES Languages(language_id)
);

-- MOVIE_GENRES (junction table)
CREATE TABLE Movie_Genres (
    movie_id  INT NOT NULL,
    genre_id  INT NOT NULL,
    PRIMARY KEY (movie_id, genre_id),
    FOREIGN KEY (movie_id) REFERENCES Movies(movie_id) ON DELETE CASCADE,
    FOREIGN KEY (genre_id) REFERENCES Genres(genre_id) ON DELETE CASCADE
);

-- DIRECTORS TABLE
CREATE TABLE Directors (
    director_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    birth_date  DATE,
    nationality VARCHAR(50),
    bio         TEXT
);

-- MOVIE_DIRECTORS (junction table)
CREATE TABLE Movie_Directors (
    movie_id    INT NOT NULL,
    director_id INT NOT NULL,
    PRIMARY KEY (movie_id, director_id),
    FOREIGN KEY (movie_id)    REFERENCES Movies(movie_id)    ON DELETE CASCADE,
    FOREIGN KEY (director_id) REFERENCES Directors(director_id)
);

-- ACTORS TABLE
CREATE TABLE Actors (
    actor_id    INT AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    birth_date  DATE,
    nationality VARCHAR(50),
    bio         TEXT
);

-- MOVIE_CAST (junction table)
CREATE TABLE Movie_Cast (
    cast_id    INT AUTO_INCREMENT PRIMARY KEY,
    movie_id   INT         NOT NULL,
    actor_id   INT         NOT NULL,
    role_name  VARCHAR(100),
    FOREIGN KEY (movie_id)  REFERENCES Movies(movie_id)  ON DELETE CASCADE,
    FOREIGN KEY (actor_id)  REFERENCES Actors(actor_id)
);

-- REVIEWS TABLE
CREATE TABLE Reviews (
    review_id  INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT          NOT NULL,
    movie_id   INT          NOT NULL,
    rating     TINYINT      CHECK (rating BETWEEN 1 AND 10),
    comment    TEXT,
    created_at DATETIME     DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_user_movie (user_id, movie_id),
    FOREIGN KEY (user_id)  REFERENCES Users(user_id)  ON DELETE CASCADE,
    FOREIGN KEY (movie_id) REFERENCES Movies(movie_id) ON DELETE CASCADE
);

-- WATCHLIST TABLE
CREATE TABLE Watchlist (
    watchlist_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id      INT      NOT NULL,
    movie_id     INT      NOT NULL,
    added_at     DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_watchlist (user_id, movie_id),
    FOREIGN KEY (user_id)  REFERENCES Users(user_id)  ON DELETE CASCADE,
    FOREIGN KEY (movie_id) REFERENCES Movies(movie_id) ON DELETE CASCADE
);

-- WATCH_HISTORY TABLE
CREATE TABLE Watch_History (
    history_id   INT AUTO_INCREMENT PRIMARY KEY,
    user_id      INT          NOT NULL,
    movie_id     INT          NOT NULL,
    watched_at   DATETIME     DEFAULT CURRENT_TIMESTAMP,
    progress_pct TINYINT      DEFAULT 0 CHECK (progress_pct BETWEEN 0 AND 100),
    completed    BOOLEAN      DEFAULT FALSE,
    FOREIGN KEY (user_id)  REFERENCES Users(user_id)  ON DELETE CASCADE,
    FOREIGN KEY (movie_id) REFERENCES Movies(movie_id) ON DELETE CASCADE
);

-- PAYMENTS TABLE
CREATE TABLE Payments (
    payment_id      INT AUTO_INCREMENT PRIMARY KEY,
    user_id         INT            NOT NULL,
    subscription_id INT            NOT NULL,
    amount          DECIMAL(8,2)   NOT NULL,
    payment_date    DATETIME       DEFAULT CURRENT_TIMESTAMP,
    payment_method  ENUM('card','paypal','bank_transfer','crypto') NOT NULL,
    status          ENUM('success','failed','pending') DEFAULT 'pending',
    FOREIGN KEY (user_id)         REFERENCES Users(user_id),
    FOREIGN KEY (subscription_id) REFERENCES Subscriptions(subscription_id)
);

-- CONTENT_QUALITY (available qualities per movie)
CREATE TABLE Content_Quality (
    quality_id  INT AUTO_INCREMENT PRIMARY KEY,
    movie_id    INT         NOT NULL,
    quality     ENUM('SD','HD','FHD','4K') NOT NULL,
    file_url    VARCHAR(255),
    file_size_mb INT,
    FOREIGN KEY (movie_id) REFERENCES Movies(movie_id) ON DELETE CASCADE
);

-- ============================================================
-- 2. DML - INSERT DATA
-- ============================================================

-- Subscription Plans
INSERT INTO SubscriptionPlans (plan_name, price, max_screens, video_quality, description) VALUES
('Basic',    7.99,  1, 'SD',  'Standard definition on 1 screen'),
('Standard', 13.99, 2, 'HD',  'Full HD on 2 screens simultaneously'),
('Premium',  19.99, 4, '4K',  '4K Ultra HD on 4 screens with downloads'),
('Student',  5.99,  1, 'HD',  'Discounted HD plan for students'),
('Family',   22.99, 6, 'FHD', 'Full HD for the whole family');

-- Languages
INSERT INTO Languages (language_name, language_code) VALUES
('English','en'),('Spanish','es'),('French','fr'),
('German','de'),('Italian','it'),('Japanese','ja'),
('Korean','ko'),('Portuguese','pt'),('Russian','ru'),('Mandarin','zh');

-- Genres
INSERT INTO Genres (genre_name) VALUES
('Action'),('Adventure'),('Animation'),('Comedy'),
('Crime'),('Drama'),('Fantasy'),('Horror'),
('Mystery'),('Romance'),('Sci-Fi'),('Thriller'),
('Documentary'),('Biography'),('History'),('Musical');

-- Users (40 records)
INSERT INTO Users (username, email, password_hash, full_name, date_of_birth, country) VALUES
('johndoe',     'john.doe@email.com',     'hashed_pw_1',  'John Doe',         '1990-05-15','USA'),
('janesmith',   'jane.smith@email.com',   'hashed_pw_2',  'Jane Smith',        '1992-08-22','UK'),
('carlos_m',    'carlos.m@email.com',     'hashed_pw_3',  'Carlos Martinez',   '1988-03-10','Spain'),
('marie_c',     'marie.c@email.com',      'hashed_pw_4',  'Marie Curie',       '1995-11-07','France'),
('takeshi_k',   'takeshi.k@email.com',    'hashed_pw_5',  'Takeshi Kobayashi', '1993-06-25','Japan'),
('anna_v',      'anna.v@email.com',       'hashed_pw_6',  'Anna Volkova',      '1997-01-18','Russia'),
('mike_j',      'mike.j@email.com',       'hashed_pw_7',  'Mike Johnson',      '1985-09-30','USA'),
('sophie_d',    'sophie.d@email.com',     'hashed_pw_8',  'Sophie Dupont',     '1991-04-12','France'),
('liu_w',       'liu.w@email.com',        'hashed_pw_9',  'Liu Wei',           '1994-07-03','China'),
('pedro_a',     'pedro.a@email.com',      'hashed_pw_10', 'Pedro Alves',       '1989-12-20','Brazil'),
('emma_b',      'emma.b@email.com',       'hashed_pw_11', 'Emma Brown',        '1996-02-14','Australia'),
('lucas_f',     'lucas.f@email.com',      'hashed_pw_12', 'Lucas Ferreira',    '1987-10-05','Brazil'),
('yuki_t',      'yuki.t@email.com',       'hashed_pw_13', 'Yuki Tanaka',       '1999-03-28','Japan'),
('amira_h',     'amira.h@email.com',      'hashed_pw_14', 'Amira Hassan',      '1993-08-16','Egypt'),
('olga_p',      'olga.p@email.com',       'hashed_pw_15', 'Olga Petrova',      '1990-11-11','Russia'),
('thomas_w',    'thomas.w@email.com',     'hashed_pw_16', 'Thomas Wagner',     '1986-05-22','Germany'),
('sarah_c',     'sarah.c@email.com',      'hashed_pw_17', 'Sarah Connor',      '1995-07-07','USA'),
('kim_j',       'kim.j@email.com',        'hashed_pw_18', 'Kim Jiyeon',        '1998-01-30','South Korea'),
('rafael_s',    'rafael.s@email.com',     'hashed_pw_19', 'Rafael Silva',      '1991-09-09','Mexico'),
('priya_n',     'priya.n@email.com',      'hashed_pw_20', 'Priya Nair',        '1994-04-04','India'),
('alex_g',      'alex.g@email.com',       'hashed_pw_21', 'Alex Green',        '1988-06-18','Canada'),
('fatima_z',    'fatima.z@email.com',     'hashed_pw_22', 'Fatima Zahra',      '1997-02-22','Morocco'),
('ivan_k',      'ivan.k@email.com',       'hashed_pw_23', 'Ivan Kozlov',       '1992-10-15','Ukraine'),
('mei_l',       'mei.l@email.com',        'hashed_pw_24', 'Mei Lin',           '1996-12-08','Taiwan'),
('brendan_o',   'brendan.o@email.com',    'hashed_pw_25', 'Brendan OBrien',    '1984-03-03','Ireland'),
('clara_b',     'clara.b@email.com',      'hashed_pw_26', 'Clara Bauer',       '1993-05-27','Austria'),
('jose_g',      'jose.g@email.com',       'hashed_pw_27', 'Jose Garcia',       '1989-08-13','Spain'),
('nina_s',      'nina.s@email.com',       'hashed_pw_28', 'Nina Schneider',    '1998-11-25','Germany'),
('omar_f',      'omar.f@email.com',       'hashed_pw_29', 'Omar Farouq',       '1991-01-09','Jordan'),
('zoe_p',       'zoe.p@email.com',        'hashed_pw_30', 'Zoe Parker',        '1995-06-06','New Zealand'),
('hiro_m',      'hiro.m@email.com',       'hashed_pw_31', 'Hiroshi Matsuda',   '1987-04-17','Japan'),
('luna_r',      'luna.r@email.com',       'hashed_pw_32', 'Luna Rodriguez',    '2000-09-21','Colombia'),
('ben_t',       'ben.t@email.com',        'hashed_pw_33', 'Ben Thompson',      '1983-07-14','USA'),
('layla_a',     'layla.a@email.com',      'hashed_pw_34', 'Layla Ahmed',       '1994-02-28','UAE'),
('victor_m',    'victor.m@email.com',     'hashed_pw_35', 'Victor Moreau',     '1990-10-10','France'),
('aya_k',       'aya.k@email.com',        'hashed_pw_36', 'Aya Kimura',        '1999-05-05','Japan'),
('daniel_n',    'daniel.n@email.com',     'hashed_pw_37', 'Daniel Nguyen',     '1993-12-12','Vietnam'),
('sara_e',      'sara.e@email.com',       'hashed_pw_38', 'Sara Eriksson',     '1996-08-08','Sweden'),
('marco_t',     'marco.t@email.com',      'hashed_pw_39', 'Marco Testa',       '1988-03-19','Italy'),
('aisha_m',     'aisha.m@email.com',      'hashed_pw_40', 'Aisha Mohammed',    '1992-11-03','Nigeria');

-- Directors
INSERT INTO Directors (full_name, birth_date, nationality, bio) VALUES
('Christopher Nolan',  '1970-07-30','British',     'Known for complex narratives and practical effects.'),
('Quentin Tarantino',  '1963-03-27','American',    'Master of nonlinear storytelling.'),
('Steven Spielberg',   '1946-12-18','American',    'Pioneer of modern blockbuster filmmaking.'),
('James Cameron',      '1954-08-16','Canadian',    'Known for technologically groundbreaking films.'),
('Martin Scorsese',    '1942-11-17','American',    'Iconic director of crime dramas.'),
('Ridley Scott',       '1937-11-30','British',     'Director of visually stunning epics.'),
('David Fincher',      '1962-08-28','American',    'Known for dark psychological thrillers.'),
('Guillermo del Toro', '1964-10-09','Mexican',     'Fantasy and horror auteur.'),
('Peter Jackson',      '1961-10-31','New Zealand', 'Director of epic fantasy films.'),
('Denis Villeneuve',   '1967-10-03','Canadian',    'Renowned for cerebral science fiction.');

-- Actors
INSERT INTO Actors (full_name, birth_date, nationality) VALUES
('Leonardo DiCaprio',  '1974-11-11','American'),
('Meryl Streep',       '1949-06-22','American'),
('Tom Hanks',          '1956-07-09','American'),
('Cate Blanchett',     '1969-05-14','Australian'),
('Brad Pitt',          '1963-12-18','American'),
('Natalie Portman',    '1981-06-09','Israeli-American'),
('Denzel Washington',  '1954-12-28','American'),
('Scarlett Johansson', '1984-11-22','American'),
('Morgan Freeman',     '1937-06-01','American'),
('Viola Davis',        '1965-08-11','American'),
('Christian Bale',     '1974-01-30','British'),
('Charlize Theron',    '1975-08-07','South African'),
('Joaquin Phoenix',    '1974-10-28','American'),
('Emma Stone',         '1988-11-06','American'),
('Ryan Gosling',       '1980-11-12','Canadian'),
('Anne Hathaway',      '1982-11-12','American'),
('Matt Damon',         '1970-10-08','American'),
('Halle Berry',        '1966-08-14','American'),
('Idris Elba',         '1972-09-06','British'),
('Zendaya',            '1996-09-01','American');

-- Movies (40 records)
INSERT INTO Movies (title, description, release_year, duration_min, rating, age_rating, country, language_id) VALUES
('Inception',            'A thief enters dreams to steal secrets.',                    2010,148,8.8,'PG-13','USA',1),
('Pulp Fiction',         'Interconnected crime stories in L.A.',                       1994,154,8.9,'R','USA',1),
('Schindlers List',      'A factory owner saves Jewish lives in WWII.',                1993,195,8.9,'R','USA',1),
('Titanic',              'Epic romance aboard the ill-fated RMS Titanic.',             1997,194,7.9,'PG-13','USA',1),
('The Dark Knight',      'Batman battles the Joker in Gotham City.',                  2008,152,9.0,'PG-13','USA',1),
('Goodfellas',           'Rise and fall of a mob associate.',                          1990,146,8.7,'R','USA',1),
('Fight Club',           'An insomniac forms an underground fight club.',              1999,139,8.8,'R','USA',1),
('The Shape of Water',   'A mute janitor falls in love with a sea creature.',          2017,123,7.3,'R','USA',1),
('The Lord of the Rings','A hobbit embarks on a quest to destroy a powerful ring.',    2001,178,8.8,'PG-13','NZ',1),
('Dune',                 'A noble family controls a desert planet with spice.',        2021,155,8.0,'PG-13','USA',1),
('Parasite',             'Class conflict between two Korean families.',                2019,132,8.5,'R','South Korea',7),
('Spirited Away',        'A girl enters a spirit world to save her parents.',          2001,125,8.6,'PG','Japan',6),
('Amelie',               'A shy waitress improves others lives in Paris.',             2001,122,8.3,'R','France',3),
('Cinema Paradiso',      'A filmmaker reminisces about his love of cinema.',           1988,124,8.5,'R','Italy',5),
('Pans Labyrinth',       'A girl escapes post-war Spain through fantasy.',             2006,118,8.2,'R','Spain',2),
('The Godfather',        'A crime family patriarch transfers power to his son.',       1972,175,9.2,'R','USA',1),
('Blade Runner 2049',    'A replicant hunter uncovers a hidden secret.',              2017,164,8.0,'R','USA',1),
('Whiplash',             'A young drummer pursues perfection at music school.',        2014,107,8.5,'R','USA',1),
('Her',                  'A man falls in love with an AI operating system.',           2013,126,8.0,'R','USA',1),
('Interstellar',         'Astronauts travel through a wormhole to save humanity.',     2014,169,8.6,'PG-13','USA',1),
('The Matrix',           'A hacker discovers reality is a simulation.',               1999,136,8.7,'R','USA',1),
('Avengers Endgame',     'Superheroes reverse devastation caused by Thanos.',         2019,181,8.4,'PG-13','USA',1),
('Joker',                'The origin story of Batmans greatest villain.',              2019,122,8.4,'R','USA',1),
('La La Land',           'A jazz musician and actress fall in love in L.A.',          2016,128,8.0,'PG-13','USA',1),
('The Social Network',   'The founding of Facebook and its legal battles.',           2010,120,7.7,'PG-13','USA',1),
('No Country for Old Men','A hunter finds drug money and faces a relentless killer.', 2007,122,8.1,'R','USA',1),
('Gone Girl',            'A womans disappearance reveals dark secrets.',               2014,149,8.1,'R','USA',1),
('1917',                 'Two soldiers race to deliver a message in WWI.',             2019,119,8.3,'R','UK',1),
('The Revenant',         'A fur trader seeks revenge after being left for dead.',      2015,156,8.0,'R','USA',1),
('Mad Max Fury Road',    'A woman rebels against a tyrant in a post-apocalyptic world.',2015,120,8.1,'R','Australia',1),
('Knives Out',           'A detective investigates a murder at a family estate.',      2019,130,7.9,'PG-13','USA',1),
('Get Out',              'A Black man uncovers disturbing secrets at his girlfriends.',2017,104,7.7,'R','USA',1),
('Moonlight',            'A young mans journey of identity across three chapters.',    2016,111,7.4,'R','USA',1),
('A Beautiful Mind',     'A mathematician battles schizophrenia and paranoia.',       2001,135,8.2,'PG-13','USA',1),
('The Truman Show',      'A man discovers his entire life is a TV show.',             1998,103,8.2,'PG','USA',1),
('Forrest Gump',         'A mans extraordinary life through US history.',              1994,142,8.8,'PG-13','USA',1),
('The Silence of the Lambs','An FBI agent seeks help from a cannibalistic killer.',   1991,118,8.6,'R','USA',1),
('Gladiator',            'A Roman general seeks revenge against a corrupt emperor.',  2000,155,8.5,'R','USA',1),
('Black Swan',           'A ballerina is consumed by obsession and paranoia.',        2010,108,8.0,'R','USA',1),
('Everything Everywhere All at Once','A laundromat owner traverses the multiverse.',  2022,139,7.8,'R','USA',1);

-- Movie_Genres assignments
INSERT INTO Movie_Genres (movie_id, genre_id) VALUES
(1,11),(1,6),(1,12),(2,5),(2,6),(3,6),(3,15),(4,10),(4,6),
(5,1),(5,5),(5,12),(6,5),(6,6),(7,6),(7,12),(8,7),(8,10),
(9,1),(9,2),(9,7),(10,11),(10,1),(11,6),(11,12),(11,5),
(12,3),(12,2),(12,7),(13,4),(13,10),(14,6),(14,10),
(15,7),(15,6),(16,5),(16,6),(17,11),(17,12),(18,6),
(19,10),(19,11),(19,6),(20,11),(20,1),(20,6),(21,11),(21,1),
(22,1),(22,11),(23,6),(23,5),(24,10),(24,4),(24,6),
(25,6),(26,6),(26,12),(27,12),(27,6),(28,6),(28,15),
(29,1),(29,2),(30,1),(30,11),(31,12),(31,5),(32,8),(32,12),
(33,6),(34,6),(34,14),(35,6),(35,12),(36,6),(37,12),(37,8),
(38,1),(38,6),(39,6),(39,8),(40,11),(40,1),(40,4);

-- Movie_Directors
INSERT INTO Movie_Directors (movie_id, director_id) VALUES
(1,1),(2,2),(3,3),(4,4),(5,1),(6,5),(7,7),(8,8),(9,9),(10,10),
(20,1),(17,10),(25,7),(27,7),(18,6),(16,5),(23,1),(29,5),(30,6),(39,10);

-- Movie_Cast
INSERT INTO Movie_Cast (movie_id, actor_id, role_name) VALUES
(1,1,'Cobb'),(1,16,'Ariadne'),(2,5,'Vincent Vega'),
(3,3,'Oskar Schindler'),(4,1,'Jack Dawson'),(5,11,'Bruce Wayne'),
(5,9,'Lucius Fox'),(6,1,'Henry Hill'),(7,5,'The Narrator'),
(8,4,'Elisa'),(9,17,'Aragorn'),(10,20,'Chani'),
(16,9,'Vito Corleone'),(17,15,'K'),(18,11,'Andrew Neiman'),
(19,14,'Theodore'),(20,1,'Cooper'),(20,16,'Murph Cooper'),
(21,1,'Neo'),(22,3,'Steve Rogers'),(23,13,'Arthur Fleck'),
(24,14,'Mia Dolan'),(24,15,'Sebastian'),(25,1,'Mark Zuckerberg'),
(27,5,'Nick Dunne'),(28,17,'Cpl Blake'),(29,1,'Hugh Glass'),
(36,3,'Forrest Gump'),(37,2,'Clarice Starling'),(39,12,'Nina Sayers'),
(34,7,'John Nash'),(35,3,'Truman Burbank');

-- Subscriptions (40 records)
INSERT INTO Subscriptions (user_id, plan_id, start_date, end_date, status) VALUES
(1,3,'2024-01-01','2025-01-01','active'),(2,2,'2024-02-01','2025-02-01','active'),
(3,1,'2024-01-15','2025-01-15','active'),(4,3,'2024-03-01','2025-03-01','active'),
(5,2,'2024-02-15','2025-02-15','active'),(6,4,'2024-04-01','2025-04-01','active'),
(7,3,'2023-12-01','2024-12-01','expired'),(8,2,'2024-01-20','2025-01-20','active'),
(9,1,'2024-05-01','2025-05-01','active'),(10,5,'2024-03-15','2025-03-15','active'),
(11,2,'2024-06-01','2025-06-01','active'),(12,3,'2024-07-01','2025-07-01','active'),
(13,4,'2024-08-01','2025-08-01','active'),(14,2,'2024-09-01','2025-09-01','active'),
(15,1,'2024-10-01','2025-10-01','active'),(16,3,'2024-11-01','2025-11-01','active'),
(17,2,'2024-12-01','2025-12-01','active'),(18,4,'2024-01-10','2025-01-10','active'),
(19,1,'2024-02-20','2025-02-20','active'),(20,5,'2024-03-05','2025-03-05','active'),
(21,3,'2024-04-10','2025-04-10','active'),(22,2,'2024-05-15','2025-05-15','active'),
(23,1,'2024-06-20','2025-06-20','active'),(24,3,'2024-07-25','2025-07-25','active'),
(25,2,'2024-08-30','2025-08-30','active'),(26,4,'2024-09-05','2025-09-05','active'),
(27,1,'2024-10-10','2025-10-10','active'),(28,3,'2024-11-15','2025-11-15','active'),
(29,2,'2024-12-20','2025-12-20','active'),(30,5,'2024-01-25','2025-01-25','active'),
(31,3,'2024-02-28','2025-02-28','active'),(32,2,'2024-03-10','2025-03-10','active'),
(33,4,'2024-04-15','2025-04-15','active'),(34,1,'2024-05-20','2025-05-20','active'),
(35,3,'2024-06-25','2025-06-25','active'),(36,2,'2024-07-30','2025-07-30','active'),
(37,4,'2024-08-05','2025-08-05','active'),(38,1,'2024-09-10','2025-09-10','active'),
(39,3,'2024-10-15','2025-10-15','active'),(40,2,'2024-11-20','2025-11-20','active');

-- Reviews (40 records)
INSERT INTO Reviews (user_id, movie_id, rating, comment) VALUES
(1,1,9,'Brilliant concept and execution!'),(2,1,8,'Mind-bending plot.'),
(3,2,10,'Masterpiece of cinema.'),(4,5,10,'The greatest comic book film.'),
(5,6,9,'Scorsese at his finest.'),(6,7,9,'Unforgettable ending.'),
(7,9,10,'Epic fantasy classic.'),(8,10,8,'Visually stunning.'),
(9,11,9,'Deserved every Oscar.'),(10,12,10,'Perfect animation.'),
(11,16,10,'Still the greatest film.'),(12,20,9,'Emotionally overwhelming.'),
(13,21,9,'Changed sci-fi forever.'),(14,22,8,'Great superhero spectacle.'),
(15,23,9,'Joaquin is terrifying.'),(16,24,8,'Beautiful love story.'),
(17,36,10,'Heartwarming and profound.'),(18,38,9,'Gladiator is a legend.'),
(19,3,10,'One of the most important films.'),(20,4,8,'Epic romance done right.'),
(21,18,9,'Drumming is incredible.'),(22,19,8,'Thought-provoking love story.'),
(23,25,8,'Fascinating real story.'),(24,26,8,'Brutal and authentic.'),
(25,27,9,'Twist completely got me.'),(26,28,9,'Technically magnificent.'),
(27,29,9,'Survival at its rawest.'),(28,30,8,'Intense action perfected.'),
(29,31,8,'Smart and funny.'),(30,32,8,'Social commentary done right.'),
(31,33,8,'Powerful coming-of-age.'),(32,34,9,'Russell Crowe was born for this.'),
(33,35,8,'Completely lost in the story.'),(34,37,9,'Still chilling after decades.'),
(35,39,9,'Hauntingly beautiful.'),(36,40,8,'Wild multiverse adventure.'),
(37,8,8,'Del Toro is visionary.'),(38,13,9,'Charming and whimsical.'),
(39,14,9,'A love letter to movies.'),(40,15,9,'Imaginative and haunting.');

-- Watch_History (46 records)
INSERT INTO Watch_History (user_id, movie_id, progress_pct, completed) VALUES
(1,1,100,TRUE),(1,5,100,TRUE),(1,20,85,FALSE),(2,2,100,TRUE),(2,11,100,TRUE),
(3,3,100,TRUE),(3,16,60,FALSE),(4,4,100,TRUE),(4,10,100,TRUE),(5,12,100,TRUE),
(6,15,100,TRUE),(7,9,100,TRUE),(7,21,100,TRUE),(8,22,100,TRUE),(8,24,45,FALSE),
(9,25,100,TRUE),(10,36,100,TRUE),(11,38,100,TRUE),(12,6,100,TRUE),(13,7,100,TRUE),
(14,8,70,FALSE),(15,13,100,TRUE),(16,14,100,TRUE),(17,17,100,TRUE),(18,18,100,TRUE),
(19,19,100,TRUE),(20,23,100,TRUE),(21,26,100,TRUE),(22,27,100,TRUE),(23,28,100,TRUE),
(24,29,100,TRUE),(25,30,100,TRUE),(26,31,100,TRUE),(27,32,100,TRUE),(28,33,100,TRUE),
(29,34,100,TRUE),(30,35,100,TRUE),(31,37,100,TRUE),(32,39,100,TRUE),(33,40,100,TRUE),
(34,1,50,FALSE),(35,5,100,TRUE),(36,20,100,TRUE),(37,2,80,FALSE),(38,16,100,TRUE),
(39,11,100,TRUE),(40,36,90,FALSE);

-- Watchlist (43 records)
INSERT INTO Watchlist (user_id, movie_id) VALUES
(1,10),(1,11),(1,16),(2,5),(2,15),(3,1),(3,20),(4,12),(4,21),
(5,9),(5,22),(6,3),(6,17),(7,4),(8,18),(9,6),(10,7),(11,8),
(12,13),(13,14),(14,19),(15,23),(16,26),(17,27),(18,28),(19,29),
(20,30),(21,31),(22,32),(23,33),(24,34),(25,35),(26,37),(27,38),
(28,39),(29,40),(30,2),(31,10),(32,24),(33,25),(34,36),(35,40),(36,9);

-- Payments (40 records)
INSERT INTO Payments (user_id, subscription_id, amount, payment_method, status) VALUES
(1,1,19.99,'card','success'),(2,2,13.99,'paypal','success'),
(3,3,7.99,'card','success'),(4,4,19.99,'card','success'),
(5,5,13.99,'bank_transfer','success'),(6,6,5.99,'card','success'),
(7,7,19.99,'card','success'),(8,8,13.99,'paypal','success'),
(9,9,7.99,'card','success'),(10,10,22.99,'card','success'),
(11,11,13.99,'paypal','success'),(12,12,19.99,'crypto','success'),
(13,13,5.99,'card','success'),(14,14,13.99,'paypal','success'),
(15,15,7.99,'card','success'),(16,16,19.99,'bank_transfer','success'),
(17,17,13.99,'card','success'),(18,18,5.99,'paypal','success'),
(19,19,7.99,'card','success'),(20,20,22.99,'card','success'),
(21,21,19.99,'paypal','success'),(22,22,13.99,'card','success'),
(23,23,7.99,'bank_transfer','success'),(24,24,19.99,'crypto','success'),
(25,25,13.99,'card','success'),(26,26,5.99,'paypal','success'),
(27,27,7.99,'card','success'),(28,28,19.99,'card','success'),
(29,29,13.99,'paypal','success'),(30,30,22.99,'card','success'),
(31,31,19.99,'card','success'),(32,32,13.99,'paypal','success'),
(33,33,5.99,'card','success'),(34,34,7.99,'bank_transfer','success'),
(35,35,19.99,'card','success'),(36,36,13.99,'paypal','success'),
(37,37,5.99,'crypto','success'),(38,38,7.99,'card','success'),
(39,39,19.99,'paypal','success'),(40,40,13.99,'card','success');

-- Content_Quality
INSERT INTO Content_Quality (movie_id, quality, file_url, file_size_mb) VALUES
(1,'4K','/stream/inception_4k.mp4',8500),(1,'HD','/stream/inception_hd.mp4',4200),
(1,'SD','/stream/inception_sd.mp4',1800),(5,'4K','/stream/dark_knight_4k.mp4',9000),
(5,'HD','/stream/dark_knight_hd.mp4',4500),(10,'4K','/stream/dune_4k.mp4',9200),
(10,'HD','/stream/dune_hd.mp4',4800),(16,'HD','/stream/godfather_hd.mp4',5100),
(20,'4K','/stream/interstellar_4k.mp4',8800),(21,'HD','/stream/matrix_hd.mp4',4300),
(36,'HD','/stream/forrest_gump_hd.mp4',4600),(9,'4K','/stream/lotr_4k.mp4',12000);

-- ============================================================
-- 3. VIEWS
-- ============================================================

-- V1: Active subscriptions with user and plan details
CREATE OR REPLACE VIEW vw_ActiveSubscriptions AS
SELECT u.user_id, u.username, u.email, u.full_name, u.country,
       sp.plan_name, sp.price, sp.video_quality, sp.max_screens,
       s.start_date, s.end_date, s.status
FROM Users u
JOIN Subscriptions s    ON u.user_id = s.user_id
JOIN SubscriptionPlans sp ON s.plan_id = sp.plan_id
WHERE s.status = 'active';

-- V2: Movie catalog with genre list
CREATE OR REPLACE VIEW vw_MovieCatalog AS
SELECT m.movie_id, m.title, m.release_year, m.duration_min, m.rating,
       m.age_rating, m.country,
       l.language_name,
       GROUP_CONCAT(DISTINCT g.genre_name ORDER BY g.genre_name SEPARATOR ', ') AS genres
FROM Movies m
LEFT JOIN Languages l    ON m.language_id = l.language_id
LEFT JOIN Movie_Genres mg ON m.movie_id = mg.movie_id
LEFT JOIN Genres g        ON mg.genre_id = g.genre_id
GROUP BY m.movie_id;

-- V3: Top rated movies with review aggregates
CREATE OR REPLACE VIEW vw_TopRatedMovies AS
SELECT m.movie_id, m.title, m.release_year, m.rating,
       COUNT(r.review_id)      AS total_reviews,
       ROUND(AVG(r.rating),2)  AS avg_user_rating
FROM Movies m
LEFT JOIN Reviews r ON m.movie_id = r.movie_id
GROUP BY m.movie_id
HAVING total_reviews > 0
ORDER BY avg_user_rating DESC;

-- V4: User watch statistics
CREATE OR REPLACE VIEW vw_UserWatchStats AS
SELECT u.user_id, u.username, u.full_name,
       COUNT(wh.history_id)          AS total_watches,
       SUM(wh.completed)             AS completed_movies,
       ROUND(AVG(wh.progress_pct),1) AS avg_progress_pct
FROM Users u
LEFT JOIN Watch_History wh ON u.user_id = wh.user_id
GROUP BY u.user_id;

-- V5: Revenue summary per plan
CREATE OR REPLACE VIEW vw_RevenueSummary AS
SELECT sp.plan_name,
       COUNT(p.payment_id)    AS total_payments,
       SUM(p.amount)          AS total_revenue,
       ROUND(AVG(p.amount),2) AS avg_payment
FROM Payments p
JOIN Subscriptions s     ON p.subscription_id = s.subscription_id
JOIN SubscriptionPlans sp ON s.plan_id = sp.plan_id
WHERE p.status = 'success'
GROUP BY sp.plan_name
ORDER BY total_revenue DESC;

-- V6: Movie cast overview
CREATE OR REPLACE VIEW vw_MovieCast AS
SELECT m.title, a.full_name AS actor, mc.role_name, a.nationality
FROM Movie_Cast mc
JOIN Movies m ON mc.movie_id = m.movie_id
JOIN Actors a ON mc.actor_id = a.actor_id
ORDER BY m.title, a.full_name;

-- ============================================================
-- 4. INDEXES
-- ============================================================

CREATE INDEX idx_movies_rating   ON Movies(rating DESC);
CREATE INDEX idx_movies_release  ON Movies(release_year);
CREATE INDEX idx_reviews_movie   ON Reviews(movie_id);
CREATE INDEX idx_reviews_user    ON Reviews(user_id);
CREATE INDEX idx_watch_user      ON Watch_History(user_id);
CREATE INDEX idx_watch_movie     ON Watch_History(movie_id);
CREATE INDEX idx_subs_user       ON Subscriptions(user_id);
CREATE INDEX idx_subs_status     ON Subscriptions(status);
CREATE INDEX idx_payments_status ON Payments(status);
CREATE INDEX idx_watchlist_user  ON Watchlist(user_id);
CREATE INDEX idx_users_country   ON Users(country);
CREATE INDEX idx_users_email     ON Users(email);

-- ============================================================
-- 5. TRIGGERS
-- ============================================================

DELIMITER $$

-- T1: Auto-update movie average rating after review INSERT
CREATE TRIGGER trg_update_rating_insert
AFTER INSERT ON Reviews
FOR EACH ROW
BEGIN
    UPDATE Movies
    SET rating = (SELECT ROUND(AVG(rating),1) FROM Reviews WHERE movie_id = NEW.movie_id)
    WHERE movie_id = NEW.movie_id;
END$$

-- T2: Auto-update movie average rating after review UPDATE
CREATE TRIGGER trg_update_rating_update
AFTER UPDATE ON Reviews
FOR EACH ROW
BEGIN
    UPDATE Movies
    SET rating = (SELECT ROUND(AVG(rating),1) FROM Reviews WHERE movie_id = NEW.movie_id)
    WHERE movie_id = NEW.movie_id;
END$$

-- T3: Auto-update rating after review DELETE
CREATE TRIGGER trg_update_rating_delete
AFTER DELETE ON Reviews
FOR EACH ROW
BEGIN
    UPDATE Movies
    SET rating = COALESCE(
        (SELECT ROUND(AVG(rating),1) FROM Reviews WHERE movie_id = OLD.movie_id), 0
    )
    WHERE movie_id = OLD.movie_id;
END$$

-- T4: Auto-expire subscription when end_date is past
CREATE TRIGGER trg_expire_subscription
BEFORE UPDATE ON Subscriptions
FOR EACH ROW
BEGIN
    IF NEW.end_date < CURDATE() AND NEW.status = 'active' THEN
        SET NEW.status = 'expired';
    END IF;
END$$

-- T5: Prevent duplicate active subscription per user
CREATE TRIGGER trg_no_duplicate_active_sub
BEFORE INSERT ON Subscriptions
FOR EACH ROW
BEGIN
    IF (SELECT COUNT(*) FROM Subscriptions
        WHERE user_id = NEW.user_id AND status = 'active') > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'User already has an active subscription.';
    END IF;
END$$

DELIMITER ;

-- ============================================================
-- 6. STORED PROCEDURES
-- ============================================================

DELIMITER $$

-- SP1: Get all movies by genre name
CREATE PROCEDURE sp_GetMoviesByGenre(IN p_genre_name VARCHAR(50))
BEGIN
    SELECT m.movie_id, m.title, m.release_year, m.rating, m.duration_min
    FROM Movies m
    JOIN Movie_Genres mg ON m.movie_id = mg.movie_id
    JOIN Genres g        ON mg.genre_id = g.genre_id
    WHERE g.genre_name = p_genre_name
    ORDER BY m.rating DESC;
END$$

-- SP2: Get user watch history
CREATE PROCEDURE sp_GetUserHistory(IN p_user_id INT)
BEGIN
    SELECT m.title, wh.watched_at, wh.progress_pct, wh.completed
    FROM Watch_History wh
    JOIN Movies m ON wh.movie_id = m.movie_id
    WHERE wh.user_id = p_user_id
    ORDER BY wh.watched_at DESC;
END$$

-- SP3: Add a movie to watchlist
CREATE PROCEDURE sp_AddToWatchlist(IN p_user_id INT, IN p_movie_id INT)
BEGIN
    INSERT IGNORE INTO Watchlist (user_id, movie_id) VALUES (p_user_id, p_movie_id);
    SELECT 'Added to watchlist' AS message;
END$$

-- SP4: Subscribe user to a plan
CREATE PROCEDURE sp_SubscribeUser(
    IN p_user_id INT, IN p_plan_id INT,
    IN p_start   DATE, IN p_end DATE)
BEGIN
    INSERT INTO Subscriptions (user_id, plan_id, start_date, end_date, status)
    VALUES (p_user_id, p_plan_id, p_start, p_end, 'active');
    SELECT LAST_INSERT_ID() AS new_subscription_id;
END$$

-- SP5: Get top N movies by rating
CREATE PROCEDURE sp_GetTopMovies(IN p_limit INT)
BEGIN
    SELECT movie_id, title, release_year, rating, duration_min, age_rating
    FROM Movies
    ORDER BY rating DESC
    LIMIT p_limit;
END$$

-- SP6: Get movies by director
CREATE PROCEDURE sp_GetMoviesByDirector(IN p_director_name VARCHAR(100))
BEGIN
    SELECT m.movie_id, m.title, m.release_year, m.rating
    FROM Movies m
    JOIN Movie_Directors md ON m.movie_id    = md.movie_id
    JOIN Directors d        ON md.director_id = d.director_id
    WHERE d.full_name LIKE CONCAT('%', p_director_name, '%')
    ORDER BY m.release_year DESC;
END$$

-- SP7: Monthly revenue report
CREATE PROCEDURE sp_MonthlyRevenue(IN p_year INT, IN p_month INT)
BEGIN
    SELECT DATE_FORMAT(payment_date,'%Y-%m') AS month,
           COUNT(*)          AS total_transactions,
           SUM(amount)       AS total_revenue,
           AVG(amount)       AS avg_amount
    FROM Payments
    WHERE YEAR(payment_date)  = p_year
      AND MONTH(payment_date) = p_month
      AND status = 'success'
    GROUP BY DATE_FORMAT(payment_date,'%Y-%m');
END$$

DELIMITER ;

-- ============================================================
-- 7. DQL - 30 RELATIONAL ALGEBRA QUERIES
-- ============================================================

-- Q1  SELECTION - movies released after 2015
SELECT * FROM Movies WHERE release_year > 2015;

-- Q2  PROJECTION - title and rating only
SELECT title, rating FROM Movies;

-- Q3  SELECTION + PROJECTION - high-rated English movies
SELECT title, rating, release_year
FROM Movies WHERE rating > 8.5 AND language_id = 1;

-- Q4  INNER JOIN - movies with language names
SELECT m.title, l.language_name
FROM Movies m JOIN Languages l ON m.language_id = l.language_id;

-- Q5  THREE-TABLE JOIN - reviews with usernames and titles
SELECT u.username, m.title, r.rating, r.comment
FROM Reviews r
JOIN Users u  ON r.user_id  = u.user_id
JOIN Movies m ON r.movie_id = m.movie_id
ORDER BY r.rating DESC;

-- Q6  LEFT JOIN + COUNT - movies with review counts
SELECT m.title, COUNT(r.review_id) AS review_count
FROM Movies m LEFT JOIN Reviews r ON m.movie_id = r.movie_id
GROUP BY m.movie_id ORDER BY review_count DESC;

-- Q7  JOIN + GROUP BY - average rating per genre
SELECT g.genre_name, ROUND(AVG(m.rating),2) AS avg_rating
FROM Genres g
JOIN Movie_Genres mg ON g.genre_id  = mg.genre_id
JOIN Movies m        ON mg.movie_id = m.movie_id
GROUP BY g.genre_id ORDER BY avg_rating DESC;

-- Q8  SUBQUERY - movies above overall average rating
SELECT title, rating FROM Movies
WHERE rating > (SELECT AVG(rating) FROM Movies);

-- Q9  SUBQUERY IN - users who reviewed at least one movie
SELECT username, email FROM Users
WHERE user_id IN (SELECT DISTINCT user_id FROM Reviews);

-- Q10 SUBQUERY NOT IN - users who never reviewed
SELECT username, email FROM Users
WHERE user_id NOT IN (SELECT DISTINCT user_id FROM Reviews);

-- Q11 AGGREGATION - total revenue by payment method
SELECT payment_method, COUNT(*) AS cnt, SUM(amount) AS total
FROM Payments WHERE status = 'success'
GROUP BY payment_method ORDER BY total DESC;

-- Q12 HAVING - genres with more than 3 movies
SELECT g.genre_name, COUNT(mg.movie_id) AS movie_count
FROM Genres g JOIN Movie_Genres mg ON g.genre_id = mg.genre_id
GROUP BY g.genre_id HAVING movie_count > 3
ORDER BY movie_count DESC;

-- Q13 MULTI-TABLE JOIN - user subscription details
SELECT u.full_name, u.email, sp.plan_name, sp.price, s.start_date, s.end_date, s.status
FROM Users u
JOIN Subscriptions s     ON u.user_id  = s.user_id
JOIN SubscriptionPlans sp ON s.plan_id = sp.plan_id;

-- Q14 JOIN - movies and their cast
SELECT m.title, a.full_name AS actor, mc.role_name
FROM Movies m
JOIN Movie_Cast mc ON m.movie_id  = mc.movie_id
JOIN Actors a      ON mc.actor_id = a.actor_id
ORDER BY m.title;

-- Q15 UNION - all people (actors + directors combined)
SELECT full_name, 'Actor'    AS person_type FROM Actors
UNION
SELECT full_name, 'Director' AS person_type FROM Directors
ORDER BY full_name;

-- Q16 INTERSECTION (emulated) - users who watched AND reviewed
SELECT DISTINCT u.user_id, u.username FROM Users u
WHERE u.user_id IN (SELECT user_id FROM Watch_History)
  AND u.user_id IN (SELECT user_id FROM Reviews);

-- Q17 DIFFERENCE (emulated) - users who watched but never reviewed
SELECT DISTINCT u.user_id, u.username FROM Users u
WHERE u.user_id IN  (SELECT user_id FROM Watch_History)
  AND u.user_id NOT IN (SELECT user_id FROM Reviews);

-- Q18 COUNTRY + PLAN DISTRIBUTION
SELECT u.country, sp.plan_name, COUNT(*) AS subscribers
FROM Users u
JOIN Subscriptions s     ON u.user_id  = s.user_id
JOIN SubscriptionPlans sp ON s.plan_id = sp.plan_id
GROUP BY u.country, sp.plan_name ORDER BY u.country, subscribers DESC;

-- Q19 WINDOW FUNCTION RANK - top reviewer per movie
SELECT movie_id, user_id, rating,
       RANK() OVER (PARTITION BY movie_id ORDER BY rating DESC) AS rank_in_movie
FROM Reviews;

-- Q20 EXISTS - movies on at least one watchlist
SELECT title FROM Movies m
WHERE EXISTS (SELECT 1 FROM Watchlist w WHERE w.movie_id = m.movie_id);

-- Q21 CORRELATED SUBQUERY - users with above-average plan price
SELECT u.username, sp.plan_name, sp.price
FROM Users u
JOIN Subscriptions s     ON u.user_id = s.user_id
JOIN SubscriptionPlans sp ON s.plan_id = sp.plan_id
WHERE sp.price > (SELECT AVG(price) FROM SubscriptionPlans);

-- Q22 DATE FUNCTION - subscriptions expiring in 30 days
SELECT u.username, s.end_date,
       DATEDIFF(s.end_date, CURDATE()) AS days_remaining
FROM Subscriptions s JOIN Users u ON s.user_id = u.user_id
WHERE s.status = 'active' AND DATEDIFF(s.end_date, CURDATE()) BETWEEN 0 AND 30;

-- Q23 FULL OUTER JOIN EMULATION - movies vs genres
SELECT m.title, g.genre_name
FROM Movies m LEFT JOIN Movie_Genres mg ON m.movie_id = mg.movie_id
              LEFT JOIN Genres g        ON mg.genre_id = g.genre_id
UNION
SELECT m.title, g.genre_name
FROM Movies m RIGHT JOIN Movie_Genres mg ON m.movie_id = mg.movie_id
              RIGHT JOIN Genres g        ON mg.genre_id = g.genre_id;

-- Q24 LIKE SEARCH - movies matching keyword
SELECT title, description, rating FROM Movies
WHERE title LIKE '%the%' OR description LIKE '%war%';

-- Q25 CASE EXPRESSION - rating tier classification
SELECT title, rating,
    CASE WHEN rating >= 9.0 THEN 'Masterpiece'
         WHEN rating >= 8.0 THEN 'Excellent'
         WHEN rating >= 7.0 THEN 'Good'
         ELSE 'Average'
    END AS rating_tier
FROM Movies ORDER BY rating DESC;

-- Q26 GROUP_CONCAT - movie with full cast list
SELECT m.title,
       GROUP_CONCAT(a.full_name ORDER BY a.full_name SEPARATOR ' | ') AS cast_list
FROM Movies m
JOIN Movie_Cast mc ON m.movie_id  = mc.movie_id
JOIN Actors a      ON mc.actor_id = a.actor_id
GROUP BY m.movie_id;

-- Q27 ROLLUP - revenue by plan and payment method
SELECT sp.plan_name, p.payment_method, SUM(p.amount) AS total
FROM Payments p
JOIN Subscriptions s     ON p.subscription_id = s.subscription_id
JOIN SubscriptionPlans sp ON s.plan_id = sp.plan_id
WHERE p.status = 'success'
GROUP BY sp.plan_name, p.payment_method WITH ROLLUP;

-- Q28 CTE - users with most completed movies
WITH CompletedCTE AS (
    SELECT user_id, COUNT(*) AS completed_count
    FROM Watch_History WHERE completed = TRUE GROUP BY user_id
)
SELECT u.username, u.full_name, c.completed_count
FROM CompletedCTE c JOIN Users u ON c.user_id = u.user_id
ORDER BY c.completed_count DESC LIMIT 10;

-- Q29 MULTI-LEVEL GROUP - movies per country and year
SELECT country, release_year, COUNT(*) AS movie_count
FROM Movies GROUP BY country, release_year ORDER BY country, release_year;

-- Q30 SELF-JOIN (pair users from same country)
SELECT a.username AS user1, b.username AS user2, a.country
FROM Users a JOIN Users b ON a.country = b.country AND a.user_id < b.user_id
ORDER BY a.country;

-- ============================================================
-- 8. DCL - ACCESS CONTROL
-- ============================================================

CREATE USER IF NOT EXISTS 'app_reader'@'localhost'    IDENTIFIED BY 'ReaderPass123!';
CREATE USER IF NOT EXISTS 'app_writer'@'localhost'    IDENTIFIED BY 'WriterPass123!';
CREATE USER IF NOT EXISTS 'app_admin'@'localhost'     IDENTIFIED BY 'AdminPass123!';
CREATE USER IF NOT EXISTS 'app_analytics'@'localhost' IDENTIFIED BY 'Analytics123!';

-- Reader: catalog read-only
GRANT SELECT ON MovieStreamingDB.Movies           TO 'app_reader'@'localhost';
GRANT SELECT ON MovieStreamingDB.Genres           TO 'app_reader'@'localhost';
GRANT SELECT ON MovieStreamingDB.Actors           TO 'app_reader'@'localhost';
GRANT SELECT ON MovieStreamingDB.Directors        TO 'app_reader'@'localhost';
GRANT SELECT ON MovieStreamingDB.Languages        TO 'app_reader'@'localhost';
GRANT SELECT ON MovieStreamingDB.vw_MovieCatalog  TO 'app_reader'@'localhost';
GRANT SELECT ON MovieStreamingDB.vw_TopRatedMovies TO 'app_reader'@'localhost';

-- Writer: user-facing read/write
GRANT SELECT, INSERT, UPDATE ON MovieStreamingDB.Users         TO 'app_writer'@'localhost';
GRANT SELECT, INSERT, UPDATE ON MovieStreamingDB.Reviews       TO 'app_writer'@'localhost';
GRANT SELECT, INSERT, DELETE ON MovieStreamingDB.Watchlist     TO 'app_writer'@'localhost';
GRANT SELECT, INSERT         ON MovieStreamingDB.Watch_History TO 'app_writer'@'localhost';
GRANT SELECT, INSERT         ON MovieStreamingDB.Payments      TO 'app_writer'@'localhost';
GRANT SELECT, INSERT, UPDATE ON MovieStreamingDB.Subscriptions TO 'app_writer'@'localhost';

-- Analytics: full read on all
GRANT SELECT ON MovieStreamingDB.* TO 'app_analytics'@'localhost';

-- Admin: full control
GRANT ALL PRIVILEGES ON MovieStreamingDB.* TO 'app_admin'@'localhost' WITH GRANT OPTION;

-- Revoke delete from writer on Users
REVOKE DELETE ON MovieStreamingDB.Users FROM 'app_writer'@'localhost';

FLUSH PRIVILEGES;

-- ============================================================
-- END OF SCRIPT
-- ============================================================
