MODEL (
  name raw.pedidos,
  kind SEED (
    path '../../seeds/raw_pedidos.csv'
  ),
  columns (
    pedido_id INT,
    cliente_id INT,
    producto_id INT,
    cantidad INT,
    fecha_pedido DATE,
    estado TEXT
  )
);
