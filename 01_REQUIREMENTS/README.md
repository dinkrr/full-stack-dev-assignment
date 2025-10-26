# Campus Voice - Project Requirements

## 🧭 Navigation
- **[⬅️ Back to Main](../README.md)** | **[� Getting Started](../00_GETTING_STARTED.md)** | **[➡️ System Design](../02_DESIGN/01_ARCHITECTURE.md)**

## �📋 Overview

Campus Voice is a social platform for college students to share reviews and complaints about campus facilities. The application aims to create transparency and improve campus life by providing a centralized platform for student feedback.

### 🎯 **Related Documentation**
- **[🎨 System Architecture](../02_DESIGN/01_ARCHITECTURE.md)** - How the system will be built
- **[🖼️ UI Mockups](../02_DESIGN/02_UI_MOCKUPS.md)** - What the interface will look like  
- **[🔌 API Design](../02_DESIGN/03_API_DESIGN.md)** - Backend API specifications
- **[🗄️ Database Schema](../03_DATABASE/01_SCHEMA_DESIGN.md)** - Data structure and relationships

## 🎯 Functional Requirements

### 1. Reviews System

#### 1.1 Review Creation
- Students can create reviews for college facilities
- Each review must include:
  - Title (required, max 100 characters)
  - Description (required, max 1000 characters)
  - Rating (required, 1-5 stars)
  - Category (dining, accommodation, academics, sports, library, etc.)
  - Timestamp (auto-generated)
  - Student name/profile

#### 1.2 Review Display
- Display reviews in chronological order (newest first)
- Show rating as star display
- Show relative timestamps ("2 hours ago", "3 days ago")
- Twitter-style card layout
- Profile avatars with student initials

#### 1.3 Review Management
- Students can edit their own reviews
- Students can delete their own reviews
- Read-only view for other students' reviews

### 2. Complaints System

#### 2.1 Complaint Creation
- Students can file complaints about campus issues
- Each complaint must include:
  - Title (required, max 100 characters)
  - Description (required, max 1000 characters)
  - Category (maintenance, academic, administrative, etc.)
  - Priority Level (Low, Medium, High, Critical)
  - Status (Open, In Progress, Resolved, Closed)
  - Timestamp (auto-generated)
  - Student information

#### 2.2 Complaint Display
- Display complaints with status and priority badges
- Color-coded priority indicators:
  - 🟢 Low (Green)
  - 🟡 Medium (Yellow)
  - 🟠 High (Orange)
  - 🔴 Critical (Red)
- Status indicators:
  - 📝 Open
  - ⏳ In Progress
  - ✅ Resolved
  - 🔒 Closed

#### 2.3 Complaint Filtering
- Filter by status (Open, In Progress, Resolved, Closed)
- Filter by priority (Low, Medium, High, Critical)
- Filter by category
- Search by keywords

#### 2.4 Complaint Management
- Students can edit their own complaints (only if status is "Open")
- Students can view status updates
- Admin functionality (future scope)

### 3. Profile System

#### 3.1 Profile Creation
- Basic student profile with:
  - Full Name (required)
  - Email (required, unique)
  - Department/Course
  - Year of Study
  - Profile Picture (optional, defaults to initials)
  - Bio (optional, max 300 characters)

#### 3.2 Profile Management
- Students can view their own profile
- Students can edit profile information
- Students can view other students' profiles (limited info)

#### 3.3 Profile Display
- Show student's reviews and complaints count
- Display recent activity
- Show join date

## 🎨 Non-Functional Requirements

### 1. User Interface
- **Design Language**: Twitter/X inspired dark theme
- **Color Scheme**: Dark background (#000000), Twitter blue accents (#1d9bf0)
- **Typography**: Clean, readable fonts
- **Layout**: Responsive design for desktop and mobile
- **Navigation**: Sidebar navigation with emoji icons

### 2. Performance
- Page load time < 3 seconds
- API response time < 500ms
- Smooth animations and transitions
- Optimized images and assets

### 3. Usability
- Intuitive navigation
- Clear error messages
- Loading states for all async operations
- Confirmation dialogs for destructive actions
- Accessibility basics (keyboard navigation, screen readers)

### 4. Technical
- **Frontend**: React.js v18+
- **Backend**: Node.js/Express.js
- **Database**: MySQL with proper normalization
- **API**: RESTful design principles
- **Authentication**: Basic profile-based (no complex auth for now)

## 🚀 User Stories

### As a Student, I want to:

#### Reviews
1. **Create Review**: Post a review about a campus facility so others can benefit from my experience
2. **View Reviews**: Browse all reviews to learn about different campus facilities
3. **Rate Facilities**: Give star ratings to help others make informed decisions
4. **Edit My Reviews**: Update my reviews if my opinion changes
5. **Delete My Reviews**: Remove reviews I no longer want to share

#### Complaints
1. **File Complaint**: Report issues with campus facilities to get them resolved
2. **Set Priority**: Indicate how urgent my complaint is
3. **Track Status**: See the current status of my complaints
4. **View All Complaints**: See what issues other students are facing
5. **Filter Complaints**: Find specific types of complaints easily

#### Profile
1. **Create Profile**: Set up my student profile with basic information
2. **Edit Profile**: Update my information as needed
3. **View Activity**: See my reviews and complaints in one place
4. **View Others**: Learn about other students (basic info only)

## 📊 Data Models

### Review Entity
```
- id (Primary Key)
- title (String, max 100 chars)
- description (Text, max 1000 chars)
- rating (Integer, 1-5)
- category (String)
- student_id (Foreign Key)
- created_at (Timestamp)
- updated_at (Timestamp)
```

### Complaint Entity
```
- id (Primary Key)
- title (String, max 100 chars)
- description (Text, max 1000 chars)
- category (String)
- priority (Enum: Low, Medium, High, Critical)
- status (Enum: Open, In Progress, Resolved, Closed)
- student_id (Foreign Key)
- created_at (Timestamp)
- updated_at (Timestamp)
```

### Student/Profile Entity
```
- id (Primary Key)
- name (String, required)
- email (String, unique, required)
- department (String)
- year_of_study (String)
- bio (Text, max 300 chars)
- profile_picture (String, URL or null)
- created_at (Timestamp)
- updated_at (Timestamp)
```

## 🔗 API Endpoints

### Reviews API
- `GET /api/reviews` - Get all reviews
- `POST /api/reviews` - Create new review
- `GET /api/reviews/:id` - Get specific review
- `PUT /api/reviews/:id` - Update review
- `DELETE /api/reviews/:id` - Delete review

### Complaints API
- `GET /api/complaints` - Get all complaints (with filtering)
- `POST /api/complaints` - Create new complaint
- `GET /api/complaints/:id` - Get specific complaint
- `PUT /api/complaints/:id` - Update complaint
- `DELETE /api/complaints/:id` - Delete complaint

### Profile API
- `GET /api/profiles` - Get all profiles
- `POST /api/profiles` - Create profile
- `GET /api/profiles/:id` - Get specific profile
- `PUT /api/profiles/:id` - Update profile
- `DELETE /api/profiles/:id` - Delete profile

## ✅ Acceptance Criteria

### For Reviews:
- [ ] Can create review with title, description, rating, and category
- [ ] Reviews display in Twitter-style cards with avatars
- [ ] Star ratings display correctly (1-5 stars)
- [ ] Can edit and delete own reviews
- [ ] Reviews show relative timestamps

### For Complaints:
- [ ] Can create complaint with all required fields
- [ ] Priority and status badges display with correct colors
- [ ] Can filter complaints by status and priority
- [ ] Floating Action Button (FAB) opens complaint form
- [ ] Can edit own complaints (if status is Open)

### For Profiles:
- [ ] Can create profile with required information
- [ ] Email validation and uniqueness enforcement
- [ ] Can edit profile information
- [ ] Profile avatars show initials if no picture
- [ ] Profile displays user's activity count

### For UI/UX:
- [ ] Dark theme implemented consistently
- [ ] Responsive design works on mobile and desktop
- [ ] Loading states for all async operations
- [ ] Error messages are clear and helpful
- [ ] Navigation is intuitive and accessible

## 🚫 Out of Scope (Future Enhancements)

- User authentication/login system
- Admin panel for managing complaints
- Email notifications
- File upload for complaint attachments
- Real-time updates/websockets
- Advanced search with full-text search
- Comment system on reviews/complaints
- Like/vote system
- Advanced analytics dashboard

---

## 🧭 What's Next?

### **📋 Implementation Roadmap:**
1. **[🎨 Review System Design](../02_DESIGN/01_ARCHITECTURE.md)** - Understand the technical architecture
2. **[🗄️ Design the Database](../03_DATABASE/01_SCHEMA_DESIGN.md)** - Plan data structure and relationships
3. **[🚀 Set up Backend](../04_BACKEND/01_SETUP.md)** - Configure Express.js server and APIs
4. **[⚛️ Build Frontend](../05_FRONTEND/01_SETUP.md)** - Create React application and components
5. **[📅 Follow Timeline](../timeline/week-01.md)** - Start with Week 1 daily tasks

### **📚 Need Help?**
- **[📚 Learning Resources](../RESOURCES/README.md)** - Tutorials and study materials
- **[📊 Grading Rubric](../09_EVALUATION/01_RUBRIC.md)** - How your work will be evaluated
- **[📅 Weekly Checkpoints](../09_EVALUATION/02_CHECKPOINTS.md)** - Deliverables and deadlines

**Note**: This requirements document serves as the foundation for the Campus Voice application. All development should align with these specifications.