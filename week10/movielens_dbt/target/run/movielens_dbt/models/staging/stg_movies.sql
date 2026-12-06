
  create view "movielens_dbt"."dbt_silver"."stg_movies__dbt_tmp"
    
    
  as (
    SELECT
    NULLIF(TRIM(id), '')::INT AS movie_id,
    NULLIF(TRIM(title), '') AS title,
    NULLIF(TRIM(release_year), '')::INT AS release_year
FROM "movielens_dbt"."bronze"."movies"
  );