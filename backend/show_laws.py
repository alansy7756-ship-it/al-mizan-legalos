import sqlite3
conn = sqlite3.connect('db.sqlite3')
c = conn.cursor()
c.execute("SELECT id, title, law_number, year, category FROM laws_law ORDER BY id")
laws = c.fetchall()
print(f"=== {len(laws)} LAWS ===")
for l in laws:
    c.execute("SELECT count(*) FROM laws_article WHERE law_id=?", (l[0],))
    count = c.fetchone()[0]
    print(f"  [{l[0]}] #{l[2]} ({l[3]}) - {l[1]} ({l[4]}) - {count} articles")
print()
c.execute("SELECT count(*) FROM laws_article")
print(f"Total articles: {c.fetchone()[0]}")
conn.close()
