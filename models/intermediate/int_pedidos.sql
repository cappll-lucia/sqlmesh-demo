MODEL (
  name intermediate.int_pedidos,
  kind INCREMENTAL_BY_TIME_RANGE (
    time_column fecha_pedido
  ),
  cron '@daily',
  grain pedido_id
);


WITH pedidos AS (
  SELECT * from staging.stg_pedidos
),
productos AS (
  SELECT * from staging.stg_productos
),
final AS (
  SELECT
    p.pedido_id,
    p.cliente_id,
    p.producto_id,
    pr.categoria,
    p.cantidad,
    pr.precio_unitario,
    p.cantidad * pr.precio_unitario AS monto_total,
    p.fecha_pedido,
    p.estado
  FROM pedidos AS p
  LEFT JOIN productos AS pr
    ON p.producto_id = pr.producto_id
  WHERE
    p.estado != 'cancelado'
    AND p.fecha_pedido BETWEEN @start_date AND @end_date
)
SELECT *
FROM final
