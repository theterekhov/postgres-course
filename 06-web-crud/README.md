# CRUD на Python и PostgreSQL

Скрипт `crud_app.py` подключается к PostgreSQL через `psycopg` 3 и работает с таблицей `products`. В нём четыре функции из задания:

| Функция | Что делает | Что возвращает |
|---|---|---|
| `create(name, price, quantity)` | добавляет запись через `INSERT` | `id` новой записи |
| `read_all()` | читает все строки через `SELECT` | список словарей |
| `update(id, fields)` | меняет переданные поля через `UPDATE` | `True`, если запись найдена |
| `delete(id)` | удаляет запись через `DELETE` | `True`, если запись была |

Значения передаются в SQL через параметры, а не подставляются в строку. Список полей для `update` ограничен константой `UPDATABLE_FIELDS`, имена колонок подставляются через `sql.Identifier`. После каждого изменения вызывается `commit()`, соединение закрывается в `finally`.

## Подключение

Параметры берутся из переменных окружения:

| Переменная | Значение по умолчанию |
|---|---|
| `DB_NAME` (dbname) | `crud_app` |
| `DB_USER` (user) | `crud_user` |
| `DB_PASSWORD` (password) | `crud_pass` |
| `DB_HOST` | `127.0.0.1` |
| `DB_PORT` | `5432` |

В `.env.example` лежит шаблон. Значения можно экспортировать вручную или подставить свои в команду запуска. Пароль `crud_pass` стоит только как пример для локальной учебной базы, в настоящем проекте его хранят в переменной окружения или секрете.

## Таблица

`schema.sql` создаёт такую таблицу:

```sql
CREATE TABLE IF NOT EXISTS products (
    id BIGSERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    price NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
    quantity INTEGER NOT NULL DEFAULT 0 CHECK (quantity >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
```

Эту же таблицу создаёт `init_schema()` в скрипте, поэтому отдельно запускать SQL перед первым стартом не нужно.

## Запуск

```bash
cd 06-web-crud
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt

export DB_NAME=crud_app DB_USER=crud_user DB_PASSWORD=crud_pass
python crud_app.py
```

Функция `demo()` показывает весь цикл: создаёт три записи, выводит их через `read_all()`, меняет цену и название через `update()`, удаляет одну запись через `delete()` и печатает таблицу ещё раз.

Пример вывода:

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

- `crud_app.py`: подключение и четыре функции;
- `schema.sql`: таблица `products`;
- `requirements.txt`: зависимость `psycopg[binary]`;
- `.env.example`: шаблон параметров подключения.
