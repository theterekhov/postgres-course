"""CRUD-операции с PostgreSQL из Python.

Скрипт подключается к базе через psycopg 3 и реализует четыре операции
над таблицей products: создание, чтение, обновление и удаление.

Параметры подключения берутся из переменных окружения, значения по
умолчанию совпадают с настройками из README:

    DB_NAME=crud_app
    DB_USER=crud_user
    DB_PASSWORD=crud_pass
    DB_HOST=127.0.0.1
    DB_PORT=5432

Запуск демонстрации: python crud_app.py
"""

from __future__ import annotations

import os
from contextlib import contextmanager
from decimal import Decimal
from typing import Any, Iterator

import psycopg
from psycopg import sql
from psycopg.rows import dict_row

# Поля, которые разрешено менять через update().
UPDATABLE_FIELDS = ("name", "price", "quantity")

# Список полей для read_all().
SELECT_FIELDS = "id, name, price, quantity, created_at"


def get_db_config() -> dict[str, Any]:
    """Собирает параметры подключения из переменных окружения."""
    return {
        "dbname": os.getenv("DB_NAME", "crud_app"),
        "user": os.getenv("DB_USER", "crud_user"),
        "password": os.getenv("DB_PASSWORD", "crud_pass"),
        "host": os.getenv("DB_HOST", "127.0.0.1"),
        "port": int(os.getenv("DB_PORT", "5432")),
    }


@contextmanager
def get_connection() -> Iterator[psycopg.Connection]:
    """Открывает соединение и гарантированно закрывает его после работы."""
    connection = psycopg.connect(**get_db_config())
    try:
        yield connection
    finally:
        connection.close()


def init_schema() -> None:
    """Создаёт таблицу products, если её ещё нет."""
    with get_connection() as connection, connection.cursor() as cursor:
        cursor.execute(
            """
            CREATE TABLE IF NOT EXISTS products (
                id BIGSERIAL PRIMARY KEY,
                name TEXT NOT NULL,
                price NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
                quantity INTEGER NOT NULL DEFAULT 0 CHECK (quantity >= 0),
                created_at TIMESTAMPTZ NOT NULL DEFAULT now()
            )
            """
        )
        connection.commit()


def create(name: str, price: float | Decimal, quantity: int) -> int:
    """Добавляет новую запись и возвращает её id."""
    with get_connection() as connection, connection.cursor() as cursor:
        cursor.execute(
            """
            INSERT INTO products (name, price, quantity)
            VALUES (%s, %s, %s)
            RETURNING id
            """,
            (name, price, quantity),
        )
        row = cursor.fetchone()
        connection.commit()

    if row is None:
        raise RuntimeError("PostgreSQL не вернул id новой записи")
    return row[0]


def read_all() -> list[dict[str, Any]]:
    """Возвращает все записи в виде списка словарей."""
    with get_connection() as connection, connection.cursor(row_factory=dict_row) as cursor:
        cursor.execute(
            sql.SQL("SELECT {fields} FROM products ORDER BY id").format(
                fields=sql.SQL(SELECT_FIELDS)
            )
        )
        return list(cursor.fetchall())


def update(id: int, fields: dict[str, Any]) -> bool:
    """Обновляет указанные поля записи с заданным id.

    Возвращает True, если запись найдена и обновлена, иначе False.
    Недопустимые имена полей отклоняются, чтобы SQL нельзя было
    подменить через аргумент fields.
    """
    if not fields:
        raise ValueError("fields не может быть пустым")

    unknown = set(fields) - set(UPDATABLE_FIELDS)
    if unknown:
        raise ValueError(f"Нельзя обновлять поля: {', '.join(sorted(unknown))}")

    assignments = sql.SQL(", ").join(
        sql.SQL("{column} = {value}").format(
            column=sql.Identifier(column),
            value=sql.Placeholder(),
        )
        for column in fields
    )
    with get_connection() as connection, connection.cursor() as cursor:
        cursor.execute(
            sql.SQL("UPDATE products SET {assignments} WHERE id = %s").format(
                assignments=assignments
            ),
            (*fields.values(), id),
        )
        updated = cursor.rowcount
        connection.commit()

    return updated > 0


def delete(id: int) -> bool:
    """Удаляет запись по id. Возвращает True, если запись существовала."""
    with get_connection() as connection, connection.cursor() as cursor:
        cursor.execute("DELETE FROM products WHERE id = %s", (id,))
        deleted = cursor.rowcount
        connection.commit()

    return deleted > 0


def demo() -> None:
    """Демонстрация всех четырёх операций на тестовых данных."""
    init_schema()

    first_id = create("Клавиатура", 4500.00, 12)
    second_id = create("Мышь", 1500.00, 30)
    create("Монитор", 24000.00, 5)
    print(f"Добавлены записи с id {first_id} и {second_id}")

    print("\nВсе записи после create():")
    for row in read_all():
        print(row)

    update(second_id, {"price": 1350.00, "quantity": 25})
    update(first_id, {"name": "Механическая клавиатура"})
    print("\nЗаписи после update():")
    for row in read_all():
        print(row)

    deleted = delete(second_id)
    print(f"\ndelete({second_id}) вернул {deleted}")
    print("Записи после delete():")
    for row in read_all():
        print(row)


if __name__ == "__main__":
    demo()
