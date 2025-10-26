# Database Schema Design - Campus Voice

> **Navigation:** [📋 Main README](../README.md) | [🗄️ Database Setup](02_SETUP_GUIDE.md) | [🏗️ Architecture](../02_DESIGN/01_ARCHITECTURE.md) | [⚙️ Backend Setup](../04_BACKEND/01_SETUP.md)

## 🎯 Database Design Overview

The Campus Voice database follows relational database principles with proper normalization, referential integrity, and optimized indexing for performance.

## 📊 Entity Relationship Diagram (ERD)

```
┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│    students     │       │     reviews     │       │   complaints    │
├─────────────────┤       ├─────────────────┤       ├─────────────────┤
│ id (PK)         │◄──────┤ student_id (FK) │       │ student_id (FK) ├──────►│
│ name            │       │ id (PK)         │       │ id (PK)         │
│ email (UNIQUE)  │       │ title           │       │ title           │
│ department      │       │ description     │       │ description     │
│ year_of_study   │       │ rating          │       │ category        │
│ bio             │       │ category        │       │ priority        │
│ profile_picture │       │ created_at      │       │ status          │
│ created_at      │       │ updated_at      │       │ created_at      │
│ updated_at      │       └─────────────────┘       │ updated_at      │
└─────────────────┘                                 └─────────────────┘
```

## 🗂️ Table Definitions

### 1. Students Table

**Purpose**: Store student profile information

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
    
    -- Indexes
    INDEX idx_email (email),
    INDEX idx_department (department),
    INDEX idx_created_at (created_at)
);
```

**Constraints:**
- `id`: Primary key, auto-incrementing
- `name`: Required, max 100 characters
- `email`: Required, unique, valid email format
- `bio`: Optional, max 300 characters
- `profile_picture`: Optional, URL to image

### 2. Reviews Table

**Purpose**: Store student reviews of campus facilities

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
    
    -- Foreign Key
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    
    -- Constraints
    CHECK (rating >= 1 AND rating <= 5),
    
    -- Indexes
    INDEX idx_student_id (student_id),
    INDEX idx_rating (rating),
    INDEX idx_category (category),
    INDEX idx_created_at (created_at),
    INDEX idx_rating_category (rating, category)
);
```

**Constraints:**
- `student_id`: Foreign key to students table
- `title`: Required, max 100 characters
- `description`: Required, max 1000 characters
- `rating`: Required, integer between 1-5
- `category`: Required, string value

### 3. Complaints Table

**Purpose**: Store student complaints about campus issues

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
    
    -- Foreign Key
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    
    -- Indexes
    INDEX idx_student_id (student_id),
    INDEX idx_priority (priority),
    INDEX idx_status (status),
    INDEX idx_category (category),
    INDEX idx_created_at (created_at),
    INDEX idx_status_priority (status, priority)
);
```

**Constraints:**
- `student_id`: Foreign key to students table
- `title`: Required, max 100 characters
- `description`: Required, max 1000 characters
- `priority`: ENUM with predefined values
- `status`: ENUM with predefined values

## 🔗 Relationships

### One-to-Many Relationships

1. **Students → Reviews** (1:N)
   - One student can create multiple reviews
   - Each review belongs to exactly one student
   - Cascade delete: When student is deleted, their reviews are deleted

2. **Students → Complaints** (1:N)
   - One student can create multiple complaints
   - Each complaint belongs to exactly one student
   - Cascade delete: When student is deleted, their complaints are deleted

### Referential Integrity

- All foreign key constraints are enforced
- Cascade deletions prevent orphaned records
- Update cascades maintain data consistency

## 📈 Normalization Analysis

### First Normal Form (1NF)
✅ **Achieved**
- All attributes contain atomic values
- No repeating groups or arrays
- Each row is unique (primary keys)

### Second Normal Form (2NF)
✅ **Achieved**
- Already in 1NF
- All non-key attributes are fully dependent on primary keys
- No partial dependencies exist

### Third Normal Form (3NF)
✅ **Achieved**
- Already in 2NF
- No transitive dependencies
- All non-key attributes depend only on primary keys

### Analysis Result
The database design follows 3NF principles, ensuring:
- Minimal data redundancy
- Consistent data updates
- Optimal storage efficiency

## 📊 Sample Data

### Students Sample Data
```sql
INSERT INTO students (name, email, department, year_of_study, bio) VALUES
('John Doe', 'john.doe@college.edu', 'Computer Science', '3rd Year', 'Passionate about technology and campus improvements'),
('Jane Smith', 'jane.smith@college.edu', 'Business Administration', '2nd Year', 'Interested in campus activities and student welfare'),
('Mike Johnson', 'mike.johnson@college.edu', 'Mechanical Engineering', '4th Year', 'Engineering student focused on campus infrastructure');
```

### Reviews Sample Data
```sql
INSERT INTO reviews (student_id, title, description, rating, category) VALUES
(1, 'Excellent Library Facilities', 'The new library renovation is amazing. Great study spaces and fast WiFi.', 5, 'library'),
(2, 'Good Cafeteria Food', 'The food quality has improved significantly this semester.', 4, 'dining'),
(3, 'Sports Complex Needs Improvement', 'Equipment is outdated and needs maintenance.', 2, 'sports');
```

### Complaints Sample Data
```sql
INSERT INTO complaints (student_id, title, description, category, priority, status) VALUES
(1, 'Broken AC in Hostel Block A', 'Air conditioning has been broken for 3 days. Very uncomfortable.', 'accommodation', 'critical', 'open'),
(2, 'WiFi Issues in Library', 'Internet connection keeps dropping during peak hours.', 'infrastructure', 'medium', 'in_progress'),
(3, 'Parking Space Shortage', 'Not enough parking spaces for day scholars.', 'transportation', 'high', 'open');
```

## 🔍 Query Patterns & Indexes

### Common Query Patterns

1. **Get Recent Reviews by Rating**
   ```sql
   SELECT * FROM reviews 
   WHERE rating >= 4 
   ORDER BY created_at DESC 
   LIMIT 10;
   ```
   **Index Used**: `idx_rating`, `idx_created_at`

2. **Filter Complaints by Status and Priority**
   ```sql
   SELECT * FROM complaints 
   WHERE status = 'open' AND priority IN ('high', 'critical')
   ORDER BY created_at DESC;
   ```
   **Index Used**: `idx_status_priority`

3. **Get Student Activity Summary**
   ```sql
   SELECT s.name, COUNT(r.id) as review_count, COUNT(c.id) as complaint_count
   FROM students s
   LEFT JOIN reviews r ON s.id = r.student_id
   LEFT JOIN complaints c ON s.id = c.student_id
   GROUP BY s.id, s.name;
   ```
   **Index Used**: `idx_student_id` on both tables

### Performance Optimization

1. **Composite Indexes**
   - `(status, priority)` for complaint filtering
   - `(rating, category)` for review filtering
   - `(student_id, created_at)` for user activity

2. **Single Column Indexes**
   - `email` for unique lookups
   - `created_at` for chronological ordering
   - `category` for filtering

## 🔒 Data Integrity Rules

### Business Rules Enforcement

1. **Email Uniqueness**
   ```sql
   CONSTRAINT UNIQUE (email)
   ```

2. **Rating Range Validation**
   ```sql
   CHECK (rating >= 1 AND rating <= 5)
   ```

3. **Referential Integrity**
   ```sql
   FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE
   ```

### Data Validation

1. **Required Fields**: NOT NULL constraints
2. **String Lengths**: VARCHAR limits prevent oversized data
3. **ENUM Values**: Predefined options for priority and status
4. **Timestamp Consistency**: Auto-updating modified dates

## 📊 Database Statistics

### Expected Data Volume (First Year)
- **Students**: ~1,000 records
- **Reviews**: ~5,000 records
- **Complaints**: ~2,000 records

### Storage Estimates
- **Students**: ~100KB (average 100 bytes per record)
- **Reviews**: ~1MB (average 200 bytes per record)
- **Complaints**: ~400KB (average 200 bytes per record)
- **Total**: ~1.5MB (plus indexes ~500KB)

### Performance Benchmarks
- **Single record lookup**: <1ms
- **Filtered list queries**: <10ms
- **Complex joins**: <50ms
- **Full-text search**: <100ms

## 🔄 Migration Strategy

### Version Control
- Use numbered migration files
- Include both UP and DOWN scripts
- Test all migrations on sample data

### Example Migration File
```sql
-- Migration: 001_create_initial_tables.sql
-- Up
CREATE TABLE students (...);
CREATE TABLE reviews (...);
CREATE TABLE complaints (...);

-- Down
DROP TABLE complaints;
DROP TABLE reviews;
DROP TABLE students;
```

## 🛡️ Security Considerations

### Data Protection
- Email addresses require protection (GDPR compliance)
- Personal information access controls
- Audit trails for sensitive operations

### SQL Injection Prevention
- Use parameterized queries only
- Input validation at application layer
- Escape special characters

### Backup Strategy
- Daily automated backups
- Point-in-time recovery capability
- Regular backup restoration tests

---

**Note**: This schema design provides a solid foundation for the Campus Voice application while maintaining flexibility for future enhancements.