import sqlite3, os
path="stylehub.db"
print("exists", os.path.exists(path))
conn=sqlite3.connect(path)
cur=conn.cursor()
cur.execute("SELECT name FROM sqlite_master WHERE type='table' ORDER BY name;")
print("tables", cur.fetchall())
conn.close()
