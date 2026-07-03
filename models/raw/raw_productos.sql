MODEL (
  name raw.productos,
  kind SEED (
    path '../../seeds/raw_productos.csv'
  ),
  columns (
    producto_id INT,
    nombre_producto TEXT,
    categoria TEXT,
    precio_unitario DOUBLE PRECISION
  )
);
