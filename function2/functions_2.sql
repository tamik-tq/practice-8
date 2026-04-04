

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
    
END;
$$;




CREATE OR REPLACE FUNCTION get_page(lim INT, off INT)
RETURNS TABLE(id INT, name VARCHAR, surname VARCHAR, phone VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
        SELECT pb.id, pb.name, pb.surname, pb.phone
        FROM phonebook pb
        ORDER BY pb.id  
        LIMIT  lim       
        OFFSET off;      
END;
$$;
