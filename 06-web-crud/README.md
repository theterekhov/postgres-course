# Работа с PostgreSQL из веб-приложения

Скрипт `crud_app.py` подключается к PostgreSQL через драйвер `psycopg` 3 и реализует четыре операции над таблицей `products`:

| Функция | Что делает | Что возвращает |
|---|---|---|
| `create(name, price, quantity)` | добавляет запись через `INSERT` | `id` новой записи |
| `read_all()` | читает все строки через `SELECT` | список словарей |
| `update(id, fields)` | меняет переданные поля через `UPDATE` | `True`, если запись найдена |
| `delete(id)` | удаляет запись через `DELETE` | `True`, если запись существовала |

Все запросы параметризованы (`%s` и `sql.Placeholder()`), поэтому значения не склеиваются в текст SQL. Имена обновляемых полей сверяются со списком `UPDATABLE_FIELDS`, а имена колонок подставляются через `sql.Identifier` — подменить SQL через аргумент `fields` нельзя. Изменения фиксируются явным `commit()`, соединение закрывается в `finally`.

## Подключение

Параметры подключения задаются переменными окружения:

| Переменная | Значение по умолчанию |
|---|---|
| `DB_NAME` (dbname) | `crud_app` |
| `DB_USER` (user) | `crud_user` |
| `DB_PASSWORD` (password) | `crud_pass` |
| `DB_HOST` | `127.0.0.1` |
| `DB_PORT` | `5432` |

Файл `.env.example` — шаблон параметров. Задайте их переменными окружения (`export DB_NAME=...`) или подставьте свои значения в команду запуска ниже; `.env` в `.gitignore`. Значение по умолчанию для пароля — только пример для локальной учебной базы, в реальном приложении пароль хранят в переменной окружения или секрет-хранилище.

## Таблица

`schema.sql` создаёт таблицу:

```sql
CREATE TABLE IF NOT EXISTS products (
    id BIGSERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    price NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
    quantity INTEGER NOT NULL DEFAULT 0 CHECK (quantity >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
```

Ту же таблицу создаёт `init_schema()` внутри `crud_app.py`, поэтому перед первым запуском отдельно выполнять SQL не обязательно.

## Запуск

```bash
cd 06-web-crud
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt

export DB_NAME=crud_app DB_USER=crud_user DB_PASSWORD=crud_pass
python crud_app.py
```

Демонстрация в `demo()` проходит полный цикл: создаёт три записи, выводит их через `read_all()`, меняет цену и название через `update()`, удаляет одну запись через `delete()` и снова печатает таблицу.

Примерный вывод:

```text
Добавлены записи с id 1 и 2

Все записи после create():
{'id': 1, 'name': 'Клавиатура', 'price': Decimal('4500.00'), 'quantity': 12, ...}
{'id': 2, 'name': 'Мышь', 'price': Decimal('1500.00'), 'quantity': 30, ...}
{'id': 3, 'name': 'Монитор', 'price': Decimal('24000.00'), 'quantity': 5, ...}

Записи после update():
{'id': 1, 'name': 'Механическая клавиатура', 'price': Decimal('4500.00'), ...}
{'id': 2, 'name': 'Мышь', 'price': Decimal('1350.00'), 'quantity': 25, ...}

delete(2) вернул True
```

## Файлы

- `crud_app.py` — подключение и четыре CRUD-функции;
- `schema.sql` — описание таблицы `products`;
- `requirements.txt` — зависимость `psycopg[binary]`;
- `.env.example` — шаблон параметров подключения.
