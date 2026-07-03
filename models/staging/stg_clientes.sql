MODEL (
  name staging.stg_clientes,
  kind FULL,
  cron '@daily',
  grain cliente_id
);

WITH clientes AS (
  SELECT * FROM raw.clientes
),
final AS (
  SELECT
    cliente_id,
    TRIM(nombre) AS nombre,
    LOWER(TRIM(email)) AS email,
    fecha_alta,
    UPPER(pais) AS pais
  FROM clientes
)
SELECT *
FROM final
