

from function2.connect import get_connection



def search(pattern):
    conn = get_connection()
    cur = conn.cursor()

    
    cur.execute("SELECT * FROM search_phonebook(%s);", (pattern,))
    rows = cur.fetchall()  

    print(f"\nРезультаты поиска по '{pattern}':")
    if rows:
        for row in rows:
            print(row)
    else:
        print("Ничего не найдено.")

    cur.close()
    conn.close()



def upsert(name, surname, phone):
    conn = get_connection()
    cur = conn.cursor()

    
    cur.execute("CALL upsert_user(%s, %s, %s);", (name, surname, phone))
    conn.commit()  

    print(f"Готово: {name} {surname} — {phone}")

    cur.close()
    conn.close()



def insert_many(names, phones):
    conn = get_connection()
    cur = conn.cursor()

    
    cur.execute("CALL insert_many(%s, %s);", (names, phones))
    conn.commit()

    
    cur.execute("SELECT * FROM invalid_users;")
    bad_rows = cur.fetchall()

    if bad_rows:
        print("\nНеверные записи (не добавлены):")
        for row in bad_rows:
            print(row)
    else:
        print("Все записи добавлены успешно!")

    cur.close()
    conn.close()



def show_page(limit, offset):
    conn = get_connection()
    cur = conn.cursor()

    
    cur.execute("SELECT * FROM get_page(%s, %s);", (limit, offset))
    rows = cur.fetchall()

    print(f"\nСтраница (limit={limit}, offset={offset}):")
    if rows:
        for row in rows:
            print(row)
    else:
        print("Записей нет.")

    cur.close()
    conn.close()



def delete(name=None, phone=None):
    conn = get_connection()
    cur = conn.cursor()

    
    cur.execute("CALL delete_user(%s, %s);", (name, phone))
    conn.commit()

    print(f"Удалено: имя={name}, телефон={phone}")

    cur.close()
    conn.close()



if __name__ == "__main__":

    print("=== Добавляем пользователей ===")
    upsert("Aibek",  "Nurlan", "+77001112233")
    upsert("Dana",   "Bekova", "+77771234567")
    upsert("Yerlan", "Askar",  "+77089876543")

    print("\n=== Обновляем телефон (Aibek уже есть) ===")
    upsert("Aibek", "Nurlan", "+77009999999")

    print("\n=== Добавляем много сразу (один с неверным телефоном) ===")
    insert_many(
        names  = ["Madina", "Nurzhan", "BadGuy"],
        phones = ["+77011111111", "+77022222222", "12345"]
    )

    print("\n=== Поиск по 'ai' ===")
    search("ai")

    print("\n=== Страница 1 (первые 3 записи) ===")
    show_page(limit=3, offset=0)

    print("\n=== Страница 2 (следующие 3 записи) ===")
    show_page(limit=3, offset=3)

    print("\n=== Удаляем Madina ===")
    delete(name="Madina")

    print("\n=== Проверяем после удаления ===")
    show_page(limit=10, offset=0)
