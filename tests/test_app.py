"""End-to-end test. Reloads sample data first:  python -m unittest tests.test_app"""
import io, re, subprocess, sys, unittest
from app import app

class Workflow(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        subprocess.run([sys.executable, "init_db.py"], check=True)

    def login(self, email):
        c = app.test_client()
        c.get("/login")
        self.post(c, "/login", email=email + "@hcms.test", password="hostel123")
        c.get("/")
        return c

    def post(self, c, url, **data):
        with c.session_transaction() as s:
            data["csrf"] = s["csrf"]
        return c.post(url, data=data, follow_redirects=True)

    def test_workflow(self):
        student, warden, staff = self.login("student1"), self.login("warden1"), self.login("staff1")
        r = self.post(student, "/student/new", category="Electrical", room_no="108",
                      description="Tube light is flickering", image=(io.BytesIO(b""), ""))
        cid = re.search(rb"HCMS-0*(\d+)", r.data).group(1).decode()
        self.post(warden, f"/warden/assign/{cid}", priority="High", staff_id="3")
        self.assertIn(b"You were assigned", staff.get("/notifications").data)
        for status in ("In Progress", "Resolved"):
            self.assertIn(b"Status saved", self.post(staff, f"/staff/update/{cid}", status=status, remarks="ok").data)
        self.assertIn(b"is now Resolved", student.get("/notifications").data)
        self.assertIn(b"Feedback saved", self.post(student, f"/student/feedback/{cid}", rating="5", comments="Good").data)
        self.assertIn(b"reopened", self.post(student, f"/student/reopen/{cid}", reason="Again").data)
        self.assertIn(b"Complaint updated", self.post(warden, f"/warden/assign/{cid}", priority="High", staff_id="3").data)

    def test_pages_and_access(self):
        pages = {"student1": ["/student/", "/student/new", "/complaint/1", "/notifications"],
                 "warden1": ["/warden/", "/warden/people", "/warden/reports", "/warden/reports.csv", "/complaint/1"],
                 "staff1": ["/staff/", "/complaint/1", "/notifications"]}
        for user, urls in pages.items():
            c = self.login(user)
            for url in urls:
                self.assertEqual(c.get(url).status_code, 200, user + url)
        s = self.login("student1")
        self.assertEqual(s.get("/warden/").status_code, 403)
        self.assertEqual(s.get("/complaint/2").status_code, 403)
        self.assertEqual(self.login("staff1").get("/complaint/2").status_code, 403)
        self.assertEqual(s.post("/student/new").status_code, 400)

    def test_people_and_register(self):
        anon = app.test_client()
        anon.get("/register")
        f = dict(name="New", email="new@hcms.test", password="secret1", reg_no="X1", block="A", room_no="1")
        self.assertIn(b"Account created", self.post(anon, "/register", **f).data)
        self.assertIn(b"already registered", self.post(anon, "/register", **f).data)
        w = self.login("warden1")
        r = self.post(w, "/warden/people", action="staff", name="Temp", email="t@hcms.test",
                      password="secret1", specialization="Other")
        uid = re.search(rb't@hcms.test.*?name="user_id" value="(\d+)"', r.data, re.S).group(1).decode()
        for action in ("toggle", "delete"):
            r = self.post(w, "/warden/people", action=action, user_id=uid)
        self.assertNotIn(b"t@hcms.test", r.data)

if __name__ == "__main__":
    unittest.main()
