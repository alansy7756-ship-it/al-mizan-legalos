import sqlite3
conn = sqlite3.connect('db.sqlite3')
c = conn.cursor()
# Assign some users to firm 25 (نزار الإنسي)
users = [6, 7]  # ahmed_nizar (trainee), sara_nizar (engineer)
for uid in users:
    c.execute("UPDATE accounts_user SET firm_id=25 WHERE id=? AND firm_id IS NULL", (uid,))
    print(f"Updated user {uid}: {c.rowcount} rows")
conn.commit()
# Verify
c.execute("SELECT id, username, email, role, firm_id FROM accounts_user WHERE firm_id=25")
for row in c.fetchall():
    print(f"  Firm 25: [{row[0]}] {row[1]} ({row[2]}) - {row[3]}")
conn.close()
