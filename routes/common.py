"""Pages shared by all roles: complaint details and notifications."""
from flask import Blueprint, session, render_template, redirect, url_for, abort
from models import db
from routes.auth import role_required

bp = Blueprint("common", __name__)
ALL = ("student", "warden", "staff")

def get_complaint(cid):
    """Return a complaint only if the logged-in user is allowed to see it."""
    rows = db.complaints("v.complaint_id=%s", (cid,))
    if not rows:
        abort(404)
    c, role = rows[0], session["role"]
    if (role == "student" and c["student_id"] != session["user_id"]) or \
       (role == "staff" and c["staff_id"] != session["user_id"]):
        abort(403)
    return c

@bp.route("/complaint/<int:cid>")
@role_required(*ALL)
def detail(cid):
    c = get_complaint(cid)
    history = db.query("SELECT h.*, u.name FROM Status_History h JOIN Users u ON u.user_id=h.changed_by "
                       "WHERE complaint_id=%s ORDER BY history_id", (cid,))
    feedback = db.query("SELECT * FROM Feedback WHERE complaint_id=%s", (cid,), one=True)
    staff = db.query("SELECT u.user_id,u.name,m.specialization FROM Maintenance_Staff m "
                     "JOIN Users u ON u.user_id=m.staff_id WHERE u.is_active=1 ORDER BY u.name")
    return render_template("detail.html", c=c, history=history, feedback=feedback, staff=staff)

@bp.route("/notifications")
@role_required(*ALL)
def notifications():
    rows = db.query("SELECT * FROM Notifications WHERE user_id=%s ORDER BY notification_id DESC", (session["user_id"],))
    return render_template("notifications.html", rows=rows)

@bp.route("/notifications/read", methods=["POST"])
@role_required(*ALL)
def mark_read():
    db.execute("UPDATE Notifications SET is_read=1 WHERE user_id=%s", (session["user_id"],))
    db.commit()
    return redirect(url_for("common.notifications"))
