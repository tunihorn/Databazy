SELECT
    NULLIF(TRIM(id), '')::INT AS age_group_id,
    NULLIF(TRIM(name), '') AS age_group_name
FROM "movielens_dbt"."bronze"."age_group"