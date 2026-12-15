from functools import wraps
import pymysql
from flask import Blueprint, request, session, redirect, url_for, render_template, flash, abort
from werkzeug.security import generate_password_hash, check_password_hash
from models import db

bp = Blueprint("auth", __name__)

def role_required(*roles):
    """Allow only logged-in, active users with one of the given roles."""
    def wrap(view):
        @wraps(view)
        def inner(*a, **kw):
            if "user_id" not in session:
                return redirect(url_for("auth.login"))
            user = db.query("SELECT is_active FROM Users WHERE user_id=%s", (session["user_id"],), one=True)
            if not user or not user["is_active"]:
                session.clear()
                return redirect(url_for("auth.login"))
            if session["role"] not in roles:
                abort(403)
            return view(*a, **kw)
        return inner
    return wrap

def create_user(form, role):
    """Insert into Users plus the role table in ONE transaction. Returns an error or None."""
    f = {k: v.strip() for k, v in form.items()}
    need = ["name", "email", "password"] + {"student": ["reg_no", "block", "room_no"],
                                            "staff": ["specialization"]}[role]
    if not all(f.get(k) for k in need) or "@" not in f["email"] or len(f["password"]) < 6:
        return "Fill all fields, with a valid email and a password of 6+ characters."
    try:
        uid = db.execute("INSERT INTO Users(name,email,password_hash,role,phone) VALUES(%s,%s,%s,%s,%s)",
                         (f["name"], f["email"].lower(), generate_password_hash(f["password"]),
                          role, f.get("phone") or None))
        if role == "student":
            db.execute("INSERT INTO Students VALUES(%s,%s,%s,%s)", (uid, f["reg_no"], f["block"], f["room_no"]))
        else:
            db.execute("INSERT INTO Maintenance_Staff VALUES(%s,%s)", (uid, f["specialization"]))
        db.commit()
    except pymysql.IntegrityError:
        db.conn().rollback()
        return "That email or registration number is already registered."
    except pymysql.DataError:
        db.conn().rollback()
        return "One of the values is too long."

@bp.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        u = db.query("SELECT * FROM Users WHERE email=%s", (request.form.get("email", "").strip().lower(),), one=True)
        if u and u["is_active"] and check_password_hash(u["password_hash"], request.form.get("password", "")):
            session.clear()
            session.update(user_id=u["user_id"], role=u["role"], name=u["name"])
            return redirect(url_for("home"))
        flash("Wrong email or password, or the account is disabled.", "danger")
    return render_template("login.html")

@bp.route("/register", methods=["GET", "POST"])
def register():
    if request.method == "POST":
        error = create_user(request.form, "student")
        if not error:
            flash("Account created. Please log in.", "success")
            return redirect(url_for("auth.login"))
        flash(error, "danger")
    return render_template("register.html")

@bp.route("/logout", methods=["POST"])
def logout():
    session.clear()
    return redirect(url_for("auth.login"))
