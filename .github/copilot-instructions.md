# Reglas del proyecto

- Proyecto dbt. Se ejecuta en DuckDB; el SQL debe servir también en Snowflake.
- RAW conserva el dato original. Los tipos se convierten en staging.
- Agregá por clave antes de unir tablas con varias filas por pedido.
- No inventes columnas: leé el encabezado del CSV.
- No debilites tests para que pasen.
- No hagas commit ni push. Nunca escribas credenciales.