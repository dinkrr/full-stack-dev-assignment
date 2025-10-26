-- ============================================================================
-- Campus Voice Common Queries Reference
-- ============================================================================
-- Description: Collection of commonly used queries for the Campus Voice application
-- Version: 1.0
-- Date: October 2025
-- Note: These queries can be used in your application or for testing
-- ============================================================================

USE campus_voice;

-- ============================================================================
-- BASIC QUERIES
-- ============================================================================

-- Get all reviews with author information
SELECT 
    r.id,
    r.title,
    r.content,
    r.rating,
    r.category,
    CASE WHEN r.is_anonymous THEN 'Anonymous' ELSE s.name END as author,
    s.department,
    r.created_at,
    (SELECT COUNT(*) FROM likes l WHERE l.review_id = r.id) as likes_count
FROM reviews r
JOIN students s ON r.student_id = s.id
ORDER BY r.created_at DESC;

-- Get all complaints with status information
SELECT 
    c.id,
    c.title,
    c.description,
    c.category,
    c.priority,
    c.status,
    CASE WHEN c.is_anonymous THEN 'Anonymous' ELSE s.name END as author,
    s.department,
    c.created_at
FROM complaints c
JOIN students s ON c.student_id = s.id
ORDER BY 
    CASE c.priority 
        WHEN 'critical' THEN 1
        WHEN 'high' THEN 2
        WHEN 'medium' THEN 3
        WHEN 'low' THEN 4
    END,
    c.created_at DESC;

-- ============================================================================
-- FILTERING QUERIES
-- ============================================================================

-- Get reviews by category and minimum rating
SELECT r.*, s.name as author
FROM reviews r
JOIN students s ON r.student_id = s.id
WHERE r.category = 'Academics' 
  AND r.rating >= 4
ORDER BY r.created_at DESC;

-- Get open complaints by priority
SELECT c.*, s.name as author
FROM complaints c
JOIN students s ON c.student_id = s.id
WHERE c.status = 'open' 
  AND c.priority IN ('high', 'critical')
ORDER BY 
    CASE c.priority 
        WHEN 'critical' THEN 1
        WHEN 'high' THEN 2
    END,
    c.created_at ASC;

-- Get recent reviews (last 7 days)
SELECT r.*, s.name as author
FROM reviews r
JOIN students s ON r.student_id = s.id
WHERE r.created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
ORDER BY r.created_at DESC;

-- ============================================================================
-- SEARCH QUERIES
-- ============================================================================

-- Full-text search in reviews
SELECT r.*, s.name as author,
       MATCH(r.title, r.content) AGAINST ('library wifi' IN NATURAL LANGUAGE MODE) as relevance
FROM reviews r
JOIN students s ON r.student_id = s.id
WHERE MATCH(r.title, r.content) AGAINST ('library wifi' IN NATURAL LANGUAGE MODE)
ORDER BY relevance DESC;

-- Search complaints by keyword
SELECT c.*, s.name as author
FROM complaints c
JOIN students s ON c.student_id = s.id
WHERE c.title LIKE '%parking%' 
   OR c.description LIKE '%parking%'
ORDER BY c.created_at DESC;

-- ============================================================================
-- AGGREGATION QUERIES
-- ============================================================================

-- Get average rating by category
SELECT 
    category,
    COUNT(*) as total_reviews,
    AVG(rating) as average_rating,
    COUNT(CASE WHEN rating >= 4 THEN 1 END) as positive_reviews,
    COUNT(CASE WHEN rating <= 2 THEN 1 END) as negative_reviews
FROM reviews
GROUP BY category
ORDER BY average_rating DESC;

-- Get complaint count by status and category
SELECT 
    category,
    status,
    COUNT(*) as count
FROM complaints
GROUP BY category, status
ORDER BY category, status;

-- Get most active students
SELECT 
    s.name,
    s.department,
    COUNT(r.id) as reviews_count,
    COUNT(c.id) as complaints_count,
    (COUNT(r.id) + COUNT(c.id)) as total_posts
FROM students s
LEFT JOIN reviews r ON s.id = r.student_id
LEFT JOIN complaints c ON s.id = c.student_id
GROUP BY s.id, s.name, s.department
HAVING total_posts > 0
ORDER BY total_posts DESC
LIMIT 10;

-- ============================================================================
-- COMPLEX QUERIES WITH JOINS
-- ============================================================================

-- Get reviews with like and comment counts
SELECT 
    r.id,
    r.title,
    r.rating,
    r.category,
    s.name as author,
    r.created_at,
    COUNT(DISTINCT l.id) as likes_count,
    COUNT(DISTINCT c.id) as comments_count
FROM reviews r
JOIN students s ON r.student_id = s.id
LEFT JOIN likes l ON r.id = l.review_id
LEFT JOIN comments c ON r.id = c.review_id
GROUP BY r.id, r.title, r.rating, r.category, s.name, r.created_at
ORDER BY likes_count DESC, r.created_at DESC;

-- Get popular reviews (most liked) with details
SELECT 
    r.id,
    r.title,
    r.content,
    r.rating,
    r.category,
    s.name as author,
    s.department,
    COUNT(l.id) as likes_count,
    r.created_at
FROM reviews r
JOIN students s ON r.student_id = s.id
LEFT JOIN likes l ON r.id = l.review_id
GROUP BY r.id
HAVING likes_count >= 2
ORDER BY likes_count DESC, r.created_at DESC;

-- Get students who haven't posted anything yet
SELECT 
    s.id,
    s.name,
    s.email,
    s.department,
    s.year_of_study,
    s.created_at as joined_date
FROM students s
LEFT JOIN reviews r ON s.id = r.student_id
LEFT JOIN complaints c ON s.id = c.student_id
WHERE r.id IS NULL AND c.id IS NULL
ORDER BY s.created_at DESC;

-- ============================================================================
-- ANALYTICAL QUERIES
-- ============================================================================

-- Monthly review and complaint trends
SELECT 
    YEAR(created_at) as year,
    MONTH(created_at) as month,
    COUNT(CASE WHEN 'reviews' THEN 1 END) as reviews_count,
    AVG(CASE WHEN 'reviews' THEN rating END) as avg_rating
FROM (
    SELECT created_at, 'reviews' as type, rating FROM reviews
    UNION ALL
    SELECT created_at, 'complaints' as type, NULL as rating FROM complaints
) combined
GROUP BY YEAR(created_at), MONTH(created_at)
ORDER BY year DESC, month DESC;

-- Department-wise engagement
SELECT 
    s.department,
    COUNT(DISTINCT s.id) as total_students,
    COUNT(r.id) as total_reviews,
    COUNT(c.id) as total_complaints,
    AVG(r.rating) as avg_review_rating,
    COUNT(l.id) as total_likes_given
FROM students s
LEFT JOIN reviews r ON s.id = r.student_id
LEFT JOIN complaints c ON s.id = c.student_id
LEFT JOIN likes l ON s.id = l.student_id
GROUP BY s.department
ORDER BY (COUNT(r.id) + COUNT(c.id)) DESC;

-- Response time analysis for complaints
SELECT 
    category,
    priority,
    COUNT(*) as total_complaints,
    COUNT(CASE WHEN status = 'resolved' THEN 1 END) as resolved_count,
    AVG(CASE 
        WHEN resolved_at IS NOT NULL 
        THEN DATEDIFF(resolved_at, created_at)
        ELSE DATEDIFF(NOW(), created_at)
    END) as avg_days_to_resolve
FROM complaints
GROUP BY category, priority
ORDER BY avg_days_to_resolve DESC;

-- ============================================================================
-- ADMIN DASHBOARD QUERIES
-- ============================================================================

-- Daily statistics summary
SELECT 
    DATE(created_at) as date,
    COUNT(CASE WHEN table_name = 'reviews' THEN 1 END) as new_reviews,
    COUNT(CASE WHEN table_name = 'complaints' THEN 1 END) as new_complaints,
    COUNT(CASE WHEN table_name = 'students' THEN 1 END) as new_students
FROM (
    SELECT created_at, 'reviews' as table_name FROM reviews WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
    UNION ALL
    SELECT created_at, 'complaints' as table_name FROM complaints WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
    UNION ALL
    SELECT created_at, 'students' as table_name FROM students WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
) daily_stats
GROUP BY DATE(created_at)
ORDER BY date DESC
LIMIT 30;

-- Critical issues that need attention
SELECT 
    'Critical Complaints' as alert_type,
    COUNT(*) as count,
    MIN(created_at) as oldest_issue
FROM complaints 
WHERE status IN ('open', 'in_progress') 
  AND priority = 'critical'

UNION ALL

SELECT 
    'High Priority Complaints > 7 days' as alert_type,
    COUNT(*) as count,
    MIN(created_at) as oldest_issue
FROM complaints 
WHERE status IN ('open', 'in_progress') 
  AND priority = 'high'
  AND created_at <= DATE_SUB(NOW(), INTERVAL 7 DAY)

UNION ALL

SELECT 
    'Complaints > 30 days old' as alert_type,
    COUNT(*) as count,
    MIN(created_at) as oldest_issue
FROM complaints 
WHERE status IN ('open', 'in_progress')
  AND created_at <= DATE_SUB(NOW(), INTERVAL 30 DAY);

-- ============================================================================
-- USER PROFILE QUERIES
-- ============================================================================

-- Get user profile with activity summary
SELECT 
    s.id,
    s.name,
    s.email,
    s.department,
    s.year_of_study,
    s.bio,
    s.created_at as joined_date,
    COUNT(DISTINCT r.id) as reviews_posted,
    COUNT(DISTINCT c.id) as complaints_posted,
    COUNT(DISTINCT l.id) as likes_given,
    COUNT(DISTINCT co.id) as comments_made,
    AVG(r.rating) as avg_rating_given
FROM students s
LEFT JOIN reviews r ON s.id = r.student_id
LEFT JOIN complaints c ON s.id = c.student_id
LEFT JOIN likes l ON s.id = l.student_id
LEFT JOIN comments co ON s.id = co.student_id
WHERE s.id = 1  -- Replace with actual user ID
GROUP BY s.id;

-- Get user's recent activity
(SELECT 'review' as type, r.title as title, r.created_at as date, r.id as item_id
 FROM reviews r WHERE r.student_id = 1)
UNION ALL
(SELECT 'complaint' as type, c.title as title, c.created_at as date, c.id as item_id
 FROM complaints c WHERE c.student_id = 1)
UNION ALL
(SELECT 'comment' as type, CONCAT('Comment on: ', r.title) as title, co.created_at as date, co.id as item_id
 FROM comments co JOIN reviews r ON co.review_id = r.id WHERE co.student_id = 1)
ORDER BY date DESC
LIMIT 10;

-- ============================================================================
-- CLEANUP QUERIES (Use with caution)
-- ============================================================================

-- Delete old audit logs (older than 1 year)
-- DELETE FROM audit_log WHERE created_at < DATE_SUB(NOW(), INTERVAL 1 YEAR);

-- Mark old notifications as read
-- UPDATE notifications SET is_read = TRUE WHERE created_at < DATE_SUB(NOW(), INTERVAL 30 DAY);

-- ============================================================================
-- BACKUP QUERIES
-- ============================================================================

-- Create backup of important tables (structure only)
-- CREATE TABLE reviews_backup LIKE reviews;
-- CREATE TABLE complaints_backup LIKE complaints;
-- CREATE TABLE students_backup LIKE students;

-- ============================================================================
-- END OF QUERIES
-- ============================================================================