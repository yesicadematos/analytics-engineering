/*==============================================================
Proyecto : Analytics Engineering Portfolio
Sprint   : 2 - RAW Layer
Archivo  : 03_load_raw_tables.sql

Objetivo:
Cargar los archivos almacenados en RAW_STAGE dentro de las
tablas del esquema RAW.
==============================================================*/

USE DATABASE AE_DB;
USE SCHEMA RAW;


/*--------------------------------------------------------------
Carga de clientes
--------------------------------------------------------------*/

COPY INTO OLIST_CUSTOMERS
FROM @RAW_STAGE/olist_customers_dataset.csv.gz
FILE_FORMAT = (
    FORMAT_NAME = CSV_FORMAT
)
ON_ERROR = 'ABORT_STATEMENT';


/*--------------------------------------------------------------
Carga de vendedores
--------------------------------------------------------------*/

COPY INTO OLIST_SELLERS
FROM @RAW_STAGE/olist_sellers_dataset.csv.gz
FILE_FORMAT = (
    FORMAT_NAME = CSV_FORMAT
)
ON_ERROR = 'ABORT_STATEMENT';


/*--------------------------------------------------------------
Carga de traducción de categorías
--------------------------------------------------------------*/

COPY INTO PRODUCT_CATEGORY_NAME_TRANSLATION
FROM @RAW_STAGE/product_category_name_translation.csv.gz
FILE_FORMAT = (
    FORMAT_NAME = CSV_FORMAT
)
ON_ERROR = 'ABORT_STATEMENT';


/*--------------------------------------------------------------
Carga de pedidos
--------------------------------------------------------------*/

COPY INTO OLIST_ORDERS
FROM @RAW_STAGE/olist_orders_dataset.csv.gz
FILE_FORMAT = (
    FORMAT_NAME = CSV_FORMAT
)
ON_ERROR = 'ABORT_STATEMENT';


/*--------------------------------------------------------------
Carga de geolocalización
--------------------------------------------------------------*/

COPY INTO OLIST_GEOLOCATION
FROM @RAW_STAGE/olist_geolocation_dataset.csv.gz
FILE_FORMAT = (
    FORMAT_NAME = CSV_FORMAT
)
ON_ERROR = 'ABORT_STATEMENT';


/*--------------------------------------------------------------
Carga de artículos de pedidos
--------------------------------------------------------------*/

COPY INTO OLIST_ORDER_ITEMS
FROM @RAW_STAGE/olist_order_items_dataset.csv.gz
FILE_FORMAT = (
    FORMAT_NAME = CSV_FORMAT
)
ON_ERROR = 'ABORT_STATEMENT';


/*--------------------------------------------------------------
Carga de pagos de pedidos
--------------------------------------------------------------*/

COPY INTO OLIST_ORDER_PAYMENTS
FROM @RAW_STAGE/olist_order_payments_dataset.csv.gz
FILE_FORMAT = (
    FORMAT_NAME = CSV_FORMAT
)
ON_ERROR = 'ABORT_STATEMENT';


/*--------------------------------------------------------------
Carga de reseñas de pedidos
--------------------------------------------------------------*/

COPY INTO OLIST_ORDER_REVIEWS
FROM @RAW_STAGE/olist_order_reviews_dataset.csv.gz
FILE_FORMAT = (
    FORMAT_NAME = CSV_FORMAT
)
ON_ERROR = 'ABORT_STATEMENT';


/*--------------------------------------------------------------
Carga de productos
--------------------------------------------------------------*/

COPY INTO OLIST_PRODUCTS
FROM @RAW_STAGE/olist_products_dataset.csv.gz
FILE_FORMAT = (
    FORMAT_NAME = CSV_FORMAT
)
ON_ERROR = 'ABORT_STATEMENT';