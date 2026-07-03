MODEL (
  name staging.stg_productos,
  kind FULL,
  cron '@daily',
  grain producto_id
);


WITH productos AS (
  SELECT * FROM raw.productos
),
final AS (
  SELECT
    producto_id,
    TRIM(nombre_producto) AS nombre_producto,
    TRIM(categoria) AS categoria,
    precio_unitario
  FROM productos
)
SELECT *
FROM final
