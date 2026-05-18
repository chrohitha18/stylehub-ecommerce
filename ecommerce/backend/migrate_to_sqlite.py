import sqlite3
import re
import os

def migrate():
    schema_path = os.path.join(os.path.dirname(__file__), '..', '..', 'schema.sql')
    db_path = os.path.join(os.path.dirname(__file__), 'stylehub.db')

    if os.path.exists(db_path):
        os.remove(db_path)

    with open(schema_path, 'r', encoding='utf-8') as f:
        sql = f.read()

    # Clean MySQL specific stuff
    sql = re.sub(r'CREATE DATABASE IF NOT EXISTS \w+;', '', sql)
    sql = re.sub(r'USE \w+;', '', sql)
    sql = re.sub(r'ENGINE=InnoDB.*?;', ';', sql)
    sql = re.sub(r'AUTO_INCREMENT PRIMARY KEY', 'PRIMARY KEY AUTOINCREMENT', sql)
    sql = re.sub(r'INT\s+PRIMARY KEY AUTOINCREMENT', 'INTEGER PRIMARY KEY AUTOINCREMENT', sql)
    sql = re.sub(r'ON UPDATE CURRENT_TIMESTAMP', '', sql)
    sql = re.sub(r'ENUM\([^)]+\)', 'TEXT', sql)
    sql = re.sub(r'JSON', 'TEXT', sql)
    sql = re.sub(r'UNIQUE KEY \w+ \(([^)]+)\)', r'UNIQUE(\1)', sql)
    sql = re.sub(r'KEY \w+ \(([^)]+)\)', '', sql)
    sql = re.sub(r'INSERT IGNORE', 'INSERT OR IGNORE', sql)
    sql = re.sub(r'CREATE OR REPLACE VIEW', 'CREATE VIEW', sql)

    conn = sqlite3.connect(db_path)
    cursor = conn.cursor()
    cursor.execute('PRAGMA foreign_keys = ON;')
    
    statements = sql.split(';')
    for statement in statements:
        stmt = statement.strip()
        if stmt:
            try:
                cursor.execute(stmt)
            except Exception as e:
                print(f"Error executing statement: {e}")
    
    conn.commit()
    conn.close()
    print(f"Database migrated to {db_path}")

if __name__ == '__main__':
    migrate()
