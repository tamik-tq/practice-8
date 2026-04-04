
import psycopg2
import function2.config as config  


def get_connection():
   
    conn = psycopg2.connect(
        dbname   = config.DB_NAME,
        user     = config.DB_USER,
        password = config.DB_PASSWORD,
        host     = config.DB_HOST,
        port     = config.DB_PORT
    )
    return conn
