

CREATE OR REPLACE PROCEDURE upsert_user(
    p_name    VARCHAR,
    p_surname VARCHAR,
    p_phone   VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
   
    IF EXISTS (
        SELECT 1 FROM phonebook
        WHERE name = p_name AND surname = p_surname
    ) THEN
        
        UPDATE phonebook
        SET phone = p_phone
        WHERE name = p_name AND surname = p_surname;

        RAISE NOTICE 'Обновлён телефон для % %', p_name, p_surname;
    ELSE
        
        INSERT INTO phonebook (name, surname, phone)
        VALUES (p_name, p_surname, p_phone);

        RAISE NOTICE 'Добавлен новый пользователь: % %', p_name, p_surname;
    END IF;
END;
$$;




CREATE OR REPLACE PROCEDURE insert_many(
    p_names  TEXT[],
    p_phones TEXT[]
)
LANGUAGE plpgsql
AS $$
DECLARE
    i       INT;      
    v_name  TEXT;     
    v_phone TEXT;     
BEGIN
    
    DROP TABLE IF EXISTS invalid_users;
    CREATE TEMP TABLE invalid_users (
        name   TEXT,
        phone  TEXT,
        reason TEXT   
    );

    
    FOR i IN 1 .. array_length(p_names, 1) LOOP
        v_name  := p_names[i];
        v_phone := p_phones[i];

        
        IF v_phone !~ '^\+[0-9]{7,15}$' THEN
            
            INSERT INTO invalid_users VALUES (v_name, v_phone, 'Неверный формат телефона');
            CONTINUE;  
        END IF;

        
        INSERT INTO phonebook (name, phone)
        VALUES (v_name, v_phone);
    END LOOP;
END;
$$;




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
