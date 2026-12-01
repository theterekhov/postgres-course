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
    {
        title: '1984',
        author: 'Джордж Оруэлл',
        year: 1949,
        genre: 'антиутопия',
        pages: 328
    },
    {
        title: 'Мастер и Маргарита',
        author: 'Михаил Булгаков',
        year: 1967,
        genre: 'роман',
        pages: 480
    },
    {
        title: 'Преступление и наказание',
        author: 'Фёдор Достоевский',
        year: 1866,
        genre: 'роман',
        pages: 672
    },
    {
        title: 'Алхимик',
        author: 'Пауло Коэльо',
        year: 1988,
        genre: 'философская притча',
        pages: 208
    }
]);

print('Книг в коллекции: ' + library.books.countDocuments());

print('\nКниги, опубликованные после 1950 года:');
library.books.find({ year: { $gt: 1950 } }, { _id: 0 }).sort({ year: 1 }).forEach(printjson);

print('Книги жанра роман:');
library.books.find({ genre: 'роман' }, { _id: 0 }).forEach(printjson);
