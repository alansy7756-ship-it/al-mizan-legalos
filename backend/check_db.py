import sqlite3
conn = sqlite3.connect('db.sqlite3')
c = conn.cursor()
c.execute("SELECT name FROM sqlite_master WHERE type='table' ORDER BY name")
tables = [r[0] for r in c.fetchall()]
for t in tables:
    try:
        cnt = c.execute('SELECT count(*) FROM "' + t + '"').fetchone()[0]
        if cnt > 0:
            cols = [d[0] for d in c.execute('SELECT * FROM "' + t + '" LIMIT 1').description]
            print(f'{t}: {cnt} rows, columns={cols}')
    except:
        pass
conn.close()
