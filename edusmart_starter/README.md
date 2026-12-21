# EduSmart Starter

AI-powered multilingual online learning and examination platform.

## Stack
- PHP 8.2+
- MySQL 8+
- Bootstrap 5 (CDN in starter page)
- PDO with prepared statements
- English (`en`), Amharic (`am`), Afaan Oromo (`om`)

## Setup
1. Create a MySQL database and import `database/schema.sql`.
2. Copy `.env.example` to `.env` and set database credentials.
3. Configure your web server document root to the `public/` directory.
4. Ensure `storage/` is writable by the PHP process, but keep it outside the public document root.
5. Visit `/` and use the setup process described below.

## Important
This is the secure project foundation and database baseline, not a finished production LMS.
Before public launch, configure HTTPS, backups, SMTP, rate limiting, server-side validation,
file upload scanning/limits, monitoring, and an AI provider key stored only on the server.
Do not commit `.env` to source control.

## Initial administrator
Create the first administrator through a one-time deployment CLI command after the
authentication module is completed. Do not use a hard-coded default password.
