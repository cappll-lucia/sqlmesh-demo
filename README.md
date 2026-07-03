# sqlmesh-demo

Proyecto SQLMesh corriendo sobre Postgres (Docker), con 4 capas de modelos:

```
raw (seed) → staging → intermediate → warehouse
```

`warehouse.dim_clientes` (FULL) y `warehouse.fact_pedidos` (INCREMENTAL_BY_TIME_RANGE) son los modelos finales. Se alimentan de `intermediate.int_clientes` e `intermediate.int_pedidos`.

## Arquitectura: capa virtual vs. capa física

SQLMesh separa lo que consultás de dónde vive físicamente el dato:

- **Capa virtual** (`raw`, `staging`, `intermediate`, `warehouse`): siempre son **vistas**. Es lo único que consultan queries/BI. Nunca cambia de nombre.
- **Capa física**: las tablas reales, con naming `table_only` (`<tabla>__<fingerprint>`, sin prefijo de schema). Ubicación por `physical_schema_mapping` en `config.yaml`:
  - `raw` → `physical_raw`
  - `staging` → `physical_staging`
  - `intermediate` → `physical_intermediate`
  - `warehouse` → sin mapear, usa el default de SQLMesh (`sqlmesh__warehouse`)
- **State** (`sqlmesh` schema / base de datos): metadata interna de SQLMesh (snapshots, environments, intervals). No se toca a mano.

Las tablas físicas **no se duplican por environment** — están identificadas por el fingerprint del modelo (query + config), no por el nombre del environment. Lo que cambia entre `dev` y `prod` es únicamente a qué tabla física apunta la vista.

## Requisitos

- Docker + Docker Compose
- [uv](https://docs.astral.sh/uv/)

## Setup inicial

```bash
cp .env.example .env
```

Revisá `POSTGRES_PORT` en `.env` — el default es `5433` para no chocar con un Postgres local que ya use el `5432`. Ajustá si hace falta.

```bash
docker compose up -d       # levanta Postgres
uv sync                    # instala dependencias (sqlmesh + psycopg2)
docker compose ps          # esperar a que el healthcheck diga "healthy"
```

Conexión para DBeaver / psql / cualquier cliente:

| Campo | Valor (default en `.env.example`) |
|---|---|
| Host | `localhost` |
| Port | `5433` |
| Database | `sqlmesh` |
| User | `sqlmesh` |
| Password | `sqlmesh` |

## Flujo de trabajo: dev → prod

### 1. Crear el environment de desarrollo

```bash
uv run sqlmesh plan dev
```

Confirmá con `y` cuando te muestre el resumen. Esto crea:

- Capa virtual: schemas `raw__dev`, `staging__dev`, `intermediate__dev`, `warehouse__dev` (solo vistas).
- Capa física: `physical_raw`, `physical_staging`, `physical_intermediate`, `sqlmesh__warehouse` (tablas reales con hash).
- State: schema `sqlmesh` (`_snapshots`, `_environments`, `_intervals`, etc.)

Refrescá la conexión en tu cliente SQL y explorá: los schemas `*__dev` solo deberían tener objetos bajo "Views"; los schemas físicos, solo bajo "Tables".

### 2. Promover a producción

```bash
uv run sqlmesh plan
```

Sin nombre de environment apunta a `prod` por default. Como el código no cambió desde el paso anterior, **no se re-ejecuta ninguna query** — SQLMesh reconoce que la tabla física ya existe (mismo fingerprint) y solo crea las vistas `raw`, `staging`, `intermediate`, `warehouse` (sin sufijo) apuntando a esas mismas tablas.

### 3. Probar un cambio

Editá un modelo, por ejemplo agregando una columna nueva en `models/intermediate/int_pedidos.sql`:

```sql
p.cantidad * pr.precio_unitario AS monto_total,
p.cantidad >= 2 AS es_pedido_grande,   -- columna nueva
p.fecha_pedido,
p.estado
```

```bash
uv run sqlmesh plan dev
```

SQLMesh te muestra el diff de la query y te pide categorizar el cambio (breaking / non-breaking — una columna nueva aditiva suele auto-categorizarse como non-breaking). Al confirmar, crea una tabla física **nueva** (`int_pedidos__<hash-nuevo>` en `physical_intermediate`) y re-apunta `intermediate__dev.int_pedidos` a ella. La tabla vieja (`int_pedidos__<hash-viejo>`) sigue existiendo, y **`intermediate.int_pedidos` (prod) sigue apuntando a la vieja** — el cambio todavía no se promovió.

Para confirmar esto sin adivinar, comparé a qué tabla física apunta cada environment:

```bash
uv run sqlmesh table_name intermediate.int_pedidos --env dev
uv run sqlmesh table_name intermediate.int_pedidos --env prod
```

Van a imprimir nombres de tabla distintos. Recién cuando corras `uv run sqlmesh plan` (prod) sin revertir el cambio, `intermediate.int_pedidos` pasa a apuntar a la tabla nueva — sin re-ejecutar la query, porque ya fue backfillada en `dev`.

Si el cambio era solo para probar, revertilo en el archivo y corré `uv run sqlmesh plan dev` de nuevo para volver al estado anterior (o simplemente no lo promuevas a prod y descartá el archivo con `git checkout` si ya estaba commiteado).

## Comandos útiles

```bash
uv run sqlmesh plan dev        # plan + apply contra el environment de desarrollo
uv run sqlmesh plan            # plan + apply contra prod
uv run sqlmesh run             # ejecuta intervalos pendientes (cron) contra prod
uv run sqlmesh ui               # UI web local
uv run sqlmesh audit            # corre los audits definidos en los modelos
uv run sqlmesh table_name <modelo> --env <env>   # ver a qué tabla física apunta un modelo en un environment
```

## Reset completo

Para volver a un estado 100% limpio (sin residuos de state, tablas físicas ni vistas):

```bash
uv run sqlmesh destroy         # borra state + tablas físicas + vistas + cache local (pide confirmación)
docker compose down -v         # opcional: borra también el volumen de datos de Postgres
docker compose up -d
uv run sqlmesh plan dev
uv run sqlmesh plan
```
