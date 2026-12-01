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
  #text(size: 16pt, weight: "bold")[Коллекция books в MongoDB]
  #v(0.4em)
  Домашнее задание по теме «Введение в NoSQL»
  #v(0.4em)
  Выполнил: Терехов Максим
]

#v(1em)

= Задание

Нужно создать в MongoDB коллекцию `books` с данными о книгах. Каждый документ содержит поля `title`, `author`, `year`, `genre` и `pages`. В коллекцию добавляются пять книг. Затем нужно найти все книги, изданные после 1950 года, и все книги жанра «роман».

= Выполнение

Работу выполнял в MongoDB 7 через оболочку `mongosh`. Скрипт `books.js` создаёт базу `library`, удаляет старую коллекцию и вставляет пять документов.

```javascript
const library = db.getSiblingDB('library');

library.books.drop();

library.books.insertMany([
    {
        title: 'Гарри Поттер и философский камень',
        author: 'Дж. К. Роулинг',
        year: 1997,
        genre: 'фэнтези',
        pages: 432
    },
    ...
]);

print('Книг в коллекции: ' + library.books.countDocuments());
```

Для поиска после 1950 года используется оператор сравнения `$gt`:

```javascript
library.books.find({ year: { $gt: 1950 } }, { _id: 0 })
             .sort({ year: 1 })
             .forEach(printjson);
```

Второй аргумент `find` задаёт проекцию: поле `_id` исключено, остальные поля выводятся полностью. Сортировка по году добавлена, чтобы результат было удобно читать.

Поиск жанра это обычное равенство:

```javascript
library.books
    .find({ genre: 'роман' }, { _id: 0 })
    .forEach(printjson);
```

#figure(
  image("screenshots/mongosh.png", width: 60%),
  caption: [Выполнение скрипта и результаты запросов],
)

= Результаты

После запуска в коллекции пять документов.

После 1950 года нашлись три книги: «Мастер и Маргарита» (1967), «Алхимик» (1988) и «Гарри Поттер и философский камень» (1997). Книга «1984» 1949 года и «Преступление и наказание» 1866 года в выборку не попали, условие `$gt` их отсекло.

Жанру «роман» соответствуют две книги: «Мастер и Маргарита» и «Преступление и наказание».

= Вывод

Коллекция в MongoDB это набор документов, у которых может быть разный набор полей, но в этой работе структура у всех книг одинаковая. Запросы выполняются методами `find` с фильтром в виде документа. Условие `year: { $gt: 1950 }` означает «поле больше 1950», а не «равно объекту», потому что имя поля с оператором разбирается отдельно. Проекция `{ _id: 0 }` убирает служебный идентификатор, который MongoDB добавляет автоматически.
