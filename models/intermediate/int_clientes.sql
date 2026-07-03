MODEL (
  name intermediate.int_clientes,
  kind FULL,
  cron '@daily',
  grain cliente_id
);

WITH clientes AS (
  SELECT * FROM staging.stg_clientes
),
final AS (
  SELECT
    cliente_id,
    nombre,
    email,
    pais,
    fecha_alta,
    CAST(CURRENT_DATE - fecha_alta AS INT) AS dias_antiguedad
  FROM clientes
)
SELECT *
FROM final
