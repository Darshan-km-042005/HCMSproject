import os
DB = dict(host=os.getenv("DB_HOST", "127.0.0.1"), port=int(os.getenv("DB_PORT", 3306)),
          user=os.getenv("DB_USER", "root"), password=os.getenv("DB_PASSWORD", "root"),
          database=os.getenv("DB_NAME", "hcms"))
SECRET_KEY = os.getenv("SECRET_KEY", "change-this-secret-key")
OVERDUE_HOURS = int(os.getenv("OVERDUE_HOURS", 48))   # overdue threshold
CATEGORIES = ["Electrical", "Plumbing", "Carpentry", "Cleaning", "Internet", "Other"]
PRIORITIES = ["Low", "Medium", "High", "Critical"]
STATUSES = ["Pending", "Assigned", "In Progress", "Resolved", "Reopened"]
