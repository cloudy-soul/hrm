/* =====================================================
   HR MANAGEMENT DATABASE 
   ===================================================== */

DROP DATABASE IF EXISTS HRManagementDB;
CREATE DATABASE HRManagementDB;
USE HRManagementDB;

/* =========================
   ACCESS ACCOUNTS
   ========================= */
CREATE TABLE access_accounts (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(255) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  first_name VARCHAR(255),
  last_name VARCHAR(255),
  phone VARCHAR(50),
  role ENUM('ADMIN','EMPLOYEE') NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT FALSE,
  reset_token VARCHAR(255),
  reset_token_expiry DATETIME
) ENGINE=InnoDB;

/* =========================
   ADMIN
   ========================= */
CREATE TABLE admin (
  account_id BIGINT PRIMARY KEY,
  admin_level ENUM('STANDARD','SUPER') DEFAULT 'STANDARD',
  FOREIGN KEY (account_id)
    REFERENCES access_accounts(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

/* =========================
   DEPARTMENTS
   ========================= */
CREATE TABLE departments (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  description VARCHAR(255),
  manager_id BIGINT NULL
) ENGINE=InnoDB;

/* =========================
   EMPLOYEES
   ========================= */
CREATE TABLE employees (
  account_id BIGINT PRIMARY KEY,
  position VARCHAR(255),
  hire_date DATE,
  salary DECIMAL(10,2),
  department_id BIGINT,
  current_team_id BIGINT NULL,
  resume_path VARCHAR(255),
  profile_picture_path VARCHAR(255),
  FOREIGN KEY (account_id)
    REFERENCES access_accounts(id)
    ON DELETE CASCADE,
  FOREIGN KEY (department_id)
    REFERENCES departments(id)
    ON DELETE SET NULL
) ENGINE=InnoDB;

/* =========================
   DEPARTMENT MANAGER FK
   ========================= */
ALTER TABLE departments
ADD CONSTRAINT fk_department_manager
FOREIGN KEY (manager_id)
REFERENCES employees(account_id)
ON DELETE SET NULL;

/* =========================
   PROJECTS
   ========================= */
CREATE TABLE projects (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  description VARCHAR(255),
  start_date DATE,
  end_date DATE,
  status ENUM('PLANNED','ACTIVE','ON_HOLD','COMPLETED') DEFAULT 'PLANNED',
  owner_department_id BIGINT,
  FOREIGN KEY (owner_department_id)
    REFERENCES departments(id)
    ON DELETE SET NULL
) ENGINE=InnoDB;

/* =========================
   TEAMS
   ========================= */
CREATE TABLE teams (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  description VARCHAR(255),
  department_id BIGINT,
  project_id BIGINT,
  team_lead_id BIGINT,
  FOREIGN KEY (department_id)
    REFERENCES departments(id)
    ON DELETE SET NULL,
  FOREIGN KEY (project_id)
    REFERENCES projects(id)
    ON DELETE SET NULL,
  FOREIGN KEY (team_lead_id)
    REFERENCES employees(account_id)
    ON DELETE SET NULL
) ENGINE=InnoDB;

/* =========================
   EMPLOYEE_TEAMS
   ========================= */
CREATE TABLE employee_teams (
  team_id BIGINT NOT NULL,
  employee_id BIGINT NOT NULL,
  join_date DATE NOT NULL DEFAULT (CURDATE()),
  role_in_team ENUM('MEMBER','TEAM_LEAD','CONSULTANT') NOT NULL DEFAULT 'MEMBER',
  PRIMARY KEY (team_id, employee_id),
  FOREIGN KEY (team_id)
    REFERENCES teams(id)
    ON DELETE CASCADE,
  FOREIGN KEY (employee_id)
    REFERENCES employees(account_id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

/* =========================
   EMPLOYEE_PROJECTS
   ========================= */
CREATE TABLE employee_projects (
  project_id BIGINT NOT NULL,
  employee_id BIGINT NOT NULL,
  role ENUM('TEAM_MEMBER','LEAD') NOT NULL DEFAULT 'TEAM_MEMBER',
  assignment_date DATE NOT NULL DEFAULT (CURDATE()),
  PRIMARY KEY (project_id, employee_id),
  FOREIGN KEY (project_id)
    REFERENCES projects(id)
    ON DELETE CASCADE,
  FOREIGN KEY (employee_id)
    REFERENCES employees(account_id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

/* =========================
   AUDIT LOGS
   ========================= */
CREATE TABLE audit_logs (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  action VARCHAR(255) NOT NULL,
  performed_by VARCHAR(255) NOT NULL,
  target_id BIGINT,
  target_type VARCHAR(50),
  timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
  details TEXT
) ENGINE=InnoDB;

/* =========================
   EMPLOYEE SKILLS
   ========================= */
CREATE TABLE employee_skills (
  employee_id BIGINT NOT NULL,
  skill VARCHAR(255) NOT NULL,
  FOREIGN KEY (employee_id) REFERENCES employees(account_id) ON DELETE CASCADE
) ENGINE=InnoDB;

/* =========================
   EMPLOYEE TRAININGS
   ========================= */
CREATE TABLE employee_trainings (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  employee_id BIGINT NOT NULL,
  skill_name VARCHAR(255) NOT NULL,
  status ENUM('NOT_STARTED','STARTED','FINISHED') DEFAULT 'NOT_STARTED',
  start_date DATE,
  completion_date DATE,
  FOREIGN KEY (employee_id) REFERENCES employees(account_id) ON DELETE CASCADE
) ENGINE=InnoDB;

/* =====================================================
   TRIGGERS — SAFE
   ===================================================== */
DELIMITER $$

CREATE TRIGGER trg_employee_join_team
AFTER INSERT ON employee_teams
FOR EACH ROW
BEGIN
  DECLARE pid BIGINT;

  SELECT project_id INTO pid
  FROM teams
  WHERE id = NEW.team_id;

  IF pid IS NOT NULL THEN
    INSERT IGNORE INTO employee_projects
      (project_id, employee_id, role, assignment_date)
    VALUES
      (pid, NEW.employee_id, 'TEAM_MEMBER', NEW.join_date);
  END IF;
END$$

CREATE TRIGGER trg_employee_leave_team
AFTER DELETE ON employee_teams
FOR EACH ROW
BEGIN
  DECLARE pid BIGINT;

  SELECT project_id INTO pid
  FROM teams
  WHERE id = OLD.team_id;

  IF pid IS NOT NULL THEN
    IF NOT EXISTS (
      SELECT 1
      FROM employee_teams et
      JOIN teams t ON et.team_id = t.id
      WHERE et.employee_id = OLD.employee_id
        AND t.project_id = pid
    ) THEN
      DELETE FROM employee_projects
      WHERE employee_id = OLD.employee_id
        AND project_id = pid;
    END IF;
  END IF;
END$$

DELIMITER ;

/* =====================================================
   STORED PROCEDURES — SAFE EMPLOYEE UPDATES
   ===================================================== */
DELIMITER $$

CREATE PROCEDURE assign_employee_to_team(
  IN p_employee_id BIGINT,
  IN p_team_id BIGINT,
  IN p_role ENUM('MEMBER','TEAM_LEAD','CONSULTANT')
)
BEGIN
  INSERT INTO employee_teams (team_id, employee_id, role_in_team)
  VALUES (p_team_id, p_employee_id, p_role)
  ON DUPLICATE KEY UPDATE role_in_team = p_role;

  UPDATE employees
  SET current_team_id = p_team_id
  WHERE account_id = p_employee_id;
END$$

CREATE PROCEDURE remove_employee_from_team(
  IN p_employee_id BIGINT,
  IN p_team_id BIGINT
)
BEGIN
  DELETE FROM employee_teams
  WHERE employee_id = p_employee_id
    AND team_id = p_team_id;

  UPDATE employees
  SET current_team_id = NULL
  WHERE account_id = p_employee_id
    AND current_team_id = p_team_id;
END$$

DELIMITER ;
