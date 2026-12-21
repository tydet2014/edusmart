# Project structure

```text
edusmart/
├── app/
│   ├── bootstrap.php
│   ├── Database.php
│   ├── helpers.php
│   ├── Controllers/
│   ├── Middleware/
│   ├── Models/
│   └── Services/
│       ├── AI/
│       ├── Telegram/
│       └── YouTube/
├── database/
│   └── schema.sql
├── docs/
├── lang/
│   ├── en.php
│   ├── am.php
│   └── om.php
├── public/
│   ├── assets/
│   └── index.php
├── storage/
├── tests/
├── .env.example
└── README.md
```

Only `public/` should be exposed by the web server. Keep `.env`, `app/`, `database/`,
and `storage/` outside the public document root.
