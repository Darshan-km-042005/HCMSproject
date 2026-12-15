"""Small database helper. All queries are parameterised (no SQL injection)."""
import pymysql
from flask import g
import config

def conn():
    if "db" not in g:
        g.db = pymysql.connect(**config.DB, cursorclass=pymysql.cursors.DictCursor)
    return g.db

def query(sql, args=(), one=False):
    with conn().cursor() as cur:
        cur.execute(sql, args)
        rows = cur.fetchall()
    return (rows[0] if rows else None) if one else rows

def execute(sql, args=()):
    """Run a write inside the current transaction; call commit() afterwards."""
    with conn().cursor() as cur:
        cur.execute(sql, args)
        return cur.lastrowid

def commit():
    conn().commit()

def close(_=None):
    db = g.pop("db", None)
    if db:
        db.close()   # uncommitted work is rolled back

def complaints(where="1=1", args=()):
    """Complaints from the view, with an overdue flag."""
    return query("SELECT v.*, (v.status<>'Resolved' AND v.age_hours>=%s) AS overdue "
                 f"FROM v_complaints v WHERE {where} ORDER BY overdue DESC, v.complaint_id DESC",
                 (config.OVERDUE_HOURS, *args))
