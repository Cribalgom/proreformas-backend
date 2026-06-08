import psycopg2
from psycopg2.extras import RealDictCursor

DB_URL = "postgresql://proreformasdb_user:mgN9O8QDNWCI0gCsduQPaQE9SjTR9WTL@dpg-d8i2t7m47okc73917kvg-a.frankfurt-postgres.render.com/proreformasdb"

def get_db_connection():
    """
    Establece y retorna una conexión a la base de datos PostgreSQL en Render.
    """
    connection = psycopg2.connect(
        DB_URL,
        cursor_factory=RealDictCursor
    )
    return connection
