DROP TABLE IF EXISTS orders;

CREATE TABLE orders
(
    order_id UInt32,
    customer_id UInt32,
    product_name String,
    category String,
    price Decimal(10, 2),
    quantity UInt8,
    order_date Date
)
ENGINE = MergeTree
ORDER BY order_date;

INSERT INTO orders VALUES
    (1, 101, 'Смартфон Xiaomi Redmi Note 13', 'Электроника', 24990.00, 2, '2025-11-10'),
    (2, 102, 'Ноутбук ASUS Vivobook 16', 'Электроника', 62990.00, 1, '2025-11-12'),
    (3, 103, 'Наушники JBL Tune 520BT', 'Электроника', 4990.00, 3, '2025-11-12'),
    (4, 104, 'Кабель USB-C 1 м', 'Аксессуары', 690.00, 5, '2025-11-12'),
    (5, 105, 'Кофемашина De Longhi Magnifica S', 'Бытовая техника', 42990.00, 1, '2025-11-13'),
    (6, 106, 'Пылесос Dyson V15 Detect', 'Бытовая техника', 69990.00, 1, '2025-11-14'),
    (7, 107, 'Чехол для iPhone 15', 'Аксессуары', 1990.00, 4, '2025-11-14'),
    (8, 108, 'Телевизор LG 55 дюймов', 'Электроника', 54990.00, 1, '2025-11-15'),
    (9, 109, 'Клавиатура Logitech K380', 'Аксессуары', 3490.00, 2, '2025-11-15'),
    (10, 110, 'Ноутбук Apple MacBook Air M3', 'Электроника', 119990.00, 1, '2025-11-16');

SELECT order_id, product_name, category, price, quantity, order_date
FROM orders
WHERE category = 'Электроника'
ORDER BY order_id;

SELECT count() AS orders_count
FROM orders
WHERE order_date = '2025-11-12';

SELECT order_id, product_name, price, quantity, price * quantity AS total
FROM orders
WHERE price * quantity > 10000
ORDER BY total DESC;

SELECT order_id, product_name, category, price
FROM orders
ORDER BY price DESC
LIMIT 1;
