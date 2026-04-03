# connect.py
# Здесь одна функция — подключиться к базе данных

import psycopg2
import function2.config as config   # берём настройки из config.py


def get_connection():
    # Создаём и возвращаем соединение с PostgreSQL
    conn = psycopg2.connect(
        dbname   = config.DB_NAME,
        user     = config.DB_USER,
        password = config.DB_PASSWORD,
        host     = config.DB_HOST,
        port     = config.DB_PORT
    )
    return conn
