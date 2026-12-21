# Deployment checklist

1. Provision PHP 8.2+, MySQL 8+ and HTTPS hosting.
2. Point the virtual-host document root to this repository's `public/` folder.
3. Create a dedicated database/user and import `database/schema.sql`.
4. Create `.env` from `.env.example`; store credentials only on the server.
5. Verify `public/.htaccess` rewrite rules for Apache; configure equivalent routing for Nginx if used.
6. Register a trusted first account, then promote it to `super_admin` using a secure database administration session.
7. Activate staff accounts and assign least-privilege roles.
8. Test login, logout, enrollment, lesson visibility, exam submission, assignment submission and tutoring booking.
9. Configure backups, monitoring, mail delivery and incident response before inviting real learners.

Do not expose the project root as the web document root. Only `public/` should be web-accessible.

## First administrator bootstrap
Use the CLI script in `bin/create-admin.php` after importing the schema. Set `EDUSMART_ADMIN_EMAIL`, `EDUSMART_ADMIN_NAME` and a unique `EDUSMART_ADMIN_PASSWORD` in the shell environment, run `php bin/create-admin.php`, then unset the password variable. Do not create a default administrator password.
