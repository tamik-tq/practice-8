-- ==================================================
-- ПРОЦЕДУРЫ (procedures.sql)
--
-- Процедура = выполняет действие (INSERT, UPDATE, DELETE).
-- Она НЕ возвращает данные напрямую.
-- Вызывается через: CALL имя_процедуры(...);
-- ==================================================


-- -----------------------------------------------
-- ПРОЦЕДУРА 1: Добавить пользователя
-- Если уже существует — обновить телефон.
--
-- Пример вызова:
--   CALL upsert_user('Aibek', 'Nurlan', '+77001112233');
--   CALL upsert_user('Aibek', 'Nurlan', '+77009999999'); -- обновит номер
-- -----------------------------------------------

CREATE OR REPLACE PROCEDURE upsert_user(
    p_name    VARCHAR,
    p_surname VARCHAR,
    p_phone   VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Проверяем: есть ли уже такой пользователь?
    IF EXISTS (
        SELECT 1 FROM phonebook
        WHERE name = p_name AND surname = p_surname
    ) THEN
        -- Пользователь есть → обновляем телефон
        UPDATE phonebook
        SET phone = p_phone
        WHERE name = p_name AND surname = p_surname;

        RAISE NOTICE 'Обновлён телефон для % %', p_name, p_surname;
    ELSE
        -- Пользователя нет → добавляем нового
        INSERT INTO phonebook (name, surname, phone)
        VALUES (p_name, p_surname, p_phone);

        RAISE NOTICE 'Добавлен новый пользователь: % %', p_name, p_surname;
    END IF;
END;
$$;


-- -----------------------------------------------
-- ПРОЦЕДУРА 2: Добавить сразу много пользователей
-- Проверяет телефон: должен начинаться с + и содержать цифры.
-- Неверные данные сохраняются в таблицу invalid_users.
--
-- Пример вызова:
--   CALL insert_many(
--       ARRAY['Aibek', 'Dana', 'Bad'],
--       ARRAY['+77001112233', '+77771234567', '12345']
--   );
--   SELECT * FROM invalid_users; -- посмотреть ошибки
-- -----------------------------------------------

CREATE OR REPLACE PROCEDURE insert_many(
    p_names  TEXT[],
    p_phones TEXT[]
)
LANGUAGE plpgsql
AS $$
DECLARE
    i       INT;      -- счётчик цикла
    v_name  TEXT;     -- имя текущего пользователя
    v_phone TEXT;     -- телефон текущего пользователя
BEGIN
    -- Создаём временную таблицу для неверных записей
    -- (DROP IF EXISTS — чтобы не было ошибки при повторном вызове)
    DROP TABLE IF EXISTS invalid_users;
    CREATE TEMP TABLE invalid_users (
        name   TEXT,
        phone  TEXT,
        reason TEXT   -- причина ошибки
    );

    -- Проходим по каждому элементу массива
    FOR i IN 1 .. array_length(p_names, 1) LOOP
        v_name  := p_names[i];
        v_phone := p_phones[i];

        -- Проверка телефона: должен начинаться с + и содержать 7-15 цифр
        IF v_phone !~ '^\+[0-9]{7,15}$' THEN
            -- Телефон неверный → записываем в invalid_users и пропускаем
            INSERT INTO invalid_users VALUES (v_name, v_phone, 'Неверный формат телефона');
            CONTINUE;  -- переходим к следующему элементу
        END IF;

        -- Телефон верный → добавляем в phonebook
        INSERT INTO phonebook (name, phone)
        VALUES (v_name, v_phone);
    END LOOP;
END;
$$;


-- -----------------------------------------------
-- ПРОЦЕДУРА 3: Удалить пользователя по имени или телефону
--
-- Примеры вызова:
--   CALL delete_user('Aibek', NULL);           -- удалить по имени
--   CALL delete_user(NULL, '+77001112233');     -- удалить по телефону
--   CALL delete_user('Dana', '+77771234567');   -- удалить по обоим
-- -----------------------------------------------

CREATE OR REPLACE PROCEDURE delete_user(
    p_name  VARCHAR,
    p_phone VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
    DELETE FROM phonebook
    WHERE (p_name  IS NOT NULL AND name  = p_name)
       OR (p_phone IS NOT NULL AND phone = p_phone);

    RAISE NOTICE 'Удаление выполнено';
END;
$$;
