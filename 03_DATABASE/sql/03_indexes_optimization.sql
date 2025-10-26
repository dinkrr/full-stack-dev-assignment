-- ============================================================================
-- Campus Voice Performance Indexes and Optimization Script
-- ============================================================================
-- Description: Creates additional indexes for better query performance
-- Version: 1.0
-- Date: October 2025
-- Note: Run this AFTER creating schema and inserting data
-- ============================================================================

USE campus_voice;

-- ============================================================================
-- COMPOSITE INDEXES FOR COMMON QUERY PATTERNS
-- ============================================================================

-- Reviews: Filter by rating and category together
CREATE INDEX idx_reviews_rating_category ON reviews(rating, category);

-- Reviews: Get recent reviews by student
CREATE INDEX idx_reviews_student_created ON reviews(student_id, created_at DESC);

-- Complaints: Filter by status and priority together
CREATE INDEX idx_complaints_status_priority ON complaints(status, priority);

-- Complaints: Get complaints by student and status
CREATE INDEX idx_complaints_student_status ON complaints(student_id, status);

-- Comments: Get comments for review ordered by date
CREATE INDEX idx_comments_review_created ON comments(review_id, created_at);

-- Notifications: Get unread notifications for user
CREATE INDEX idx_notifications_student_read ON notifications(student_id, is_read);

-- Audit Log: Search by table and date range
CREATE INDEX idx_audit_table_date ON audit_log(table_name, created_at);

-- ============================================================================
-- FULL-TEXT SEARCH INDEXES
-- ============================================================================

-- Enable full-text search on review content
ALTER TABLE reviews ADD FULLTEXT(title, content);

-- Enable full-text search on complaint descriptions
ALTER TABLE complaints ADD FULLTEXT(title, description);

-- Enable full-text search on student names and bios
ALTER TABLE students ADD FULLTEXT(name, bio);

-- ============================================================================
-- COVERING INDEXES (Include frequently accessed columns)
-- ============================================================================

-- Reviews summary with all needed columns
CREATE INDEX idx_reviews_summary ON reviews(id, student_id, title, rating, category, created_at, is_anonymous);

-- Complaints summary with all needed columns  
CREATE INDEX idx_complaints_summary ON complaints(id, student_id, title, category, priority, status, created_at, is_anonymous);

-- ============================================================================
-- PARTITIONING PREPARATION (For Large Datasets)
-- ============================================================================

-- Create monthly partitions for audit_log table (example)
-- Note: This is for future use when data grows large
-- Uncomment when needed:

/*
ALTER TABLE audit_log PARTITION BY RANGE (YEAR(created_at) * 100 + MONTH(created_at)) (
    PARTITION p202510 VALUES LESS THAN (202511),
    PARTITION p202511 VALUES LESS THAN (202512),
    PARTITION p202512 VALUES LESS THAN (202601),
    PARTITION p202601 VALUES LESS THAN (202602),
    PARTITION p202602 VALUES LESS THAN (202603),
    PARTITION p_future VALUES LESS THAN MAXVALUE
);
*/

-- ============================================================================
-- STORED PROCEDURES FOR COMMON OPERATIONS
-- ============================================================================

-- Procedure to get review statistics
DELIMITER //
CREATE PROCEDURE GetReviewStats()
BEGIN
    SELECT 
        'Review Statistics' as report_type,
        COUNT(*) as total_reviews,
        AVG(rating) as average_rating,
        COUNT(CASE WHEN rating >= 4 THEN 1 END) as positive_reviews,
        COUNT(CASE WHEN rating <= 2 THEN 1 END) as negative_reviews,
        COUNT(DISTINCT student_id) as active_reviewers,
        COUNT(CASE WHEN is_anonymous = TRUE THEN 1 END) as anonymous_reviews
    FROM reviews;
    
    SELECT 
        category,
        COUNT(*) as review_count,
        AVG(rating) as avg_rating
    FROM reviews 
    GROUP BY category 
    ORDER BY review_count DESC;
END //
DELIMITER ;

-- Procedure to get complaint statistics
DELIMITER //
CREATE PROCEDURE GetComplaintStats()
BEGIN
    SELECT 
        'Complaint Statistics' as report_type,
        COUNT(*) as total_complaints,
        COUNT(CASE WHEN status = 'open' THEN 1 END) as open_complaints,
        COUNT(CASE WHEN status = 'in_progress' THEN 1 END) as in_progress_complaints,
        COUNT(CASE WHEN status = 'resolved' THEN 1 END) as resolved_complaints,
        COUNT(CASE WHEN priority = 'critical' THEN 1 END) as critical_complaints,
        COUNT(CASE WHEN priority = 'high' THEN 1 END) as high_priority_complaints
    FROM complaints;
    
    SELECT 
        category,
        COUNT(*) as complaint_count,
        COUNT(CASE WHEN status = 'resolved' THEN 1 END) as resolved_count
    FROM complaints 
    GROUP BY category 
    ORDER BY complaint_count DESC;
END //
DELIMITER ;

-- Procedure to get student engagement metrics
DELIMITER //
CREATE PROCEDURE GetStudentEngagement()
BEGIN
    SELECT 
        s.id,
        s.name,
        s.department,
        COUNT(DISTINCT r.id) as reviews_count,
        COUNT(DISTINCT c.id) as complaints_count,
        COUNT(DISTINCT l.id) as likes_given,
        COUNT(DISTINCT co.id) as comments_made,
        (COUNT(DISTINCT r.id) + COUNT(DISTINCT c.id) + COUNT(DISTINCT l.id) + COUNT(DISTINCT co.id)) as total_activity
    FROM students s
    LEFT JOIN reviews r ON s.id = r.student_id
    LEFT JOIN complaints c ON s.id = c.student_id  
    LEFT JOIN likes l ON s.id = l.student_id
    LEFT JOIN comments co ON s.id = co.student_id
    GROUP BY s.id, s.name, s.department
    ORDER BY total_activity DESC
    LIMIT 20;
END //
DELIMITER ;

-- ============================================================================
-- VIEWS FOR COMMON QUERIES
-- ============================================================================

-- View for review summary with student info
CREATE VIEW review_summary AS
SELECT 
    r.id,
    r.title,
    r.rating,
    r.category,
    r.created_at,
    r.is_anonymous,
    CASE WHEN r.is_anonymous THEN 'Anonymous' ELSE s.name END as author_name,
    s.department,
    (SELECT COUNT(*) FROM likes l WHERE l.review_id = r.id) as likes_count,
    (SELECT COUNT(*) FROM comments c WHERE c.review_id = r.id) as comments_count
FROM reviews r
JOIN students s ON r.student_id = s.id;

-- View for complaint summary with student info
CREATE VIEW complaint_summary AS
SELECT 
    c.id,
    c.title,
    c.category,
    c.priority,
    c.status,
    c.created_at,
    c.is_anonymous,
    CASE WHEN c.is_anonymous THEN 'Anonymous' ELSE s.name END as author_name,
    s.department,
    CASE WHEN c.resolved_at IS NOT NULL 
         THEN DATEDIFF(c.resolved_at, c.created_at) 
         ELSE DATEDIFF(NOW(), c.created_at) 
    END as days_open
FROM complaints c
JOIN students s ON c.student_id = s.id;

-- View for popular reviews (most liked)
CREATE VIEW popular_reviews AS
SELECT 
    r.*,
    s.name as author_name,
    COUNT(l.id) as likes_count
FROM reviews r
JOIN students s ON r.student_id = s.id
LEFT JOIN likes l ON r.id = l.review_id
GROUP BY r.id
HAVING likes_count >= 2
ORDER BY likes_count DESC, r.created_at DESC;

-- ============================================================================
-- TRIGGERS FOR AUTOMATIC NOTIFICATIONS
-- ============================================================================

-- Trigger to create notification when review gets a like
DELIMITER //
CREATE TRIGGER after_like_insert
AFTER INSERT ON likes
FOR EACH ROW
BEGIN
    DECLARE review_author_id INT;
    DECLARE review_title VARCHAR(200);
    DECLARE liker_name VARCHAR(100);
    
    -- Get review author and title
    SELECT r.student_id, r.title INTO review_author_id, review_title
    FROM reviews r WHERE r.id = NEW.review_id;
    
    -- Get liker name
    SELECT name INTO liker_name FROM students WHERE id = NEW.student_id;
    
    -- Don't create notification if user likes their own review
    IF review_author_id != NEW.student_id THEN
        INSERT INTO notifications (student_id, type, title, message, related_id, related_type)
        VALUES (
            review_author_id,
            'like',
            'New Like on Your Review',
            CONCAT(liker_name, ' liked your review about "', review_title, '"'),
            NEW.review_id,
            'review'
        );
    END IF;
END //
DELIMITER ;

-- Trigger to create notification when review gets a comment
DELIMITER //
CREATE TRIGGER after_comment_insert
AFTER INSERT ON comments
FOR EACH ROW
BEGIN
    DECLARE review_author_id INT;
    DECLARE review_title VARCHAR(200);
    DECLARE commenter_name VARCHAR(100);
    
    -- Get review author and title
    SELECT r.student_id, r.title INTO review_author_id, review_title
    FROM reviews r WHERE r.id = NEW.review_id;
    
    -- Get commenter name
    SELECT name INTO commenter_name FROM students WHERE id = NEW.student_id;
    
    -- Don't create notification if user comments on their own review
    IF review_author_id != NEW.student_id THEN
        INSERT INTO notifications (student_id, type, title, message, related_id, related_type)
        VALUES (
            review_author_id,
            'comment',
            'New Comment on Your Review',
            CONCAT(commenter_name, ' commented on your review about "', review_title, '"'),
            NEW.review_id,
            'review'
        );
    END IF;
END //
DELIMITER ;

-- ============================================================================
-- SUCCESS MESSAGE
-- ============================================================================
SELECT 'Performance optimization completed successfully!' AS status;
SELECT 'Added indexes, procedures, views, and triggers for better performance' AS info;