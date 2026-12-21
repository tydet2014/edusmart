# EduSmart

EduSmart is a multilingual learning-management and assessment platform starter for English, Amharic and Afaan Oromoo. It uses PHP 8.2+, MySQL 8+ and Bootstrap 5.

## Included MVP capabilities

- Password-hash based accounts, role-based access, account activation and login throttling
- Student, teacher, tutor and administrator workspaces
- Course publishing, enrolment and multilingual lessons
- Exam authoring, multiple-choice questions and automatic scoring
- Assignment publishing and text submissions
- Tutoring session scheduling and learner booking
- Optional AI content generation through a server-configured OpenAI-compatible endpoint
- Audit trail, CSRF protection, secure session cookies, PDO prepared statements and output escaping

## Requirements

- PHP 8.2+ with PDO MySQL; cURL is required only for AI requests
- MySQL 8+
- Apache with mod_rewrite, or equivalent routing configuration

## Deployment

1. Create a MySQL database and a dedicated database user with access only to that database.
2. Import `database/schema.sql`.
3. Copy `.env.example` to `.env` on the server and set the real database credentials. Never commit `.env`.
4. Configure the web server document root to this repository's `public/` directory. Keep `app/`, `database/`, `.env` and `storage/` outside the public web root.
5. Use HTTPS and set `APP_ENV=production`.
6. Create the first administrator from a secure server CLI using `bin/create-admin.php` and the environment variables documented in `docs/DEPLOYMENT.md`.
7. Test registration, approval, login, enrollment, lessons, exam submission, assignments and tutoring with separate test accounts.

See [deployment checklist](docs/DEPLOYMENT.md) for details.

## AI configuration

Set `AI_API_KEY`, `AI_API_URL` and optionally `AI_MODEL` in the server-side `.env`. The endpoint must accept an OpenAI-compatible chat-completions request. Never expose provider keys in browser code or source control. Review generated material before sharing it with learners.

## Production readiness

This is an MVP foundation, not a fully audited enterprise LMS. Before real learners use it, complete security and authorization testing, backups, monitoring, SMTP/email verification, password reset, privacy and retention policies, accessibility review and institution-specific legal review. Payment processing, live video infrastructure, advanced assessment types, file-upload scanning and comprehensive automated tests are not included.

## License

MIT. See [LICENSE](LICENSE).
