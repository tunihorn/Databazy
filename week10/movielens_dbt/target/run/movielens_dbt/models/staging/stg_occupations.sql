
  create view "movielens_dbt"."dbt_silver"."stg_occupations__dbt_tmp"
    
    
  as (
    SELECT
    NULLIF(TRIM(id), '')::INT AS occupation_id,
    NULLIF(TRIM(name), '') AS occupation_name
FROM "movielens_dbt"."bronze"."occupations"
  );