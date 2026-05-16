import sqlite3
import os
from dotenv import load_dotenv

load_dotenv()

DB_PATH = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'stylehub.db')

def get_connection():
    """Create and return a SQLite database connection."""
    try:
        conn = sqlite3.connect(DB_PATH)
        conn.row_factory = sqlite3.Row # This makes it return dictionary-like objects
        return conn
    except Exception as e:
        print(f"Database connection error: {e}")
        raise e

def execute_query(query, params=None, fetch=False, fetch_one=False):
    """
    Execute a SQL query safely.
    Returns rows if fetch=True, last row id if INSERT, else None.
    """
    connection = get_connection()
    cursor = connection.cursor()
    try:
        # SQLite uses ? instead of %s for placeholders. 
        # Most of the code probably uses %s if it was written for MySQL.
        # Let's auto-convert %s to ? in the query.
        query = query.replace('%s', '?')
        
        cursor.execute(query, params or ())
        
        if fetch:
            result = cursor.fetchall()
            return [dict(row) for row in result]
        elif fetch_one:
            result = cursor.fetchone()
            return dict(result) if result else None
        else:
            connection.commit()
            return cursor.lastrowid
    except Exception as e:
        connection.rollback()
        raise e
    finally:
        cursor.close()
        connection.close()
