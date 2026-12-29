import csv

with open("data/raw/olist_orders_dataset.csv", encoding="utf-8") as f:
    filas = list(csv.DictReader(f))

ids = [fila["order_id"] for fila in filas]
print("Filas:", len(filas))
print("order_id duplicados:", len(ids) - len(set(ids)))
for columna in filas[0]:
    print("Vacios en", columna + ":", sum(1 for fila in filas if not fila[columna]))