"""Create the database and load sample data. WARNING: this erases the existing hcms database."""
import pymysql
import config

def statements(path):
    delim, buf = ";", []
    for line in open(path, encoding="utf-8"):
        s = line.strip()
        if s.startswith("DELIMITER"):
            delim = s.split()[1]
            continue
        if not s or s.startswith("--"):
            continue
        buf.append(line)
        if s.endswith(delim):
            yield "".join(buf).rstrip()[:-len(delim)]
            buf = []

if __name__ == "__main__":
    args = {k: v for k, v in config.DB.items() if k != "database"}
    db = pymysql.connect(**args)
    with db.cursor() as cur:
        for f in ("database/schema.sql", "database/sample_data.sql"):
            for sql in statements(f):
                cur.execute(sql.replace("hcms;", config.DB["database"] + ";").replace("DATABASE IF EXISTS hcms", "DATABASE IF EXISTS " + config.DB["database"]).replace("DATABASE hcms ", "DATABASE " + config.DB["database"] + " "))
    db.commit()
    print("Database ready. Run: python app.py")
