# Campus Voice Database SQL Scripts

This folder contains all the SQL scripts needed to set up and manage the Campus Voice database.

## 📁 File Overview

| Script | Purpose | Description |
|--------|---------|-------------|
| `01_create_schema.sql` | **Database Setup** | Creates all tables, relationships, and basic indexes |
| `02_sample_data.sql` | **Development Data** | Inserts sample data for development and testing |
| `03_indexes_optimization.sql` | **Performance** | Adds advanced indexes, procedures, views, and triggers |
| `04_common_queries.sql` | **Reference** | Collection of commonly used queries for the application |
| `05_user_setup.sql` | **Security** | Creates database users with proper permissions |

## 🚀 Quick Setup Guide

### 1. **Initial Setup (Required)**
```bash
# Run these scripts in order:
mysql -u root -p < 01_create_schema.sql
mysql -u root -p < 02_sample_data.sql
mysql -u root -p < 05_user_setup.sql
```

### 2. **Performance Optimization (Recommended)**
```bash
# For better performance:
mysql -u root -p < 03_indexes_optimization.sql
```

### 3. **Reference Queries**
The `04_common_queries.sql` file contains example queries you can use in your application or for testing.

## 📋 Detailed Setup Instructions

### Step 1: Create Database Schema
```sql
-- Run: 01_create_schema.sql
-- Creates: 9 tables with proper relationships
-- Tables: students, reviews, complaints, likes, comments, notifications, admin_users, audit_log, categories
```

### Step 2: Insert Sample Data
```sql
-- Run: 02_sample_data.sql
-- Inserts: Sample students, reviews, complaints, and interactions
-- Data: 10 students, 10 reviews, 10 complaints, likes, comments, notifications
```

### Step 3: Set Up Users (Security)
```sql
-- Run: 05_user_setup.sql
-- Creates: Application users with proper permissions
-- Users: campusvoice_app, campusvoice_readonly, campusvoice_backup
```

### Step 4: Add Performance Features
```sql
-- Run: 03_indexes_optimization.sql
-- Adds: Advanced indexes, stored procedures, views, triggers
-- Features: Full-text search, notification triggers, analytics procedures
```

## 🔐 Database Users

| User | Password | Purpose | Permissions |
|------|----------|---------|-------------|
| `campusvoice_app` | `CampusVoice2025!` | Main application | Full CRUD access |
| `campusvoice_readonly` | `ReadOnly2025!` | Analytics/Reports | Read-only access |
| `campusvoice_backup` | `Backup2025!` | Database backup | Backup permissions |

## 📊 Sample Data Overview

After running the sample data script, you'll have:

- **10 Students** from different departments (CS, IT, Electronics, Mechanical)
- **10 Reviews** covering various categories (Academics, Library, Cafeteria, etc.)
- **10 Complaints** with different priorities and statuses
- **10 Categories** for organizing content
- **Multiple Likes & Comments** showing user interactions
- **Notifications** demonstrating the notification system
- **3 Admin Users** for administrative access

## 🔍 Common Queries Examples

The `04_common_queries.sql` file includes:

### Basic Operations
- Get all reviews with author info
- Get complaints by priority
- Search reviews by keyword

### Analytics
- Average ratings by category
- Most active students
- Monthly trends
- Department-wise engagement

### Admin Dashboard
- Daily statistics
- Critical issues alerts
- Response time analysis

## 🛠️ Development Workflow

### For New Developers
1. Run `01_create_schema.sql` to set up tables
2. Run `02_sample_data.sql` to get test data
3. Use queries from `04_common_queries.sql` for development

### For Production Setup
1. Run `01_create_schema.sql` 
2. Run `05_user_setup.sql` for security
3. Run `03_indexes_optimization.sql` for performance
4. Skip `02_sample_data.sql` (use real data instead)

### For Testing
- Use sample data for consistent test results
- Reset database by dropping and recreating when needed
- Use read-only user for testing analytics features

## 🔧 Customization

### Adding New Categories
```sql
INSERT INTO categories (name, type, description, icon, sort_order) 
VALUES ('Your Category', 'both', 'Description', 'icon-name', 11);
```

### Adding New Indexes
```sql
-- Add to 03_indexes_optimization.sql
CREATE INDEX idx_your_index ON table_name(column_name);
```

### Custom Procedures
Add your stored procedures to `03_indexes_optimization.sql` for consistency.

## 🚨 Important Notes

- **Always backup** before running scripts in production
- **Change default passwords** in production environments
- **Run scripts in order** for proper dependencies
- **Test thoroughly** before production deployment

## 📝 Script Execution Log

Keep track of which scripts you've run:

- [ ] `01_create_schema.sql` - Database schema created
- [ ] `02_sample_data.sql` - Sample data inserted  
- [ ] `03_indexes_optimization.sql` - Performance features added
- [ ] `04_common_queries.sql` - Reference queries reviewed
- [ ] `05_user_setup.sql` - Users and permissions configured

## 🔗 Related Documentation

- [Database Schema Design](../01_SCHEMA_DESIGN.md)
- [Database Setup Guide](../02_SETUP_GUIDE.md)
- [Backend Setup Guide](../../04_BACKEND/01_SETUP.md)

---

> **Quick Start:** Run `01_create_schema.sql` → `02_sample_data.sql` → `05_user_setup.sql` for complete setup!