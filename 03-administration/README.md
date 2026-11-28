# Администрирование и безопасность: dvdrental

## База

Взял учебную базу dvdrental (PostgreSQL Tutorial) и восстановил из дампа.

```bash
createdb dvdrental
psql -d dvdrental -f dvdrental
```

Получилось 15 таблиц, 1000 фильмов и 16044 аренды.

## Бэкап

```bash
pg_dump -Fc -d dvdrental -f dvdrental.dump
ls -lh dvdrental.dump
createdb -T template0 dvdrental_restore
pg_restore -d dvdrental_restore dvdrental.dump
```

Дамп занимает 647 КБ. После восстановления проверил: 1000 фильмов, 16044 аренды, 14596 платежей, всё совпадает.

Скрин: `screenshots/backup.png`.

## ERD

`erd.png` и `erd.svg`. На диаграмме 15 таблиц и 18 внешних ключей, PK и FK подписаны.

## Запросы

`dvdrental_queries.sql`:

1. Топ-10 фильмов по числу аренд: `film`, `inventory`, `rental`.
2. Выручка по категориям: `payment`, `rental`, `inventory`, `film_category`, `category`.
3. Топ-10 клиентов по сумме платежей: `customer`, `address`, `city`, `country`, `payment`.
4. Фильмы, которые ни разу не брали: `film` и `NOT EXISTS` по `inventory` и `rental`.

Результаты на скрине `screenshots/queries.png`.

## Запуск

```bash
psql -d dvdrental -f dvdrental_queries.sql
```
