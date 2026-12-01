-- Практична робота 21. Написання функцій у PostgreSQL

-- Завдання 1. Функція обчислення днів користування
CREATE OR REPLACE FUNCTION book_usage_days(p_copies INTEGER)
RETURNS INTEGER AS $$
BEGIN
    RETURN p_copies * 14;
END;
$$ LANGUAGE plpgsql;

SELECT title, copies_count, book_usage_days(copies_count) AS usage_days
FROM books;


-- Завдання 2. Визначення вікової категорії книги
CREATE OR REPLACE FUNCTION book_age_category(p_year INTEGER)
RETURNS TEXT AS $$
BEGIN
    IF p_year IS NULL THEN
        RETURN 'рік невідомий';
    ELSIF p_year < 1900 THEN
        RETURN 'стара книга';
    ELSIF p_year < 2000 THEN
        RETURN 'книга XX століття';
    ELSE
        RETURN 'сучасна книга';
    END IF;
END;
$$ LANGUAGE plpgsql;

SELECT title, publication_year, book_age_category(publication_year)
FROM books;

SELECT
    book_age_category(1899),
    book_age_category(1900),
    book_age_category(1999),
    book_age_category(2000),
    book_age_category(NULL);


-- Завдання 3. Пошук книг за жанром
CREATE OR REPLACE FUNCTION books_by_genre(p_genre TEXT)
RETURNS TABLE(
    id INTEGER,
    title TEXT,
    author TEXT,
    genre TEXT
) AS $$
BEGIN
    RETURN QUERY
    SELECT b.id, b.title, b.author, b.genre
    FROM books b
    WHERE b.genre = p_genre;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM books_by_genre('роман');


-- Завдання 4. Перевірка COMMIT у функції
CREATE OR REPLACE FUNCTION test_commit()
RETURNS TEXT AS $$
BEGIN
    COMMIT;
    RETURN 'Транзакцію завершено';
END;
$$ LANGUAGE plpgsql;

-- Виклик SELECT test_commit(); спричиняє помилку:
-- ERROR: invalid transaction termination
-- Функція не може самостійно завершити транзакцію через COMMIT.


-- Завдання 5. Використання функції у WHERE
SELECT title, publication_year
FROM books
WHERE book_age_category(publication_year) = 'сучасна книга';


-- Завдання 6. Підрахунок книг за жанрами
-- COUNT(*) повертає BIGINT, тому тип результату має бути BIGINT.
DROP FUNCTION IF EXISTS book_genre_counts();

CREATE FUNCTION book_genre_counts()
RETURNS TABLE(
    genre TEXT,
    total_books BIGINT
) AS $$
BEGIN
    RETURN QUERY
    SELECT b.genre, COUNT(*)
    FROM books b
    GROUP BY b.genre;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM book_genre_counts();

-- Початкова помилка: COUNT(*) повертає BIGINT,
-- а INTEGER у RETURNS TABLE не відповідає цьому типу.
-- Виправлення: приведення COUNT(*) до INTEGER
-- або оголошення total_books як BIGINT.
-- CREATE OR REPLACE не змінює тип результату функції;
-- для цього потрібно спочатку виконати DROP FUNCTION.
