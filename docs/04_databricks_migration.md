# 04 - Migración a Databricks

## Objetivo

Ejecutar en la nube, con Databricks Free Edition, el proyecto que corría localmente en DuckDB.

## Arquitectura

```text
CSV
 │
 ▼
Volumen workspace.raw.landing
 │
 ▼
9 tablas en workspace.raw
 │
 ▼
dbt
 │
 ▼
workspace.analytics (8 vistas y 2 tablas)
```

## Equivalencias con Snowflake

| Snowflake | Databricks |
|---|---|
| Base `AE_DB` | Catálogo `workspace` |
| Esquema `RAW` | Esquema `raw` |
| Stage `RAW_STAGE` | Volumen `workspace.raw.landing` |

## Carga RAW

El script `databricks/01_carga_raw.ipynb` carga los CSV desde el volumen `workspace.raw.landing` hacia 9 tablas en `workspace.raw`.

- Todas las columnas quedan como texto.
- La opción `multiLine` permite leer comentarios de reseñas con saltos de línea.
- La opción `escape` maneja las comillas dobles dentro del texto.
- La carga se puede ejecutar de nuevo sin duplicar datos.

Filas cargadas, iguales a las de los archivos de origen:

| Tabla | Filas |
|---|---:|
| `customers` | 99.441 |
| `geolocation` | 1.000.163 |
| `order_items` | 112.650 |
| `order_payments` | 103.886 |
| `order_reviews` | 99.224 |
| `orders` | 99.441 |
| `products` | 32.951 |
| `sellers` | 3.095 |
| `category_name_translation` | 71 |

## Compatibilidad de dbt

Databricks no acepta `varchar` sin largo y devuelve el error `DATATYPE_MISSING_SIZE`. Se reemplazó por `dbt.type_string()`.

En `_sources.yml`, la base se elige según `target.type`. Así, el mismo código corre en DuckDB y en Databricks.

## Conexión

El target `databricks` en `profiles.yml` usa `auth_type: oauth`; no necesita un token. Ejemplo con host y `http_path` ficticios:

```yaml
analytics_engineering:
  target: databricks
  outputs:
    databricks:
      type: databricks
      catalog: workspace
      schema: analytics
      host: example.cloud.databricks.com
      http_path: /sql/1.0/warehouses/example
      auth_type: oauth
```

## Validación

`dbt build --target databricks` dio `PASS=29 ERROR=0`.

Resultados comparados entre DuckDB y Databricks:

| Control | DuckDB | Databricks |
|---|---:|---:|
| Pedidos | 99.441 | 99.441 |
| Productos | 32.951 | 32.951 |
| Ítems | 13.591.643,70 | 13.591.643,70 |
| Envío | 2.251.909,54 | 2.251.909,54 |
| Pagos | 16.008.872,12 | 16.008.872,12 |

## Próximos pasos

- Conectar Power BI.
- Automatizar la ejecución.
