# 03 - Modelado con dbt y DuckDB

## Objetivo

Transformar los datos RAW en tablas listas para analizar, con controles de calidad automáticos y sin depender de una cuenta en la nube.

## Por qué DuckDB

La cuenta de prueba de Snowflake venció antes de terminar el proyecto. DuckDB es una base de datos analítica gratuita que corre en la PC y funciona con dbt, así que permitió seguir con el desarrollo.

El SQL se escribió para que también sirva en Snowflake, pero todavía no se ejecutó ahí.

---

## Arquitectura

```text
data/raw/*.csv
      │
      ▼
staging (8 vistas)      corrige tipos y nombres
      │
      ▼
marts (2 tablas)        listas para analizar
      │
      ▼
19 tests de calidad
```

La base se guarda en `data/processed/olist.duckdb` y no se sube a Git.

---

## Qué se hizo

### 1. Capa RAW

Se completaron los scripts de creación y carga de las 9 tablas en `sql/02_create_raw_tables.sql` y `sql/03_load_raw_tables.sql`.

- Todas las columnas son `VARCHAR`, para conservar el dato original.
- Se mantienen los nombres del origen, incluso con errores de escritura (`lenght`).

Falta ejecutar en Snowflake las cargas de pedidos, geolocalización, ítems, pagos, reseñas y productos.

### 2. Staging

Un modelo por tabla de origen, materializado como vista. Convierte textos a fechas, enteros y decimales, y corrige `lenght` a `length`.

`olist_geolocation` todavía no tiene modelo de staging.

### 3. Marts

| Tabla | Una fila por | Contenido |
|---|---|---|
| `fct_orders` | Pedido | Estado, fechas, cantidad de ítems, montos, envío y pagos |
| `dim_products` | Producto | Categoría original y en inglés, y medidas |

### 4. Tests

| Tipo | Cantidad | Qué controla |
|---|---|---|
| `unique` y `not_null` | 12 | Claves sin repetidos ni vacíos |
| `relationships` | 5 | Que cada registro tenga su pedido, producto, cliente o vendedor |
| Reseñas | 1 | Que no se repita la combinación `review_id` + `order_id` |
| Conciliación | 1 | Que los montos de `fct_orders` coincidan con staging |

---

## Decisión de diseño: agrupar antes de unir

Un pedido puede tener varios productos y varios pagos. Si las tablas se unen directamente, las filas se multiplican y los montos se inflan (*fan-out*).

Ejemplo real, pedido `03ecec245220b63fd7f68c1737ba99ba`, con 2 productos y 2 pagos:

| Forma de unir | Filas | Productos | Pagos |
|---|---|---|---|
| Unir directo | 4 | 597,80 | 751,46 |
| Agrupar y después unir | 1 | 298,90 | 375,73 |

El segundo resultado es el correcto. Además, 298,90 de productos más 76,83 de envío da 375,73, lo mismo que se pagó.

Por eso `fct_orders` suma ítems y pagos por pedido en dos CTE separadas antes de unirlos.

---

## Validación

Resultado de `dbt build`: `PASS=29 WARN=0 ERROR=0` (10 modelos y 19 tests).

Totales comparados con los CSV de origen:

| Control | Valor |
|---|---|
| Pedidos en `fct_orders` | 99.441 |
| Productos en `dim_products` | 32.951 |
| Monto de ítems | 13.591.643,70 |
| Monto de envío | 2.251.909,54 |
| Monto de pagos | 16.008.872,12 |

Estos valores son la referencia para validar la migración a otra plataforma.

---

## Hallazgos de calidad

- 2.965 pedidos no tienen fecha de entrega. De ellos, 2.957 no figuran como entregados.
- Los otros 8 figuran como `delivered`, pero sin fecha: es una inconsistencia del origen.
- `review_id` se repite: hay 99.224 reseñas y 98.410 identificadores distintos.
- 2 categorías no tienen traducción: `pc_gamer` y `portateis_cozinha_e_preparadores_de_alimentos`.
- 610 productos no tienen categoría.
- El archivo de reseñas tiene más líneas que registros, porque algunos comentarios incluyen saltos de línea.

Los hallazgos se documentan y no se corrigen, para no alterar el dato sin validarlo con su responsable.

---

## Uso de agentes de IA

Se usó GitHub Copilot en modo agente para escribir parte del SQL, los tests y la documentación, y Claude como apoyo para planificar y revisar.

Forma de trabajo:

1. Reglas escritas en `.github/copilot-instructions.md`.
2. Plan revisado y aprobado antes de cada cambio.
3. Autorización de cada comando.
4. Validación con tests y consultas propias.
5. Commit y push hechos a mano.

---

## Seguridad

- La cuenta, el usuario y el rol de Snowflake se leen de variables de entorno.
- `profiles.yml`, `.env`, los CSV y la base DuckDB no se suben a Git.

---

## Próximos pasos

- Migrar el proyecto a Databricks y comparar los totales con los de este documento.
- Conectar Power BI a las tablas finales.
- Automatizar la ejecución.
