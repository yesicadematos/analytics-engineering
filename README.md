# analytics-engineering
# Analytics Engineering con Snowflake y dbt

Proyecto personal para practicar un proceso de datos desde cero, con el
dataset público de e-commerce de Olist.

## Flujo
CSV → script en Python → stage de Snowflake → tablas RAW → dbt (próximo paso)

## Estado
- [x] Configuración de Snowflake y conexión con dbt
- [x] Subida de los archivos al stage con Python (`PUT`)
- [x] Scripts de creación y carga para clientes, vendedores, categorías y pedidos
- [x] Validación del archivo de pedidos: filas, duplicados y nulos
- [ ] Ejecutar la carga de pedidos en Snowflake y comparar con el origen
- [ ] Cargar las tablas restantes
- [ ] Modelos y tests en dbt

## Estructura
- `sql/`: configuración, creación y carga de tablas
- `scripts/`: subida de archivos y validación
- `docs/`: decisiones y documentación

Los CSV no se incluyen en la versión actual del repositorio.