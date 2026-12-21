<?php
declare(strict_types=1);
require dirname(__DIR__) . '/app/bootstrap.php';

if (isset($_GET['lang'])) {
    set_locale((string) $_GET['lang']);
    redirect('/');
}
$locale = current_locale();
$translations = require dirname(__DIR__) . "/lang/{$locale}.php";
$levels = [];
try {
    $stmt = Database::connection()->query(
        "SELECT name_{$locale} AS level_name, code FROM academic_levels WHERE is_active = 1 ORDER BY sort_order"
    );
    $levels = $stmt->fetchAll();
} catch (Throwable $exception) {
    // The landing page remains available until the database is configured.
}
?>
<!doctype html>
<html lang="<?= e($locale) ?>">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title><?= e($translations['platform_name']) ?> | Online Learning</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <style>
    :root { --brand: #174b75; --accent: #e3ad28; }
    body { background: #f5f7fb; color: #172334; }
    .navbar, .hero { background: var(--brand); }
    .hero { color: white; border-radius: 0 0 2rem 2rem; }
    .brand-mark { width: 42px; height: 42px; display:inline-grid; place-items:center; border-radius:12px; background:var(--accent); color:#172334; font-weight:800; }
    .level-card { border:0; border-radius:1rem; transition:transform .15s ease; }
    .level-card:hover { transform:translateY(-3px); }
  </style>
</head>
<body>
<nav class="navbar navbar-expand-lg navbar-dark">
  <div class="container">
    <a class="navbar-brand fw-bold d-flex align-items-center gap-2" href="/">
      <span class="brand-mark">E</span> EduSmart
    </a>
    <div class="ms-auto d-flex align-items-center gap-2">
      <span class="text-white small"><?= e($translations['choose_language']) ?></span>
      <a class="btn btn-sm btn-outline-light" href="/?lang=en">EN</a>
      <a class="btn btn-sm btn-outline-light" href="/?lang=am">አማ</a>
      <a class="btn btn-sm btn-outline-light" href="/?lang=om">OR</a>
    </div>
  </div>
</nav>
<header class="hero py-5">
  <div class="container py-4">
    <div class="row align-items-center">
      <div class="col-lg-8">
        <span class="badge text-bg-warning mb-3">Multilingual learning platform</span>
        <h1 class="display-5 fw-bold"><?= e($translations['welcome']) ?></h1>
        <p class="lead"><?= e($translations['tagline']) ?></p>
        <p class="mb-0">Grade 9 · Grade 10 · Grade 11 · Grade 12 · TVET · College · University</p>
      </div>
      <div class="col-lg-4 text-lg-end mt-4 mt-lg-0">
        <div class="bg-white text-dark rounded-4 p-4 shadow">
          <h5 class="fw-bold">One platform. Many learning paths.</h5>
          <p class="small mb-0">Courses, tutors, learning resources, assessments, and AI-assisted academic content.</p>
        </div>
      </div>
    </div>
  </div>
</header>
<main class="container py-5">
  <div class="d-flex justify-content-between align-items-end mb-3">
    <div><h2 class="h3 fw-bold"><?= e($translations['learning_levels']) ?></h2>
    <p class="text-secondary mb-0">Explore learning pathways from secondary school to university.</p></div>
  </div>
  <div class="row g-3">
    <?php foreach ($levels as $level): ?>
      <div class="col-6 col-md-4 col-lg-3">
        <div class="card level-card shadow-sm h-100"><div class="card-body">
          <div class="text-primary fw-bold small"><?= e($level['code']) ?></div>
          <div class="fw-semibold mt-2"><?= e($level['level_name'] ?? '') ?></div>
        </div></div>
      </div>
    <?php endforeach; ?>
    <?php if (!$levels): ?>
      <div class="col-12"><div class="alert alert-info">Connect the database and import database/schema.sql to display the academic levels.</div></div>
    <?php endif; ?>
  </div>
  <section class="mt-5">
    <h2 class="h4 fw-bold">Platform modules</h2>
    <div class="row g-3 mt-1">
      <?php foreach (['Online tutoring','Lecture notes and presentations','Online examinations','AI academic assistant','Telegram and YouTube resources','Student progress and reports'] as $module): ?>
      <div class="col-md-4"><div class="bg-white rounded-4 shadow-sm p-3 h-100"><?= e($module) ?></div></div>
      <?php endforeach; ?>
    </div>
  </section>
</main>
<footer class="py-4 text-center text-secondary small">© <?= date('Y') ?> EduSmart. All rights reserved.</footer>
</body>
</html>
