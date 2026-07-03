MODEL (
  name raw.clientes,
  kind SEED (
    path '../../seeds/raw_clientes.csv'
  ),
  columns (
    cliente_id INT,
    nombre TEXT,
    email TEXT,
    fecha_alta DATE,
    pais TEXT
  )
);
