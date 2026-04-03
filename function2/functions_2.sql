-- ==================================================
-- ФУНКЦИИ (functions.sql)
--
-- Функция = как SELECT, она ВОЗВРАЩАЕТ данные.
-- Вызывается через: SELECT * FROM имя_функции(...);
-- ==================================================


-- -----------------------------------------------
-- ФУНКЦИЯ 1: Поиск по шаблону
-- Ищет совпадения в имени, фамилии или телефоне.
--
-- Пример вызова:
--   SELECT * FROM search_phonebook('Ali');
--   SELECT * FROM search_phonebook('+7700');
-- -----------------------------------------------

CREATE OR REPLACE FUNCTION search_phonebook(pattern TEXT)
RETURNS TABLE(id INT, name VARCHAR, surname VARCHAR, phone VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
        SELECT pb.id, pb.name, pb.surname, pb.phone
        FROM phonebook pb
        WHERE pb.name    ILIKE '%' || pattern || '%'
           OR pb.surname ILIKE '%' || pattern || '%'
           OR pb.phone   ILIKE '%' || pattern || '%';
    -- ILIKE = поиск без учёта регистра (ali = Ali = ALI)
    -- '%' || pattern || '%' = "любой текст + pattern + любой текст"
END;
$$;


-- -----------------------------------------------
-- ФУНКЦИЯ 2: Постраничный вывод (пагинация)
-- lim  = сколько записей показать
-- off  = сколько записей пропустить
--
-- Пример вызова:
--   SELECT * FROM get_page(5, 0);   -- страница 1 (записи 1-5)
--   SELECT * FROM get_page(5, 5);   -- страница 2 (записи 6-10)
--   SELECT * FROM get_page(5, 10);  -- страница 3 (записи 11-15)
-- -----------------------------------------------

CREATE OR REPLACE FUNCTION get_page(lim INT, off INT)
RETURNS TABLE(id INT, name VARCHAR, surname VARCHAR, phone VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
        SELECT pb.id, pb.name, pb.surname, pb.phone
        FROM phonebook pb
        ORDER BY pb.id  -- важно: ORDER BY нужен для стабильного порядка
        LIMIT  lim       -- берём только lim записей
        OFFSET off;      -- пропускаем первые off записей
END;
$$;
