-- ============================================================================
-- Campus Voice Sample Data Insertion Script
-- ============================================================================
-- Description: Inserts sample data for development and testing purposes
-- Version: 1.0
-- Date: October 2025
-- Note: Run this AFTER creating the schema with 01_create_schema.sql
-- ============================================================================

USE campus_voice;

-- ============================================================================
-- DISABLE FOREIGN KEY CHECKS (for easier insertion)
-- ============================================================================
SET FOREIGN_KEY_CHECKS = 0;

-- ============================================================================
-- INSERT CATEGORIES
-- ============================================================================
INSERT INTO categories (name, type, description, icon, sort_order) VALUES
('Academics', 'both', 'Course content, teaching quality, curriculum feedback', 'book', 1),
('Infrastructure', 'both', 'Buildings, classrooms, labs, wifi, facilities', 'building', 2),
('Cafeteria', 'review', 'Food quality, pricing, service, cleanliness', 'utensils', 3),
('Library', 'both', 'Books, study environment, opening hours, resources', 'book-open', 4),
('Transportation', 'complaint', 'Bus services, parking, traffic issues', 'bus', 5),
('Administration', 'complaint', 'Office procedures, staff behavior, processes', 'users', 6),
('Sports', 'review', 'Sports facilities, equipment, coaching', 'award', 7),
('Hostels', 'both', 'Accommodation, food, cleanliness, rules', 'home', 8),
('Events', 'review', 'College events, festivals, competitions', 'calendar', 9),
('Other', 'both', 'General feedback and suggestions', 'message-circle', 10);

-- ============================================================================
-- INSERT SAMPLE STUDENTS
-- ============================================================================
INSERT INTO students (name, email, department, year_of_study, bio, profile_picture) VALUES
('Aman Kumar', 'aman.kumar@college.edu', 'Computer Science', '3rd Year', 'Passionate about web development and machine learning. Love contributing to open source projects.', '/images/profiles/aman.jpg'),
('Priya Sharma', 'priya.sharma@college.edu', 'Information Technology', '2nd Year', 'Frontend developer and UI/UX enthusiast. Always excited about new design trends.', '/images/profiles/priya.jpg'),
('Rahul Singh', 'rahul.singh@college.edu', 'Electronics', '4th Year', 'Hardware enthusiast and IoT developer. Working on smart campus solutions.', '/images/profiles/rahul.jpg'),
('Sneha Gupta', 'sneha.gupta@college.edu', 'Computer Science', '1st Year', 'New to programming but eager to learn. Interested in mobile app development.', '/images/profiles/sneha.jpg'),
('Vikash Yadav', 'vikash.yadav@college.edu', 'Mechanical', '3rd Year', 'Robotics and automation enthusiast. Love participating in technical competitions.', '/images/profiles/vikash.jpg'),
('Anita Verma', 'anita.verma@college.edu', 'Information Technology', '4th Year', 'Full-stack developer and tech blogger. Passionate about teaching and mentoring.', '/images/profiles/anita.jpg'),
('Rohit Malhotra', 'rohit.malhotra@college.edu', 'Computer Science', '2nd Year', 'Game developer and competitive programmer. Always up for coding challenges.', '/images/profiles/rohit.jpg'),
('Kavya Nair', 'kavya.nair@college.edu', 'Electronics', '3rd Year', 'Embedded systems programmer and maker. Love building innovative projects.', '/images/profiles/kavya.jpg'),
('Arjun Patel', 'arjun.patel@college.edu', 'Mechanical', '1st Year', 'Aspiring engineer with interest in sustainable technology and green energy.', '/images/profiles/arjun.jpg'),
('Deepika Reddy', 'deepika.reddy@college.edu', 'Information Technology', '4th Year', 'Data science enthusiast and AI researcher. Love working with big data.', '/images/profiles/deepika.jpg');

-- ============================================================================
-- INSERT SAMPLE REVIEWS
-- ============================================================================
INSERT INTO reviews (student_id, title, content, rating, category, tags, is_anonymous) VALUES
(1, 'Excellent Web Development Course', 'The new web development course introduced this semester is fantastic! Prof. Kumar explains concepts clearly and the hands-on projects are really practical. Would definitely recommend to anyone interested in full-stack development.', 5, 'Academics', '["web-development", "practical", "recommended"]', FALSE),

(2, 'New Library Study Pods are Amazing', 'The recently installed study pods in the library are a game-changer! They provide a quiet, private space perfect for focused study sessions. The charging ports and good lighting make it even better.', 5, 'Library', '["study-space", "quiet", "modern"]', FALSE),

(3, 'Cafeteria Food Quality Improved', 'I\'ve noticed a significant improvement in cafeteria food quality this semester. The new menu items are delicious and the hygiene standards seem much better. Pricing is still reasonable too.', 4, 'Cafeteria', '["food-quality", "hygiene", "affordable"]', FALSE),

(4, 'Great Programming Lab Setup', 'The computer programming lab has been upgraded with new systems and software. The setup is perfect for coding assignments and the internet speed is excellent. Really helpful for project work.', 4, 'Academics', '["programming", "technology", "modern-equipment"]', FALSE),

(5, 'Impressive Annual Tech Fest', 'This year\'s tech fest was incredibly well organized! The variety of competitions, workshops, and guest speakers made it both educational and entertaining. Great networking opportunities too.', 5, 'Events', '["tech-fest", "competitions", "networking"]', FALSE),

(6, 'Helpful Academic Counseling', 'The academic counseling session helped me choose the right electives for my career goals. The counselor was knowledgeable and provided valuable insights about industry trends.', 4, 'Academics', '["counseling", "career-guidance", "helpful"]', FALSE),

(7, 'Excellent Sports Facilities', 'The basketball court renovation turned out great! The new flooring and hoops make playing much more enjoyable. The equipment room is also well-maintained and organized.', 4, 'Sports', '["basketball", "renovation", "well-maintained"]', FALSE),

(8, 'Good Hostel Wi-Fi Upgrade', 'The recent Wi-Fi upgrade in hostels has made a huge difference. Internet speed is now fast enough for online classes and streaming. Connection is stable throughout the day.', 4, 'Hostels', '["wifi", "upgrade", "stable-connection"]', FALSE),

(9, 'Inspiring Guest Lecture Series', 'The entrepreneurship guest lecture series brought some amazing speakers! Their real-world experiences and startup stories were truly inspiring and motivational.', 5, 'Events', '["guest-lectures", "entrepreneurship", "inspiring"]', FALSE),

(10, 'Modern Chemistry Lab Equipment', 'The chemistry lab now has state-of-the-art equipment that makes experiments much more precise and interesting. Safety measures are also well implemented.', 4, 'Academics', '["chemistry", "modern-equipment", "safety"]', FALSE);

-- ============================================================================
-- INSERT SAMPLE COMPLAINTS
-- ============================================================================
INSERT INTO complaints (student_id, title, description, category, priority, status, tags, is_anonymous) VALUES
(2, 'Wi-Fi Issues in Main Building', 'The Wi-Fi connection in the main academic building frequently drops during peak hours (10 AM - 2 PM). This affects online classes and research work. Please look into upgrading the network infrastructure.', 'Infrastructure', 'high', 'open', '["wifi", "connectivity", "peak-hours"]', FALSE),

(5, 'Insufficient Parking Spaces', 'There are not enough parking spaces for day scholars, especially during morning hours. Students often have to park outside the campus, which is inconvenient and unsafe.', 'Transportation', 'medium', 'in_progress', '["parking", "day-scholars", "safety"]', FALSE),

(3, 'Library AC Not Working', 'The air conditioning system in the library\'s second floor has been malfunctioning for the past week. It gets uncomfortably hot, especially during afternoon study sessions.', 'Library', 'medium', 'open', '["air-conditioning", "comfort", "study-environment"]', FALSE),

(7, 'Slow Administrative Processes', 'The process for getting transcripts and certificates is extremely slow. It takes weeks to get simple documents, which is problematic when applying for internships or further studies.', 'Administration', 'high', 'open', '["transcripts", "certificates", "slow-process"]', FALSE),

(4, 'Cafeteria Cleanliness Issues', 'The cafeteria tables and floors are often not properly cleaned, especially during lunch hours. This creates an unhygienic environment for students to eat.', 'Cafeteria', 'medium', 'in_progress', '["cleanliness", "hygiene", "lunch-time"]', FALSE),

(8, 'Outdated Lab Software', 'The software in the computer lab is outdated and doesn\'t support modern programming frameworks. This limits our ability to work on current industry-relevant projects.', 'Academics', 'high', 'open', '["software", "outdated", "programming"]', FALSE),

(1, 'Noisy Construction Work', 'Construction work near the hostels starts very early in the morning (around 6 AM) and continues late into the evening. This disturbs students\' sleep and study time.', 'Infrastructure', 'medium', 'open', '["construction", "noise", "sleep-disturbance"]', TRUE),

(6, 'Limited Sports Equipment', 'The sports department has limited equipment available, and much of it is in poor condition. Students have to wait long periods to access basic sports facilities.', 'Sports', 'medium', 'open', '["equipment", "availability", "condition"]', FALSE),

(9, 'Irregular Bus Schedule', 'The college bus schedule is often irregular, causing students to be late for classes. Better coordination and punctuality are needed for transportation services.', 'Transportation', 'medium', 'open', '["bus-schedule", "punctuality", "late-classes"]', FALSE),

(10, 'Poor Hostel Food Quality', 'The quality of food served in hostels has declined recently. Many students are getting sick due to unhygienic food preparation. Immediate action is required.', 'Hostels', 'critical', 'open', '["food-quality", "hygiene", "health-concerns"]', FALSE);

-- ============================================================================
-- INSERT SAMPLE LIKES
-- ============================================================================
INSERT INTO likes (student_id, review_id) VALUES
(2, 1), (3, 1), (4, 1), (5, 1),  -- Multiple likes for web dev course review
(1, 2), (4, 2), (6, 2),          -- Likes for library study pods
(1, 3), (5, 3),                  -- Likes for cafeteria improvement
(2, 4), (7, 4), (8, 4),          -- Likes for programming lab
(1, 5), (2, 5), (3, 5), (4, 5), (6, 5), (7, 5), (8, 5),  -- Many likes for tech fest
(3, 6), (5, 6),                  -- Likes for academic counseling
(1, 7), (6, 7), (9, 7),          -- Likes for sports facilities
(2, 8), (7, 8),                  -- Likes for hostel wifi
(3, 9), (4, 9), (6, 9), (8, 9),  -- Likes for guest lectures
(1, 10), (3, 10), (5, 10);       -- Likes for chemistry lab

-- ============================================================================
-- INSERT SAMPLE COMMENTS
-- ============================================================================
INSERT INTO comments (student_id, review_id, content, is_anonymous) VALUES
(2, 1, 'I totally agree! Prof. Kumar is one of the best teachers we have. The projects really help in understanding concepts.', FALSE),
(3, 1, 'Which project did you find most helpful? I\'m taking this course next semester.', FALSE),
(5, 2, 'Yes! I love these study pods. Finally a quiet place to study without distractions.', FALSE),
(1, 3, 'The samosas are really good now! Much better than last semester.', FALSE),
(6, 5, 'The AI workshop at the tech fest was amazing! Did you attend the blockchain session?', FALSE),
(4, 5, 'The startup competition was so inspiring. Made me want to start my own venture!', FALSE),
(7, 7, 'When is the badminton court going to be renovated? It needs urgent attention.', FALSE),
(3, 9, 'The speaker from that unicorn startup was incredible! Got so motivated.', FALSE),
(8, 9, 'Are there any follow-up sessions planned? Would love to attend more such talks.', FALSE),
(2, 10, 'The new equipment makes such a difference in understanding reactions. Great upgrade!', FALSE);

-- ============================================================================
-- INSERT SAMPLE NOTIFICATIONS
-- ============================================================================
INSERT INTO notifications (student_id, type, title, message, related_id, related_type, is_read) VALUES
(1, 'like', 'New Like on Your Review', 'Priya Sharma liked your review about "Excellent Web Development Course"', 1, 'review', TRUE),
(1, 'comment', 'New Comment on Your Review', 'Priya Sharma commented on your review about "Excellent Web Development Course"', 1, 'review', FALSE),
(2, 'complaint_update', 'Complaint Status Updated', 'Your complaint about "Wi-Fi Issues in Main Building" status has been updated to in_progress', 1, 'complaint', FALSE),
(3, 'like', 'New Like on Your Review', 'Aman Kumar liked your review about "Cafeteria Food Quality Improved"', 3, 'review', TRUE),
(5, 'complaint_response', 'Admin Response to Complaint', 'Administration has responded to your complaint about "Insufficient Parking Spaces"', 2, 'complaint', FALSE),
(6, 'like', 'Multiple Likes on Your Review', 'Your review about "Helpful Academic Counseling" received 2 new likes', 6, 'review', TRUE),
(7, 'comment', 'New Comment on Your Review', 'Kavya Nair commented on your review about "Excellent Sports Facilities"', 7, 'review', FALSE),
(8, 'like', 'New Like on Your Review', 'Rohit Malhotra liked your review about "Good Hostel Wi-Fi Upgrade"', 8, 'review', TRUE),
(9, 'comment', 'Multiple Comments on Your Review', 'Your review about "Inspiring Guest Lecture Series" received 2 new comments', 9, 'review', FALSE),
(10, 'complaint_update', 'Urgent: Complaint Escalated', 'Your complaint about "Poor Hostel Food Quality" has been marked as critical priority', 10, 'complaint', FALSE);

-- ============================================================================
-- INSERT SAMPLE ADMIN USERS
-- ============================================================================
INSERT INTO admin_users (username, email, password_hash, role, is_active) VALUES
('admin', 'admin@college.edu', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin', TRUE),
('moderator1', 'mod1@college.edu', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'moderator', TRUE),
('moderator2', 'mod2@college.edu', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'moderator', TRUE);

-- ============================================================================
-- RE-ENABLE FOREIGN KEY CHECKS
-- ============================================================================
SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- SUCCESS MESSAGE & STATISTICS
-- ============================================================================
SELECT 'Sample data inserted successfully!' AS status;

SELECT 
    'Data Summary:' AS info,
    (SELECT COUNT(*) FROM students) AS students_count,
    (SELECT COUNT(*) FROM reviews) AS reviews_count,
    (SELECT COUNT(*) FROM complaints) AS complaints_count,
    (SELECT COUNT(*) FROM categories) AS categories_count,
    (SELECT COUNT(*) FROM likes) AS likes_count,
    (SELECT COUNT(*) FROM comments) AS comments_count,
    (SELECT COUNT(*) FROM notifications) AS notifications_count,
    (SELECT COUNT(*) FROM admin_users) AS admin_users_count;