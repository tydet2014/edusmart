CREATE DATABASE IF NOT EXISTS edusmart
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE edusmart;

CREATE TABLE roles (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(60) NOT NULL UNIQUE,
  description VARCHAR(255) NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE users (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  role_id BIGINT UNSIGNED NOT NULL,
  full_name VARCHAR(160) NOT NULL,
  email VARCHAR(190) NOT NULL UNIQUE,
  phone VARCHAR(30) NULL,
  password_hash VARCHAR(255) NOT NULL,
  preferred_locale CHAR(2) NOT NULL DEFAULT 'en',
  status ENUM('pending','active','suspended') NOT NULL DEFAULT 'pending',
  email_verified_at DATETIME NULL,
  last_login_at DATETIME NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES roles(id),
  CONSTRAINT chk_user_locale CHECK (preferred_locale IN ('en','am','om'))
) ENGINE=InnoDB;

CREATE TABLE academic_levels (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(40) NOT NULL UNIQUE,
  name_en VARCHAR(120) NOT NULL,
  name_am VARCHAR(120) NULL,
  name_om VARCHAR(120) NULL,
  sort_order INT NOT NULL DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE departments (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(40) NOT NULL UNIQUE,
  name_en VARCHAR(160) NOT NULL,
  name_am VARCHAR(160) NULL,
  name_om VARCHAR(160) NULL,
  description TEXT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE programs (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  department_id BIGINT UNSIGNED NULL,
  academic_level_id BIGINT UNSIGNED NOT NULL,
  name VARCHAR(180) NOT NULL,
  award VARCHAR(100) NULL,
  duration_years DECIMAL(3,1) NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE SET NULL,
  FOREIGN KEY (academic_level_id) REFERENCES academic_levels(id)
) ENGINE=InnoDB;

CREATE TABLE courses (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  department_id BIGINT UNSIGNED NULL,
  academic_level_id BIGINT UNSIGNED NOT NULL,
  program_id BIGINT UNSIGNED NULL,
  course_code VARCHAR(50) NOT NULL UNIQUE,
  title_en VARCHAR(200) NOT NULL,
  title_am VARCHAR(200) NULL,
  title_om VARCHAR(200) NULL,
  description TEXT NULL,
  credit_hours DECIMAL(4,1) NULL,
  created_by BIGINT UNSIGNED NULL,
  is_published BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE SET NULL,
  FOREIGN KEY (academic_level_id) REFERENCES academic_levels(id),
  FOREIGN KEY (program_id) REFERENCES programs(id) ON DELETE SET NULL,
  FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE course_enrollments (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  course_id BIGINT UNSIGNED NOT NULL,
  student_id BIGINT UNSIGNED NOT NULL,
  enrolled_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  status ENUM('active','completed','withdrawn') NOT NULL DEFAULT 'active',
  UNIQUE KEY uq_course_student (course_id, student_id),
  FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
  FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE lessons (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  course_id BIGINT UNSIGNED NOT NULL,
  title VARCHAR(200) NOT NULL,
  description TEXT NULL,
  content_en LONGTEXT NULL,
  content_am LONGTEXT NULL,
  content_om LONGTEXT NULL,
  sequence_no INT NOT NULL DEFAULT 1,
  published_at DATETIME NULL,
  created_by BIGINT UNSIGNED NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
  FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE learning_materials (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  course_id BIGINT UNSIGNED NOT NULL,
  lesson_id BIGINT UNSIGNED NULL,
  title VARCHAR(200) NOT NULL,
  material_type ENUM('pdf','document','presentation','video','link','other') NOT NULL,
  storage_path VARCHAR(500) NULL,
  external_url VARCHAR(1000) NULL,
  locale CHAR(2) NULL,
  uploaded_by BIGINT UNSIGNED NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
  FOREIGN KEY (lesson_id) REFERENCES lessons(id) ON DELETE SET NULL,
  FOREIGN KEY (uploaded_by) REFERENCES users(id) ON DELETE SET NULL,
  CHECK (locale IS NULL OR locale IN ('en','am','om'))
) ENGINE=InnoDB;

CREATE TABLE tutoring_sessions (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  course_id BIGINT UNSIGNED NOT NULL,
  tutor_id BIGINT UNSIGNED NOT NULL,
  title VARCHAR(200) NOT NULL,
  description TEXT NULL,
  starts_at DATETIME NOT NULL,
  ends_at DATETIME NOT NULL,
  meeting_url VARCHAR(1000) NULL,
  status ENUM('scheduled','completed','cancelled') NOT NULL DEFAULT 'scheduled',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (course_id) REFERENCES courses(id),
  FOREIGN KEY (tutor_id) REFERENCES users(id),
  CHECK (ends_at > starts_at)
) ENGINE=InnoDB;

CREATE TABLE tutoring_participants (
  session_id BIGINT UNSIGNED NOT NULL,
  student_id BIGINT UNSIGNED NOT NULL,
  attendance_status ENUM('registered','attended','absent') NOT NULL DEFAULT 'registered',
  PRIMARY KEY (session_id, student_id),
  FOREIGN KEY (session_id) REFERENCES tutoring_sessions(id) ON DELETE CASCADE,
  FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE exams (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  course_id BIGINT UNSIGNED NOT NULL,
  title VARCHAR(200) NOT NULL,
  instructions TEXT NULL,
  exam_type ENUM('quiz','assignment_test','midterm','final','practical','mock') NOT NULL,
  duration_minutes INT NULL,
  total_marks DECIMAL(8,2) NOT NULL DEFAULT 0,
  opens_at DATETIME NULL,
  closes_at DATETIME NULL,
  attempts_allowed INT NOT NULL DEFAULT 1,
  shuffle_questions BOOLEAN NOT NULL DEFAULT FALSE,
  status ENUM('draft','published','closed') NOT NULL DEFAULT 'draft',
  created_by BIGINT UNSIGNED NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
  FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL,
  CHECK (duration_minutes IS NULL OR duration_minutes > 0),
  CHECK (attempts_allowed > 0)
) ENGINE=InnoDB;

CREATE TABLE questions (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  exam_id BIGINT UNSIGNED NOT NULL,
  question_type ENUM('single_choice','multiple_choice','true_false','short_answer','essay','matching','practical') NOT NULL,
  prompt_en LONGTEXT NOT NULL,
  prompt_am LONGTEXT NULL,
  prompt_om LONGTEXT NULL,
  marks DECIMAL(8,2) NOT NULL DEFAULT 1,
  sequence_no INT NOT NULL DEFAULT 1,
  explanation TEXT NULL,
  FOREIGN KEY (exam_id) REFERENCES exams(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE question_options (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  question_id BIGINT UNSIGNED NOT NULL,
  option_en TEXT NOT NULL,
  option_am TEXT NULL,
  option_om TEXT NULL,
  is_correct BOOLEAN NOT NULL DEFAULT FALSE,
  sequence_no INT NOT NULL DEFAULT 1,
  FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE exam_attempts (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  exam_id BIGINT UNSIGNED NOT NULL,
  student_id BIGINT UNSIGNED NOT NULL,
  attempt_no INT NOT NULL,
  started_at DATETIME NOT NULL,
  submitted_at DATETIME NULL,
  score DECIMAL(8,2) NULL,
  status ENUM('in_progress','submitted','graded','void') NOT NULL DEFAULT 'in_progress',
  UNIQUE KEY uq_exam_student_attempt (exam_id, student_id, attempt_no),
  FOREIGN KEY (exam_id) REFERENCES exams(id),
  FOREIGN KEY (student_id) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE exam_answers (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  attempt_id BIGINT UNSIGNED NOT NULL,
  question_id BIGINT UNSIGNED NOT NULL,
  answer_text LONGTEXT NULL,
  selected_option_ids JSON NULL,
  awarded_marks DECIMAL(8,2) NULL,
  feedback TEXT NULL,
  graded_by BIGINT UNSIGNED NULL,
  graded_at DATETIME NULL,
  UNIQUE KEY uq_attempt_question (attempt_id, question_id),
  FOREIGN KEY (attempt_id) REFERENCES exam_attempts(id) ON DELETE CASCADE,
  FOREIGN KEY (question_id) REFERENCES questions(id),
  FOREIGN KEY (graded_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE assignments (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  course_id BIGINT UNSIGNED NOT NULL,
  title VARCHAR(200) NOT NULL,
  instructions LONGTEXT NULL,
  due_at DATETIME NULL,
  total_marks DECIMAL(8,2) NOT NULL DEFAULT 0,
  created_by BIGINT UNSIGNED NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
  FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE assignment_submissions (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  assignment_id BIGINT UNSIGNED NOT NULL,
  student_id BIGINT UNSIGNED NOT NULL,
  submission_text LONGTEXT NULL,
  file_path VARCHAR(500) NULL,
  submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  marks_awarded DECIMAL(8,2) NULL,
  feedback TEXT NULL,
  UNIQUE KEY uq_assignment_student (assignment_id, student_id),
  FOREIGN KEY (assignment_id) REFERENCES assignments(id) ON DELETE CASCADE,
  FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE telegram_channels (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  course_id BIGINT UNSIGNED NULL,
  title VARCHAR(180) NOT NULL,
  telegram_url VARCHAR(1000) NOT NULL,
  description TEXT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by BIGINT UNSIGNED NULL,
  FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE SET NULL,
  FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE youtube_resources (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  course_id BIGINT UNSIGNED NULL,
  title VARCHAR(180) NOT NULL,
  video_url VARCHAR(1000) NOT NULL,
  description TEXT NULL,
  locale CHAR(2) NULL,
  created_by BIGINT UNSIGNED NULL,
  FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE SET NULL,
  FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL,
  CHECK (locale IS NULL OR locale IN ('en','am','om'))
) ENGINE=InnoDB;

CREATE TABLE ai_generations (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  requested_by BIGINT UNSIGNED NOT NULL,
  course_id BIGINT UNSIGNED NULL,
  generation_type ENUM('lecture_notes','presentation','quiz','exam','lesson_plan','tutor_response') NOT NULL,
  input_summary TEXT NULL,
  output_text LONGTEXT NULL,
  output_file_path VARCHAR(500) NULL,
  locale CHAR(2) NOT NULL DEFAULT 'en',
  status ENUM('pending','completed','failed','reviewed','published') NOT NULL DEFAULT 'pending',
  reviewed_by BIGINT UNSIGNED NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (requested_by) REFERENCES users(id),
  FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE SET NULL,
  FOREIGN KEY (reviewed_by) REFERENCES users(id) ON DELETE SET NULL,
  CHECK (locale IN ('en','am','om'))
) ENGINE=InnoDB;

CREATE TABLE notifications (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT UNSIGNED NOT NULL,
  title VARCHAR(200) NOT NULL,
  body TEXT NOT NULL,
  read_at DATETIME NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE audit_logs (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT UNSIGNED NULL,
  action VARCHAR(120) NOT NULL,
  entity_type VARCHAR(100) NULL,
  entity_id BIGINT UNSIGNED NULL,
  ip_address VARCHAR(45) NULL,
  user_agent VARCHAR(500) NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
  INDEX idx_audit_created (created_at),
  INDEX idx_audit_entity (entity_type, entity_id)
) ENGINE=InnoDB;

INSERT INTO roles (name, description) VALUES
('super_admin','Full platform administration'),
('academic_director','Academic oversight'),
('department_head','Department and course management'),
('teacher','Teaching and assessment'),
('tutor','Online tutoring'),
('student','Learning and examination'),
('exam_officer','Examination administration'),
('content_manager','Learning resource management');

INSERT INTO academic_levels (code, name_en, name_am, name_om, sort_order) VALUES
('GRADE_9','Grade 9','9ኛ ክፍል','Kutaa 9',9),
('GRADE_10','Grade 10','10ኛ ክፍል','Kutaa 10',10),
('GRADE_11','Grade 11','11ኛ ክፍል','Kutaa 11',11),
('GRADE_12','Grade 12','12ኛ ክፍል','Kutaa 12',12),
('TVET','TVET','ቴክኒክና ሙያ','TVET',13),
('COLLEGE','College','ኮሌጅ','Kolleejjii',14),
('UNDERGRADUATE','Undergraduate','የመጀመሪያ ዲግሪ','Digrii jalqabaa',15),
('POSTGRADUATE','Postgraduate','ድህረ ምረቃ','Digrii ol’aanaa',16);
