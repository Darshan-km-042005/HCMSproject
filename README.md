# Hostel Complaint Management System (HCMS)
Flask + MySQL + Bootstrap 5 (Bootstrap loads from a CDN, so keep internet on).

## Run on Windows 11 with VS Code
1. Install Python 3.10+ (tick "Add to PATH") and MySQL Server 8.0.16+. Note your root password.
2. Unzip, open the `HCMS` folder in VS Code, open a PowerShell terminal.
3. Install packages:

       python -m venv venv
       .\venv\Scripts\python -m pip install -r requirements.txt

4. Enter your MySQL password (repeat in every new terminal), or edit `config.py`:

       $env:DB_PASSWORD="your_password"

5. Create the database with tables, triggers, procedure and sample data (erases any old `hcms` database):

       .\venv\Scripts\python init_db.py

6. Start: `.\venv\Scripts\python app.py`, then open http://127.0.0.1:5000

## Demo logins (password `hostel123`)
| Role | Email |
|---|---|
| Student | student1@hcms.test ... student10@hcms.test |
| Warden | warden1@hcms.test, warden2@hcms.test |
| Staff | staff1@hcms.test ... staff5@hcms.test |

## Tests (reloads the sample data)
    .\venv\Scripts\python -m unittest tests.test_app

## Docker (optional)
    docker compose up --build
Wait for the database to start, then open http://localhost:5000

## Settings
`OVERDUE_HOURS` (default 48) and `SECRET_KEY` can be set as environment variables. Change the secret key and demo passwords before any real use.

## Folders
`routes/` pages per role, `models/` database helper, `templates/` HTML, `static/` CSS and JS, `database/` SQL, `documentation/` report material.
