import sqlite3
conn = sqlite3.connect('db.sqlite3')
c = conn.cursor()
c.execute("""
  SELECT u.id, u.username, u.email, u.role, u.first_name, u.last_name, u.firm_id, f.name
  FROM accounts_user u
  LEFT JOIN firms_firm f ON u.firm_id = f.id
  ORDER BY u.firm_id, u.role
""")
users = c.fetchall()
print(f"=== {len(users)} USERS ===")
for u in users:
    print(f"  [{u[0]}] {u[1]} ({u[2]}) - {u[3]} - {u[4]} {u[5]} - Firm: {u[6]} {u[7] or 'None'}")
conn.close()
