MODEL (
  name warehouse.fact_pedidos,
  kind INCREMENTAL_BY_TIME_RANGE (
    time_column fecha_pedido
  ),
  cron '@daily',
  grain pedido_id,
  audits (
    UNIQUE_VALUES(columns = (pedido_id)),
    NOT_NULL(columns = (pedido_id, cliente_id, producto_id))
  )
);

SELECT     
    pedido_id,
    cliente_id,
    producto_id,
    categoria,
    cantidad,
    precio_unitario,
    monto_total,
    fecha_pedido,
    estado
FROM intermediate.int_pedidos
WHERE fecha_pedido BETWEEN @start_date AND @end_date
