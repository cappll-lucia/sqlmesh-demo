MODEL (
  name staging.stg_pedidos,
  kind INCREMENTAL_BY_TIME_RANGE (
    time_column fecha_pedido
  ),
  cron '@daily',
  grain pedido_id
);

WITH pedidos AS (
  SELECT * FROM raw.pedidos
),
final AS (
    SELECT
    pedido_id,
    cliente_id,
    producto_id,
    cantidad,
    fecha_pedido,
    LOWER(TRIM(estado)) AS estado
  FROM pedidos
  WHERE fecha_pedido BETWEEN @start_date AND @end_date
)
SELECT *
FROM final
