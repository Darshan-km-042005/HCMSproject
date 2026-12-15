import csv, io
from flask import Blueprint, request, session, redirect, url_for, render_template, flash, Response
import config
from models import db
from routes.auth import role_required, create_user
from routes.common import get_complaint

bp = Blueprint("warden", __name__, url_prefix="/warden")

def alert_overdue():
    """Notify every warden once per overdue complaint (runs when the dashboard opens)."""
    db.execute("""INSERT INTO Notifications(user_id,complaint_id,message)
        SELECT w.warden_id, c.complaint_id, CONCAT('Overdue: HCMS-', LPAD(c.complaint_id,5,'0'))
        FROM Complaints c CROSS JOIN Wardens w
        WHERE c.status<>'Resolved' AND TIMESTAMPDIFF(HOUR,c.created_at,NOW())>=%s
        AND NOT EXISTS (SELECT 1 FROM Notifications n WHERE n.user_id=w.warden_id
            AND n.complaint_id=c.complaint_id AND n.message LIKE 'Overdue:%%')""", (config.OVERDUE_HOURS,))
    db.commit()

@bp.route("/")
@role_required("warden")
def dashboard():
    alert_overdue()
    return render_template("warden/dashboard.html", rows=db.complaints())

@bp.route("/assign/<int:cid>", methods=["POST"])
@role_required("warden")
def assign(cid):
    c = get_complaint(cid)
    priority, staff_id = request.form.get("priority"), request.form.get("staff_id", "")
    ok = db.query("SELECT 1 FROM Users WHERE user_id=%s AND role='staff' AND is_active=1", (staff_id,), one=True)
    if c["status"] == "Resolved" or priority not in config.PRIORITIES or (staff_id and not ok):
        flash("Choose a valid priority and staff member for an open complaint.", "danger")
    else:
        db.execute("UPDATE Complaints SET priority=%s WHERE complaint_id=%s", (priority, cid))
        if staff_id and (int(staff_id) != c["staff_id"] or c["status"] == "Reopened"):
            db.execute("CALL sp_assign_complaint(%s,%s,%s)", (cid, staff_id, session["user_id"]))
        db.commit()
        flash("Complaint updated.", "success")
    return redirect(url_for("common.detail", cid=cid))

@bp.route("/people", methods=["GET", "POST"])
@role_required("warden")
def people():
    if request.method == "POST":
        action, uid = request.form.get("action"), request.form.get("user_id")
        if action in ("student", "staff"):
            error = create_user(request.form, action)
            flash(error or "Account added.", "danger" if error else "success")
        elif action == "update" and request.form.get("name", "").strip():
            db.execute("UPDATE Users SET name=%s, phone=%s WHERE user_id=%s AND role<>'warden'",
                       (request.form["name"].strip()[:80], request.form.get("phone", "")[:15] or None, uid))
        elif action == "toggle":
            db.execute("UPDATE Users SET is_active=1-is_active WHERE user_id=%s AND role<>'warden'", (uid,))
        elif action == "delete":
            # Only accounts with no complaint/assignment history can be removed (FK RESTRICT)
            try:
                db.execute("DELETE FROM Users WHERE user_id=%s AND role<>'warden'", (uid,))
            except Exception:
                flash("This account has records. Disable it instead.", "danger")
        db.commit()
        return redirect(url_for("warden.people"))
    users = db.query("""SELECT u.*, COALESCE(CONCAT(s.reg_no,', ',s.hostel_block,'-',s.room_no), m.specialization) info
        FROM Users u LEFT JOIN Students s ON s.student_id=u.user_id
        LEFT JOIN Maintenance_Staff m ON m.staff_id=u.user_id
        WHERE u.role<>'warden' ORDER BY u.role, u.name""")
    return render_template("warden/people.html", users=users)

REPORTS = {
    "By status": "SELECT status, COUNT(*) total FROM Complaints GROUP BY status",
    "By category": "SELECT category, COUNT(*) total FROM Complaints GROUP BY category ORDER BY total DESC",
    "Staff performance": """SELECT u.name, COUNT(c.complaint_id) assigned,
        COALESCE(SUM(c.status='Resolved'),0) resolved, ROUND(AVG(f.rating),1) avg_rating
        FROM Maintenance_Staff m JOIN Users u ON u.user_id=m.staff_id
        LEFT JOIN v_complaints c ON c.staff_id=m.staff_id
        LEFT JOIN Feedback f ON f.complaint_id=c.complaint_id GROUP BY m.staff_id, u.name""",
}

@bp.route("/reports")
@role_required("warden")
def reports():
    return render_template("warden/reports.html", reports={k: db.query(v) for k, v in REPORTS.items()})

@bp.route("/reports.csv")
@role_required("warden")
def export():
    out = io.StringIO()
    w = csv.writer(out)
    cols = ["code", "student", "category", "room_no", "priority", "status", "staff", "created_at", "resolved_at", "description"]
    w.writerow(cols)
    for r in db.complaints():
        # prefix formula characters so spreadsheets do not execute them
        w.writerow([f"'{r[k]}" if str(r[k]).startswith(("=", "+", "-", "@")) else r[k] for k in cols])
    return Response(out.getvalue(), mimetype="text/csv",
                    headers={"Content-Disposition": "attachment; filename=complaints.csv"})
