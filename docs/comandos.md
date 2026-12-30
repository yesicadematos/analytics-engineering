# Comandos del proyecto

Se ejecutan en Git Bash, desde la raíz del proyecto y con el entorno `.venv` activado, salvo que se indique otra cosa.

## Preparar el entorno

```bash
# Activar el entorno virtual
source .venv/Scripts/activate

# Instalar las dependencias
pip install -r requirements.txt

# Ver las versiones de dbt y sus conectores
dbt --version
```

## Archivos y carpetas

```bash
# Ver en qué carpeta estoy
pwd

# Listar los archivos de una carpeta
ls data/raw

# Entrar a una carpeta y volver atrás
cd docs
cd ..

# Contar cuántas veces aparece un texto en un archivo
grep -c "COPY INTO" sql/03_load_raw_tables.sql
```

## dbt

```bash
# Comprobar la conexión y la configuración
dbt debug

# Crear los modelos y ejecutar los tests
dbt build

# Ejecutar solo los tests
dbt test
```

## Databricks

```bash
dbt debug --target databricks
dbt build --target databricks
```

Sin `--target`, dbt usa DuckDB.

Consultar sin abrir otra herramienta:

```bash
# Totales de fct_orders
dbt show --inline "select count(*) as filas, sum(items_amount) as items, sum(freight_amount) as envio, sum(payment_amount) as pagos from {{ ref('fct_orders') }}"

# Cantidad de productos
dbt show --inline "select count(*) as filas from {{ ref('dim_products') }}"

# Ventas por mes de pedidos entregados
dbt show --limit 30 --inline "select date_trunc('month', order_purchase_timestamp) as mes, count(*) as pedidos, sum(items_amount) as ventas from {{ ref('fct_orders') }} where order_status = 'delivered' group by 1 order by 1"
```

## DuckDB

```bash
# Abrir la interfaz web para consultar la base
python -c "import duckdb; c = duckdb.connect('data/processed/olist.duckdb'); c.execute('CALL start_ui()'); input('Enter para cerrar...')"
```

Hay que cerrarla con Enter antes de ejecutar `dbt build`, porque la base queda en uso.

## Scripts de Python

```bash
# Validar el CSV de pedidos: filas, duplicados y vacíos
python scripts/validate_orders.py

# Subir los CSV al stage de Snowflake (requiere una cuenta activa)
python scripts/upload_files_to_stage.py

# Revisar la sintaxis de un script sin ejecutarlo
python -m py_compile scripts/upload_files_to_stage.py
```

Las variables que necesita la subida a Snowflake están explicadas en `02_data_ingestion.md`.

## Git: ver cambios

```bash
# Qué archivos cambiaron
git status

# Qué líneas cambiaron (se sale con la tecla q)
git diff

# Resumen de los cambios
git diff --stat

# Últimos 5 commits
git log --oneline -5
```

## Git: guardar y subir

```bash
git add nombre_del_archivo
git status
git commit -m "tipo: descripción del cambio"
git push
```

Tipos usados en los mensajes:

| Tipo | Uso |
|---|---|
| `feat` | Funcionalidad nueva |
| `docs` | Documentación |
| `refactor` | Mejora del código sin cambiar lo que hace |
| `chore` | Configuración y mantenimiento |

Solo la primera vez en una PC:

```bash
git config --global user.name "Nombre Apellido"
git config --global user.email "email_de_github"
```

## Git: deshacer y recuperar

```bash
# Guardar los cambios aparte y recuperarlos después
git stash -u
git stash pop

# Descartar los cambios de un archivo (no se puede deshacer)
git restore ruta/del/archivo

# Sacar un archivo del git add, sin perder los cambios
git restore --staged ruta/del/archivo

# Dejar de versionar un archivo sin borrarlo de la PC
git rm --cached ruta/del/archivo

# Recuperar los CSV originales desde el historial
git restore --source=8ce9285 -- "data/raw/*.csv"
```

## Seguridad

```bash
# Buscar si quedó un dato sensible en los archivos
git grep --untracked -n -i "texto_a_buscar"
```

## Consultas SQL de validación

Pedidos repetidos. Los dos valores deben ser iguales:

```sql
SELECT COUNT(*) AS filas, COUNT(DISTINCT order_id) AS pedidos
FROM olist.main.fct_orders;
```

Pedidos entregados sin fecha de entrega. Resultado esperado: 8 filas.

```sql
SELECT order_id, order_purchase_timestamp
FROM olist.main.fct_orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NULL;
```

Ventas por categoría:

```sql
SELECT p.product_category_name_english AS categoria,
       SUM(i.price) AS ventas
FROM olist.main.stg_order_items i
JOIN olist.main.dim_products p ON i.product_id = p.product_id
GROUP BY 1
ORDER BY ventas DESC
LIMIT 10;
```
