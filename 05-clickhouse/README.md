# ClickHouse: таблица orders

Скрипт `orders.sql` создаёт таблицу `orders` на движке MergeTree с сортировкой по `order_date`, вставляет десять заказов и выполняет четыре запроса.

Поля: `order_id`, `customer_id`, `product_name`, `category`, `price`, `quantity`, `order_date`.

## Запросы

1. Все заказы категории «Электроника», пять строк.
2. Количество заказов за 2025-11-12, три заказа.
3. Заказы, у которых `price * quantity > 10000`, семь строк.
4. Самый дорогой товар по цене за единицу, MacBook Air M3 за 119 990 рублей.

## Запуск

```bash
docker run -d --name ch-hw -p 127.0.0.1:55438:8123 -p 127.0.0.1:55439:9000 clickhouse/clickhouse-server:24.8-alpine
docker cp orders.sql ch-hw:/tmp/orders.sql
docker exec -i ch-hw clickhouse-client --multiquery --format PrettyCompact < orders.sql
```

Вывод: `screenshots/clickhouse.png`, отчёт: `Терехов_МА_ClickHouse.pdf`.
