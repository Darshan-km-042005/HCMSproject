import secrets
import pymysql
from flask import Flask, abort, request, session, redirect, url_for, render_template, flash
import config
from models import db
from routes import auth, student, warden, staff, common

app = Flask(__name__)
app.config.update(SECRET_KEY=config.SECRET_KEY, MAX_CONTENT_LENGTH=2 * 1024 * 1024)
app.teardown_appcontext(db.close)
for module in (auth, common, student, warden, staff):
    app.register_blueprint(module.bp)

@app.before_request
def csrf_protect():
    session.setdefault("csrf", secrets.token_hex(16))
    if request.method == "POST" and request.form.get("csrf") != session["csrf"]:
        abort(400, "Invalid form token. Reload the page and try again.")

@app.context_processor
def layout_data():
    unread = 0
    if "user_id" in session:
        unread = db.query("SELECT COUNT(*) n FROM Notifications WHERE user_id=%s AND is_read=0",
                          (session["user_id"],), one=True)["n"]
    return dict(unread=unread, config_=config)

@app.route("/")
def home():
    role = session.get("role")
    return redirect(url_for(f"{role}.dashboard" if role else "auth.login"))

@app.errorhandler(400)
@app.errorhandler(403)
@app.errorhandler(404)
@app.errorhandler(413)
def error_page(e):
    return render_template("error.html", error=e), e.code

@app.errorhandler(pymysql.MySQLError)
def database_error(e):
    app.logger.error("Database error: %s", e)
    return "Database error. Check that MySQL is running and config.py is correct.", 500

if __name__ == "__main__":
    app.run(debug=False)
