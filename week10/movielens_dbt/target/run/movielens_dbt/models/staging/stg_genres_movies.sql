
  create view "movielens_dbt"."dbt_silver"."stg_genres_movies__dbt_tmp"
    
    
  as (
    SELECT
    NULLIF(TRIM(id), '')::INT AS genre_movie_id,
    NULLIF(TRIM(movie_id), '')::INT AS movie_id,
    NULLIF(TRIM(genre_id), '')::INT AS genre_id
FROM "movielens_dbt"."bronze"."genres_movies"
  );