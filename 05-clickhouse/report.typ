#set page(paper: "a4", margin: (x: 2cm, y: 2cm), numbering: "1")
#set text(font: "Liberation Serif", size: 12pt, lang: "ru")
#set par(first-line-indent: 1cm, justify: true, spacing: 1.05em)
#set heading(numbering: "1.")
#show heading: it => {
  set text(size: 14pt, weight: "bold")
  it
}
#show raw: set text(font: "DejaVu Sans Mono")
#show raw.where(block: true): set text(size: 9pt)
#show raw.where(block: true): it => block(
  width: 100%, fill: luma(247), inset: 7pt, radius: 2pt,
  above: 0.7em, below: 0.7em, it,
)
#show figure.caption: set text(size: 10pt)

#align(center)[
  #text(size: 16pt, weight: "bold")[Таблица orders в ClickHouse]
  #v(0.4em)
  Домашнее задание по теме «Введение в NoSQL»
  #v(0.4em)
  Выполнил: Терехов Максим
]

#v(1em)

= Задание

Нужно создать в ClickHouse таблицу `orders` на движке MergeTree с полями `order_id`, `customer_id`, `product_name`, `category`, `price`, `quantity` и `order_date`. Сортировка задаётся по `order_date`, потому что по дате чаще всего идут фильтры и агрегаты. Затем добавить 7–10 строк и выполнить четыре запроса: заказы категории «Электроника», число заказов за 12 ноября 2025 года, заказы на сумму больше 10 000 рублей и самый дорогой товар по цене за единицу.

= Таблица

ClickHouse это колоночная база, поэтому таблица описывается с движком и ключом сортировки:

```sql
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
```

`ORDER BY order_date` задаёт порядок хранения строк внутри кусков данных. По этому ключу строится разреженный индекс, поэтому фильтр по дате читает только нужные гранулы, а не всю таблицу. Для сумм выбрал `Decimal(10, 2)`, чтобы не терять копейки, для количества хватит `UInt8`.

= Данные

В таблицу добавлено десять заказов за 10–16 ноября 2025 года. Специально сделал так, чтобы на 12 ноября приходилось три заказа, а среди товаров были и дорогая техника, и дешёвые аксессуары.

```sql
INSERT INTO orders VALUES
    (1, 101, 'Смартфон Xiaomi Redmi Note 13', 'Электроника', 24990.00, 2, '2025-11-10'),
    (2, 102, 'Ноутбук ASUS Vivobook 16', 'Электроника', 62990.00, 1, '2025-11-12'),
    (3, 103, 'Наушники JBL Tune 520BT', 'Электроника', 4990.00, 3, '2025-11-12'),
    (4, 104, 'Кабель USB-C 1 м', 'Аксессуары', 690.00, 5, '2025-11-12'),
    ...
    (10, 110, 'Ноутбук Apple MacBook Air M3', 'Электроника', 119990.00, 1, '2025-11-16');
```

= Запросы

Все запросы выполнялись одним файлом `orders.sql`, структура таблицы и результаты приведены на рисунке 1. Ниже разбор каждого запроса.

#figure(
  image("screenshots/clickhouse.png", width: 100%),
  caption: [Структура таблицы и результаты запросов],
)


== Заказы категории «Электроника»

```sql
SELECT order_id, product_name, category, price, quantity, order_date
FROM orders
WHERE category = 'Электроника'
ORDER BY order_id;
```

Нашлось пять заказов: смартфон, два ноутбука, наушники и телевизор.

== Заказы за 12 ноября 2025 года

```sql
SELECT count() AS orders_count
FROM orders
WHERE order_date = '2025-11-12';
```

Результат 3. Дата хранится в своём типе `Date`, поэтому сравнение идёт без преобразования строки.

== Заказы на сумму больше 10 000 рублей

```sql
SELECT order_id, product_name, price, quantity, price * quantity AS total
FROM orders
WHERE price * quantity > 10000
ORDER BY total DESC;
```

Под условие прошли семь заказов. Первое место у MacBook Air на 119 990 рублей, последнее у наушников: 4990 умножить на 3 равно 14 970.

== Самый дорогой товар по цене за единицу

```sql
SELECT order_id, product_name, category, price
FROM orders
ORDER BY price DESC
LIMIT 1;
```

Самая высокая цена за единицу у ноутбука Apple MacBook Air M3, 119 990 рублей. Сортировка по `price`, а не по `price * quantity`, потому что нужна цена одной штуки.

= Вывод

Таблица на MergeTree хранит данные отсортированными по ключу `order_date`, поэтому запрос за конкретный день читает небольшую часть таблицы. В обычной строковой СУБД для такого запроса понадобился бы отдельный индекс, здесь порядок хранения задаётся при создании таблицы и меняется только пересозданием.

ClickHouse не проверяет уникальность строк и не поддерживает транзакции в привычном виде. Это плата за скорость на больших объёмах: вставка идёт пакетами, а запросы читают только те колонки, которые указаны в `SELECT`.
