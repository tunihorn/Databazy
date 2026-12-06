\set ON_ERROR_STOP on
TRUNCATE bronze.users, bronze.movies, bronze.ratings, bronze.occupations, bronze.age_group, bronze.genres, bronze.genres_movies;
\copy bronze.users(id, age, gender, occupation_id, zip_code) FROM 'data/users.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8')
\copy bronze.movies(id, title, release_year) FROM 'data/movies.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8')
\copy bronze.ratings(id, user_id, movie_id, rating, rated_at) FROM 'data/ratings.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8')
\copy bronze.occupations(id, name) FROM 'data/occupations.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8')
\copy bronze.age_group(id, name) FROM 'data/age_group.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8')
\copy bronze.genres(id, name) FROM 'data/genres.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8')
\copy bronze.genres_movies(id, movie_id, genre_id) FROM 'data/genres_movies.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8')
