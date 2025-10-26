# Database Setup Guide - Campus Voice

> **Navigation:** [📋 Main README](../README.md) | [🗄️ Database Schema](01_SCHEMA_DESIGN.md) | [⚙️ Backend Setup](../04_BACKEND/01_SETUP.md) | [📅 Week 2 Timeline](../timeline/week-02.md)

## 🎯 Overview

This guide will walk you through setting up the MySQL database for the Campus Voice application, from installation to data insertion.

## 📋 Prerequisites

### Required Software
- MySQL Server 8.0+ (or MySQL 5.7+)
- MySQL Workbench (recommended GUI)
- Command Line Access (Terminal/Command Prompt)

### System Requirements
- **RAM**: 4GB minimum, 8GB recommended
- **Disk Space**: 2GB for MySQL installation
- **Operating System**: Windows 10/11, macOS 10.14+, or Linux

## 🔧 Installation Steps

### Windows Installation

1. **Download MySQL Installer**
   ```
   https://dev.mysql.com/downloads/installer/
   ```
   - Choose "MySQL Installer for Windows"
   - Select "Full" installation type

2. **Run Installation**
   - Execute the downloaded `.msi` file
   - Choose "Developer Default" setup type
   - Complete the installation wizard

3. **Configuration**
   - Set root password (remember this!)
   - Configure MySQL as Windows Service
   - Port: 3306 (default)

### macOS Installation

1. **Using Homebrew** (Recommended)
   ```bash
   # Install Homebrew if not already installed
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   
   # Install MySQL
   brew install mysql
   
   # Start MySQL service
   brew services start mysql
   
   # Secure installation
   mysql_secure_installation
   ```

2. **Using MySQL Installer**
   - Download from MySQL official website
   - Follow standard macOS installation process

### Linux (Ubuntu/Debian) Installation

```bash
# Update package index
sudo apt update

# Install MySQL Server
sudo apt install mysql-server

# Secure installation
sudo mysql_secure_installation

# Start MySQL service
sudo systemctl start mysql
sudo systemctl enable mysql
```

## 🛠️ Database Configuration

### 1. Connect to MySQL

**Using Command Line:**
```bash
mysql -u root -p
```

**Using MySQL Workbench:**
- Open MySQL Workbench
- Create new connection
- Hostname: localhost
- Port: 3306
- Username: root
- Password: [your root password]

### 2. Create Database

```sql
-- Create the Campus Voice database
CREATE DATABASE campus_voice;

-- Use the database
USE campus_voice;

-- Verify database creation
SHOW DATABASES;
```

### 3. Create Database User (Recommended)

```sql
-- Create application user
CREATE USER 'campusvoice'@'localhost' IDENTIFIED BY 'secure_password_123';

-- Grant privileges
GRANT ALL PRIVILEGES ON campus_voice.* TO 'campusvoice'@'localhost';

-- Reload privileges
FLUSH PRIVILEGES;

-- Test connection with new user
EXIT;
```

Test the new user:
```bash
mysql -u campusvoice -p campus_voice
```

## 📊 Create Database Schema

### 1. Create Tables

Run the following SQL commands in order:

#### Students Table
```sql
CREATE TABLE students (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    department VARCHAR(100),
    year_of_study VARCHAR(50),
    bio TEXT(300),
    profile_picture VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Indexes for performance
    INDEX idx_email (email),
    INDEX idx_department (department),
    INDEX idx_created_at (created_at)
);
```

#### Reviews Table
```sql
CREATE TABLE reviews (
    id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    title VARCHAR(100) NOT NULL,
    description TEXT(1000) NOT NULL,
    rating TINYINT NOT NULL,
    category VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Foreign Key Constraint
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    
    -- Business Rule Constraints
    CHECK (rating >= 1 AND rating <= 5),
    
    -- Performance Indexes
    INDEX idx_student_id (student_id),
    INDEX idx_rating (rating),
    INDEX idx_category (category),
    INDEX idx_created_at (created_at),
    INDEX idx_rating_category (rating, category)
);
```

#### Complaints Table
```sql
CREATE TABLE complaints (
    id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    title VARCHAR(100) NOT NULL,
    description TEXT(1000) NOT NULL,
    category VARCHAR(50) NOT NULL,
    priority ENUM('low', 'medium', 'high', 'critical') NOT NULL DEFAULT 'medium',
    status ENUM('open', 'in_progress', 'resolved', 'closed') NOT NULL DEFAULT 'open',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Foreign Key Constraint
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    
    -- Performance Indexes
    INDEX idx_student_id (student_id),
    INDEX idx_priority (priority),
    INDEX idx_status (status),
    INDEX idx_category (category),
    INDEX idx_created_at (created_at),
    INDEX idx_status_priority (status, priority)
);
```

### 2. Verify Table Creation

```sql
-- Show all tables
SHOW TABLES;

-- Describe table structure
DESCRIBE students;
DESCRIBE reviews;
DESCRIBE complaints;

-- Check foreign key constraints
SELECT 
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE REFERENCED_TABLE_SCHEMA = 'campus_voice';
```

## 📝 Insert Sample Data

### 1. Sample Students
```sql
INSERT INTO students (name, email, department, year_of_study, bio) VALUES
('John Doe', 'john.doe@college.edu', 'Computer Science', '3rd Year', 'Passionate about technology and campus improvements'),
('Jane Smith', 'jane.smith@college.edu', 'Business Administration', '2nd Year', 'Interested in campus activities and student welfare'),
('Mike Johnson', 'mike.johnson@college.edu', 'Mechanical Engineering', '4th Year', 'Engineering student focused on campus infrastructure'),
('Sarah Wilson', 'sarah.wilson@college.edu', 'Psychology', '1st Year', 'New student exploring campus life'),
('David Brown', 'david.brown@college.edu', 'Computer Science', '3rd Year', 'Tech enthusiast and part-time tutor');
```

### 2. Sample Reviews
```sql
INSERT INTO reviews (student_id, title, description, rating, category) VALUES
(1, 'Excellent Library Facilities', 'The new library renovation is amazing. Great study spaces, comfortable seating, and fast WiFi. The quiet zones are perfect for focused studying.', 5, 'library'),
(2, 'Good Cafeteria Food', 'The food quality has improved significantly this semester. More variety and healthier options available.', 4, 'dining'),
(3, 'Sports Complex Needs Improvement', 'Equipment is outdated and needs maintenance. The gym machines are old and some are broken.', 2, 'sports'),
(4, 'Amazing Campus Gardens', 'The campus is beautiful with well-maintained gardens. Great place to relax between classes.', 5, 'campus'),
(5, 'Computer Lab Equipment', 'Recent upgrade to computer lab is fantastic. New machines with latest software.', 4, 'academics'),
(1, 'Hostel WiFi Issues', 'WiFi in hostels is unreliable. Frequent disconnections during online classes.', 2, 'accommodation'),
(2, 'Great Career Services', 'Career counseling team is very helpful. They provide excellent guidance for internships.', 5, 'services');
```

### 3. Sample Complaints
```sql
INSERT INTO complaints (student_id, title, description, category, priority, status) VALUES
(1, 'Broken AC in Hostel Block A', 'Air conditioning in rooms 201-210 has been broken for 3 days. Students are struggling with the heat, especially during study hours.', 'accommodation', 'critical', 'open'),
(2, 'WiFi Issues in Library', 'Internet connection keeps dropping during peak hours (2-6 PM). Affects online research and digital resources access.', 'infrastructure', 'medium', 'in_progress'),
(3, 'Parking Space Shortage', 'Not enough parking spaces for day scholars. Students have to park far away and walk long distances.', 'transportation', 'high', 'open'),
(4, 'Cafeteria Long Queues', 'During lunch hours, queues are extremely long. Need more serving counters or extended serving hours.', 'dining', 'medium', 'open'),
(5, 'Lab Equipment Malfunction', 'Chemistry lab equipment in Lab 3 is not working properly. Affects practical sessions.', 'academics', 'high', 'resolved'),
(1, 'Street Light Not Working', 'Street lights near Gate 2 are not functioning. Safety concern for students returning late.', 'safety', 'critical', 'in_progress');
```

### 4. Verify Data Insertion
```sql
-- Check record counts
SELECT 'students' as table_name, COUNT(*) as count FROM students
UNION ALL
SELECT 'reviews' as table_name, COUNT(*) as count FROM reviews
UNION ALL
SELECT 'complaints' as table_name, COUNT(*) as count FROM complaints;

-- Sample data verification
SELECT * FROM students LIMIT 3;
SELECT * FROM reviews LIMIT 3;
SELECT * FROM complaints LIMIT 3;
```

## ⚙️ Environment Configuration

### 1. Database Connection Parameters

Create a `.env` file in your backend project:

```env
# Database Configuration
DB_HOST=localhost
DB_PORT=3306
DB_NAME=campus_voice
DB_USER=campusvoice
DB_PASSWORD=secure_password_123

# Application Configuration
PORT=5000
NODE_ENV=development
```

### 2. Connection Testing

Test connection with Node.js:

```javascript
// test-connection.js
const mysql = require('mysql2');

const connection = mysql.createConnection({
  host: 'localhost',
  port: 3306,
  user: 'campusvoice',
  password: 'secure_password_123',
  database: 'campus_voice'
});

connection.connect((err) => {
  if (err) {
    console.error('Database connection failed:', err);
    return;
  }
  console.log('✅ Database connected successfully!');
  
  // Test query
  connection.query('SELECT COUNT(*) as count FROM students', (err, results) => {
    if (err) {
      console.error('Query failed:', err);
      return;
    }
    console.log(`📊 Found ${results[0].count} students in database`);
    connection.end();
  });
});
```

Run the test:
```bash
node test-connection.js
```

## 🔧 Database Management Commands

### Useful MySQL Commands

```sql
-- Show database size
SELECT 
    table_schema AS 'Database',
    ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) AS 'Size (MB)'
FROM information_schema.tables 
WHERE table_schema = 'campus_voice'
GROUP BY table_schema;

-- Show table sizes
SELECT 
    table_name AS 'Table',
    ROUND(((data_length + index_length) / 1024 / 1024), 2) AS 'Size (MB)'
FROM information_schema.TABLES 
WHERE table_schema = 'campus_voice'
ORDER BY (data_length + index_length) DESC;

-- Show active connections
SHOW PROCESSLIST;

-- Show database variables
SHOW VARIABLES LIKE 'max_connections';
SHOW VARIABLES LIKE 'innodb_buffer_pool_size';
```

### Backup and Restore

#### Create Backup
```bash
# Full database backup
mysqldump -u campusvoice -p campus_voice > campus_voice_backup.sql

# Backup with compression
mysqldump -u campusvoice -p campus_voice | gzip > campus_voice_backup.sql.gz
```

#### Restore from Backup
```bash
# Restore from backup
mysql -u campusvoice -p campus_voice < campus_voice_backup.sql

# Restore from compressed backup
gunzip < campus_voice_backup.sql.gz | mysql -u campusvoice -p campus_voice
```

## 🛟 Troubleshooting

### Common Issues

#### 1. Connection Refused
```
Error: connect ECONNREFUSED 127.0.0.1:3306
```
**Solution:**
- Check if MySQL service is running
- Verify port 3306 is not blocked
- Check firewall settings

#### 2. Access Denied
```
Error: Access denied for user 'campusvoice'@'localhost'
```
**Solution:**
- Verify username and password
- Check user privileges
- Ensure user exists

#### 3. Database Not Found
```
Error: Unknown database 'campus_voice'
```
**Solution:**
- Create database using `CREATE DATABASE campus_voice;`
- Check database name spelling
- Verify connection to correct MySQL instance

### Performance Issues

#### Slow Queries
```sql
-- Enable slow query log
SET GLOBAL slow_query_log = 'ON';
SET GLOBAL long_query_time = 1;

-- Check slow queries
SHOW VARIABLES LIKE 'slow_query_log%';
```

#### Index Analysis
```sql
-- Show index usage
SHOW INDEX FROM reviews;
SHOW INDEX FROM complaints;

-- Analyze table performance
ANALYZE TABLE students, reviews, complaints;
```

## ✅ Verification Checklist

- [ ] MySQL installed and running
- [ ] Database `campus_voice` created
- [ ] Application user created with proper privileges
- [ ] All tables created successfully
- [ ] Foreign key constraints working
- [ ] Sample data inserted
- [ ] Connection test successful
- [ ] Environment configuration completed
- [ ] Backup strategy tested

---

## 🔗 What's Next?

| **Immediate Next Steps** | **Related Documentation** |
|--------------------------|----------------------------|
| 🔧 [Backend Setup](../04_BACKEND/01_SETUP.md) | Connect Express.js to your database |
| 📊 [API Testing](../07_TESTING/01_API_TESTING.md) | Test database connections |
| 📅 [Week 3 Timeline](../timeline/week-03.md) | Continue with backend development |

---

> **Quick Navigation:** [🔙 Previous: Schema Design](01_SCHEMA_DESIGN.md) | [📋 Main README](../README.md) | [➡️ Next: Backend Setup](../04_BACKEND/01_SETUP.md)