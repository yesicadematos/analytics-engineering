# Analytics Engineering con Snowflake y dbt

Proyecto personal con el dataset público de e-commerce de Olist.

## Flujo
- **Snowflake:** CSV → script en Python → stage → tablas RAW
- **Local:** CSV → DuckDB → staging → marts, con dbt
- **Databricks Free Edition:** CSV → volumen `workspace.raw.landing` → 9 tablas en `workspace.raw` → dbt → `workspace.analytics` (8 vistas y 2 tablas)

Los modelos se desarrollaron y probaron en DuckDB, y también se ejecutaron en
Databricks Free Edition. Falta ejecutarlos en Snowflake.

## Modelos
- `staging`: 8 vistas con nombres y tipos corregidos
- `dim_products`: una fila por producto, con categoría en inglés
- `fct_orders`: una fila por pedido, con ítems, envío y pagos

## Validación
- 19 tests de dbt
- Totales comparados con el origen: 99.441 pedidos y 32.951 productos
- DuckDB y Databricks coinciden: 99.441 pedidos, 32.951 productos, 13.591.643,70 en ítems, 2.251.909,54 en envío y 16.008.872,12 en pagos

## Hallazgos de calidad
- 8 pedidos figuran como entregados, pero sin fecha de entrega
- `review_id` se repite en el origen
- 2 categorías no tienen traducción

## Cómo ejecutarlo
1. Descargar los CSV de Olist en `data/raw/`
2. `pip install dbt-duckdb`
3. Crear `profiles.yml` en la raíz:

```yaml
analytics_engineering:
  target: dev
  outputs:
    dev:
      type: duckdb
      path: data/processed/olist.duckdb
```

4. `dbt build`

## Documentación
- [Configuración del entorno](docs/01_project_setup.md)
- [Carga a Snowflake](docs/02_data_ingestion.md)
- [Modelado con dbt y DuckDB](docs/03_dbt_duckdb_local.md)
- [Migración a Databricks](docs/04_databricks_migration.md)
- [Guía de comandos](docs/comandos.md)

## Pendiente
- [ ] Ejecutar las cargas restantes y los modelos en Snowflake

Desarrollado con apoyo de herramientas de IA, con revisión y validación propia.
