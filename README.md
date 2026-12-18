# App Marketplace Database (Oracle SQL, PL/SQL, APEX)

A relational database for an App Store / Google Play–style marketplace: apps, developers, users, downloads, ratings and reviews. The business rules live inside the database, so bad data is blocked before it is saved.

Database Management Systems II final project, SDU University, Fall 2025.
Team: Merey Abildaeva, Nuraiym Aidaraly, Makhabbat Batyrova.

![ERD](docs/erd.png)

## Highlights

- **Design:** 16 tables normalized to BCNF, with one-to-many links (developers → apps, users → reviews, users → downloads) and many-to-many links (apps ↔ tags, apps ↔ platforms).
- **Data quality in the database:** unique and check constraints (valid email, valid website, join date after birth date, review longer than 5 characters, one review per user per app) and 8 triggers, for example:
  - an app with downloads cannot be deleted;
  - a review without a rating is rejected;
  - a birth date or founding date in the future is rejected;
  - price changes and downloads are logged automatically.
- **PL/SQL:** 3 packages (`app_management_pkg`, `user_pkg`, `review_pkg`) with custom exceptions and audit logging, plus procedures and functions with cursors and records.
- **Analytics:** views for average app rating and helpful votes; reports for top developer by downloads, downloads and unique users per category, user activity levels, and apps by tag.
- **Oracle APEX app:** one page to search, add and delete records in 10 tables. Constraint and trigger errors are turned into clear messages for the user.

## Files

| File | What it holds |
|---|---|
| `sql/01_schema.sql` | tables, views, constraints, data-validation triggers |
| `sql/02_packages_triggers_procedures.sql` | log tables, a collection example, 3 packages, business-rule triggers, report procedures and functions |
| `apex/page_processes_and_queries.sql` | APEX page processes (search, insert, delete with error handling) and the report queries |
| `docs/ERD.pdf` | full entity-relationship diagram |

## How to run

Tested on Oracle Database with Oracle APEX (apex.oracle.com workspace).

1. Run `sql/01_schema.sql` to create the tables, views, constraints and triggers.
2. Run `sql/02_packages_triggers_procedures.sql` to create the log tables, packages, triggers and procedures.
3. Try a report:

```sql
SET SERVEROUTPUT ON;
BEGIN
  pr_top_developer_by_downloads;
  pr_category_download_stats;
END;
/
```

4. For the web app, create an APEX page and paste the processes and region queries from `apex/page_processes_and_queries.sql`.

Note: the `developers` table definition was restored from the ERD in this public version; it was missing from the original course script.
