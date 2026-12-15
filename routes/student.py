import os, uuid
from flask import Blueprint, request, session, redirect, url_for, render_template, flash, current_app
import config
from models import db
from routes.auth import role_required
from routes.common import get_complaint

bp = Blueprint("student", __name__, url_prefix="/student")

@bp.route("/")
@role_required("student")
def dashboard():
    return render_template("student/dashboard.html", rows=db.complaints("v.student_id=%s", (session["user_id"],)))

def save_image(file):
    """Accept only real PNG/JPEG files (checked by their first bytes)."""
    head = file.stream.read(8)
    file.stream.seek(0)
    ext = ".png" if head.startswith(b"\x89PNG") else ".jpg" if head.startswith(b"\xff\xd8\xff") else None
    if not ext:
        raise ValueError("Only PNG or JPG images are allowed.")
    name = uuid.uuid4().hex + ext
    file.save(os.path.join(current_app.static_folder, "uploads", name))
    return name

@bp.route("/new", methods=["GET", "POST"])
@role_required("student")
def new():
    me = db.query("SELECT room_no FROM Students WHERE student_id=%s", (session["user_id"],), one=True)
    if request.method == "POST":
        cat = request.form.get("category")
        text = request.form.get("description", "").strip()
        room = request.form.get("room_no", "").strip()
        image = request.files.get("image")
        try:
            if cat not in config.CATEGORIES or not 10 <= len(text) <= 1000 or not 0 < len(room) <= 10:
                raise ValueError("Choose a category, enter a room number and describe the issue (10+ characters).")
            path = save_image(image) if image and image.filename else None
            cid = db.execute("INSERT INTO Complaints(student_id,category,room_no,description,image) "
                             "VALUES(%s,%s,%s,%s,%s)", (session["user_id"], cat, room, text, path))
            db.commit()
            flash(f"Complaint HCMS-{cid:05d} submitted.", "success")
            return redirect(url_for("common.detail", cid=cid))
        except ValueError as e:
            flash(str(e), "danger")
    return render_template("student/new.html", room=me["room_no"])

@bp.route("/feedback/<int:cid>", methods=["POST"])
@role_required("student")
def feedback(cid):
    c = get_complaint(cid)
    rating = request.form.get("rating", "")
    if c["status"] == "Resolved" and rating in list("12345") and rating:
        db.execute("INSERT INTO Feedback(complaint_id,rating,comments) VALUES(%s,%s,%s) "
                   "ON DUPLICATE KEY UPDATE rating=VALUES(rating), comments=VALUES(comments)",
                   (cid, int(rating), request.form.get("comments", "").strip()[:500]))
        db.commit()
        flash("Feedback saved.", "success")
    else:
        flash("Feedback needs a resolved complaint and a rating from 1 to 5.", "danger")
    return redirect(url_for("common.detail", cid=cid))

@bp.route("/reopen/<int:cid>", methods=["POST"])
@role_required("student")
def reopen(cid):
    c = get_complaint(cid)
    reason = request.form.get("reason", "").strip()[:300]
    if c["status"] == "Resolved" and reason:
        db.execute("SET @actor=%s, @remarks=%s", (session["user_id"], reason))
        db.execute("UPDATE Complaints SET status='Reopened' WHERE complaint_id=%s", (cid,))
        db.commit()
        flash("Complaint reopened. The warden has been notified.", "success")
    else:
        flash("Give a reason. Only resolved complaints can be reopened.", "danger")
    return redirect(url_for("common.detail", cid=cid))
