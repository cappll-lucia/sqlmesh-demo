MODEL (
  name warehouse.dim_clientes,
  kind FULL,
  cron '@daily',
  grain cliente_id,
  audits (
    UNIQUE_VALUES(columns = (cliente_id)),
    NOT_NULL(columns = (cliente_id))
  )
);

SELECT 
    cliente_id,
    nombre,
    email,
    pais,
    fecha_alta,
    dias_antiguedad
FROM intermediate.int_clientes
