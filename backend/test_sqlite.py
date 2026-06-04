import sqlite3
import shutil
import os

db_path = os.path.join('.tmp', 'data.db')
copy_path = os.path.join('.tmp', 'data_copy.db')

try:
    shutil.copyfile(db_path, copy_path)
    print("Copied database successfully.")
    conn = sqlite3.connect(copy_path)
    cursor = conn.cursor()

    cursor.execute("SELECT name FROM sqlite_master WHERE type='table';")
    tables = [t[0] for t in cursor.fetchall()]
    print("Tables:", tables)

    # up_users
    cursor.execute("SELECT id, username, email, user_role FROM up_users")
    print("Users:", cursor.fetchall())

    # docteurs
    if 'docteurs' in tables:
        cursor.execute("SELECT id, nom, user_id FROM docteurs")
        print("Doctors:", cursor.fetchall())

    # patients
    if 'patients' in tables:
        cursor.execute("SELECT id, nom, user_id FROM patients")
        print("Patients:", cursor.fetchall())

    conn.close()
    os.remove(copy_path)
except Exception as e:
    print("Error:", e)
