from flask import Blueprint, request, session, redirect, url_for, render_template, flash
from models import db
from routes.auth import role_required
from routes.common import get_complaint

bp = Blueprint("staff", __name__, url_prefix="/staff")
NEXT = {"Assigned": ["Assigned", "In Progress"], "In Progress": ["In Progress", "Resolved"]}

@bp.route("/")
@role_required("staff")
def dashboard():
    return render_template("staff/dashboard.html", rows=db.complaints("v.staff_id=%s", (session["user_id"],)))

@bp.route("/update/<int:cid>", methods=["POST"])
@role_required("staff")
def update(cid):
    c = get_complaint(cid)   # 403 if not assigned to this staff member
    status, remarks = request.form.get("status"), request.form.get("remarks", "").strip()[:300]
    if status not in NEXT.get(c["status"], []) or not remarks:
        flash("Add remarks and follow the order Assigned, In Progress, Resolved.", "danger")
    else:
        db.execute("SET @actor=%s, @remarks=%s", (session["user_id"], remarks))
        if status == c["status"]:   # remark only: record it without a status change
            db.execute("INSERT INTO Status_History(complaint_id,status,changed_by,remarks) VALUES(%s,%s,%s,%s)",
                       (cid, status, session["user_id"], remarks))
        else:
            db.execute("UPDATE Complaints SET status=%s WHERE complaint_id=%s", (status, cid))
        db.commit()
        flash("Status saved.", "success")
    return redirect(url_for("common.detail", cid=cid))
