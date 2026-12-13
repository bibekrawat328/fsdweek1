-- ==========================================
-- Week 3 Workshop | 5CS045 Full Stack Web Dev
-- Student Learning Resource Platform: StudyHub
-- ==========================================

-- 1. CREATE TABLES (1NF - 3NF Normalized)
CREATE TABLE levels (
    level_id INT AUTO_INCREMENT PRIMARY KEY,
    level_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE courses (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    level_id INT NOT NULL,
    course_code VARCHAR(20) NOT NULL UNIQUE,
    title VARCHAR(100) NOT NULL,
    description TEXT NOT NULL,
    image_url VARCHAR(255),
    alt_text VARCHAR(255),
    duration_weeks INT NOT NULL,
    is_featured TINYINT(1) DEFAULT 0,
    CONSTRAINT fk_course_level
        FOREIGN KEY (level_id) REFERENCES levels(level_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE resources (
    resource_id INT AUTO_INCREMENT PRIMARY KEY,
    course_id INT NOT NULL,
    link_text VARCHAR(100) NOT NULL,
    resource_url VARCHAR(255) NOT NULL,
    resource_type ENUM('Documentation', 'Video', 'Audio', 'Interactive') DEFAULT 'Documentation',
    CONSTRAINT fk_resource_course
        FOREIGN KEY (course_id) REFERENCES courses(course_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB;

-- 2. INSERT SAMPLE DATA
INSERT INTO levels (level_name, description) VALUES
('Beginner', 'Foundational concepts with step-by-step guided labs.'),
('Intermediate', 'Applied server-side development and workflow automation.'),
('Advanced', 'Production architecture, scaling, and security hardening.');

INSERT INTO courses (level_id, course_code, title, description, image_url, alt_text, duration_weeks, is_featured) VALUES
(1, '5CS045', 'Full Stack Web Development', 'Learn semantic HTML5, modern CSS layouts (Flexbox & Grid), PHP, MySQL, and web security fundamentals.', 'https://picsum.photos/seed/frontend/600/300', 'Responsive website layout wireframes on a monitor', 6, 1),
(1, '5CS045-DB', 'Relational Databases & SQL', 'Normalization, ER diagrams, joins, and PDO prepared statements for secure data access.', 'https://picsum.photos/seed/database/400/240', 'Database schema diagram showing connected tables', 4, 0),
(2, '5CS045-PHP', 'Server-Side PHP', 'Build dynamic pages, handle form submissions, manage sessions, and structure MVC apps.', 'https://picsum.photos/seed/backend/400/240', 'Server-side PHP code displayed in a text editor', 5, 0),
(2, '5CS045-GIT', 'Git & Server Deployment', 'Track weekly progress with Git branches and deploy live projects via SSH and SCP.', 'https://picsum.photos/seed/gitworkflow/400/240', 'Version control branching workflow illustration', 4, 0),
(2, '5CS045-LNX', 'Linux Server Administration', 'Command-line navigation, file permissions, and SSH configuration for web hosting.', 'https://picsum.photos/seed/linux/400/240', 'Linux terminal window with bash commands', 3, 0);

INSERT INTO resources (course_id, link_text, resource_url, resource_type) VALUES
(1, 'Open HTML & CSS Docs', 'https://www.w3schools.com/html/', 'Documentation'),
(1, 'MDN Web Docs', 'https://developer.mozilla.org/', 'Documentation'),
(1, 'Flexbox Froggy', 'https://flexboxfroggy.com/', 'Interactive'),
(1, 'Responsive Design Basics Video', 'https://www.w3schools.com/html/mov_bbb.mp4', 'Video'),
(2, 'Review SQL Reference', 'https://www.w3schools.com/sql/', 'Documentation'),
(3, 'Visit PHP Manual', 'https://www.php.net/manual/en/', 'Documentation'),
(3, 'Week 2 Key Takeaways Audio', 'https://www.w3schools.com/html/horse.mp3', 'Audio'),
(4, 'Read GitHub Docs', 'https://docs.github.com/en', 'Documentation');

-- 3. INNER JOIN (Only courses with matching resources)
SELECT 
    c.course_code,
    c.title AS course_title,
    l.level_name,
    r.link_text,
    r.resource_type,
    r.resource_url
FROM courses c
INNER JOIN levels l ON c.level_id = l.level_id
INNER JOIN resources r ON c.course_id = r.course_id
ORDER BY c.course_id, r.resource_id;

-- 4. LEFT JOIN (All courses, showing NULL for courses without resources)
SELECT 
    c.course_code,
    c.title AS course_title,
    r.link_text,
    r.resource_type
FROM courses c
LEFT JOIN resources r ON c.course_id = r.course_id
ORDER BY c.course_id;

-- 5. VIEW CREATION & TEST
CREATE VIEW vw_course_catalog AS
SELECT 
    c.course_id,
    c.course_code,
    c.title AS course_title,
    l.level_name,
    c.duration_weeks,
    c.is_featured,
    r.link_text,
    r.resource_url,
    r.resource_type
FROM courses c
INNER JOIN levels l ON c.level_id = l.level_id
LEFT JOIN resources r ON c.course_id = r.course_id;

SELECT * FROM vw_course_catalog WHERE level_name = 'Beginner';

-- 6. AGGREGATION & GROUP BY
SELECT 
    c.course_code,
    c.title AS course_title,
    c.duration_weeks,
    COUNT(r.resource_id) AS total_resources
FROM courses c
LEFT JOIN resources r ON c.course_id = r.course_id
GROUP BY c.course_id, c.course_code, c.title, c.duration_weeks
ORDER BY total_resources DESC;

-- 7. COMMON TABLE EXPRESSION (CTE)
WITH CourseResourceStats AS (
    SELECT 
        c.course_id,
        c.course_code,
        c.title,
        l.level_name,
        c.duration_weeks,
        COUNT(r.resource_id) AS resource_count
    FROM courses c
    INNER JOIN levels l ON c.level_id = l.level_id
    LEFT JOIN resources r ON c.course_id = r.course_id
    GROUP BY c.course_id, c.course_code, c.title, l.level_name, c.duration_weeks
)
SELECT 
    course_code,
    title,
    level_name,
    duration_weeks,
    resource_count
FROM CourseResourceStats
WHERE resource_count > 1
ORDER BY resource_count DESC;