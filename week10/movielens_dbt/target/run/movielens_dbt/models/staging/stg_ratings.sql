
  create view "movielens_dbt"."dbt_silver"."stg_ratings__dbt_tmp"
    
    
  as (
    SELECT
    NULLIF(TRIM(id), '')::INT AS rating_id,
    NULLIF(TRIM(user_id), '')::INT AS user_id,
    NULLIF(TRIM(movie_id), '')::INT AS movie_id,
    NULLIF(TRIM(rating), '')::NUMERIC AS rating,
    NULLIF(TRIM(rated_at), '')::TIMESTAMP AS rated_at
FROM "movielens_dbt"."bronze"."ratings"
  );