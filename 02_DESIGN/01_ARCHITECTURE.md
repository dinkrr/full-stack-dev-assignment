# System Architecture - Campus Voice

## 🧭 Navigation
- **[⬅️ Requirements](../01_REQUIREMENTS/README.md)** | **[📋 Main Assignment](../README.md)** | **[➡️ UI Mockups](02_UI_MOCKUPS.md)**

## 🏗️ Architecture Overview

Campus Voice follows a traditional three-tier architecture pattern that separates concerns and provides scalability.

### 📚 **Related Documents:**
- **[📋 Project Requirements](../01_REQUIREMENTS/README.md)** - What we're building
- **[🖼️ UI Mockups](02_UI_MOCKUPS.md)** - User interface design
- **[🔌 API Design](03_API_DESIGN.md)** - Backend API specifications
- **[🗄️ Database Schema](../03_DATABASE/01_SCHEMA_DESIGN.md)** - Data structure

## 📊 High-Level Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Presentation  │    │    Business     │    │      Data       │
│      Layer      │    │     Logic       │    │     Layer       │
│   (React.js)    │◄──►│   (Express.js)  │◄──►│    (MySQL)      │
│                 │    │                 │    │                 │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## 🎯 Design Principles

### 1. Separation of Concerns
- **Frontend (React)**: User interface and user experience
- **Backend (Express)**: Business logic and API endpoints
- **Database (MySQL)**: Data persistence and relationships

### 2. RESTful API Design
- Clear, predictable URL patterns
- Proper HTTP methods (GET, POST, PUT, DELETE)
- Consistent response formats
- Appropriate status codes

### 3. Component-Based Architecture
- Reusable React components
- Modular backend services
- Clear separation between routes, services, and data access

## 🔧 Technology Stack

### Frontend Stack
```
React.js v18+
├── React Router DOM (routing)
├── Axios (HTTP client)
├── Custom CSS (styling)
└── JavaScript ES6+ (language)
```

### Backend Stack
```
Node.js v14+
├── Express.js (web framework)
├── MySQL2 (database driver)
├── CORS (cross-origin requests)
├── Body-parser (request parsing)
└── dotenv (environment variables)
```

### Database Stack
```
MySQL v8+
├── Relational database
├── ACID compliance
├── Foreign key constraints
└── Indexing for performance
```

## 📁 Project Structure

```
campus-voice/
├── frontend/                 # React application
│   ├── public/              # Static assets
│   ├── src/
│   │   ├── components/      # Reusable components
│   │   ├── pages/          # Page components
│   │   ├── services/       # API service layer
│   │   ├── styles/         # CSS files
│   │   └── App.js          # Main app component
│   └── package.json
│
├── backend/                 # Express application
│   ├── src/
│   │   ├── routes/         # API route handlers
│   │   ├── services/       # Business logic
│   │   ├── config/         # Configuration files
│   │   └── server.js       # Main server file
│   └── package.json
│
└── database/               # Database scripts
    ├── schema.sql          # Table definitions
    ├── sample-data.sql     # Test data
    └── migrations/         # Database migrations
```

## 🔄 Data Flow

### 1. User Interaction Flow
```
User Action → React Component → API Service → Express Route → Service Layer → Database
                    ↑                                                              ↓
User Interface ← React State ← HTTP Response ← JSON Response ← Query Result ← MySQL
```

### 2. Component Communication
```
App.js
├── Sidebar (Navigation)
├── MainContent
│   ├── Reviews Page
│   │   ├── ReviewList Component
│   │   ├── ReviewCard Component
│   │   └── ReviewForm Component
│   ├── Complaints Page
│   │   ├── ComplaintList Component
│   │   ├── ComplaintCard Component
│   │   └── ComplaintForm Component
│   └── Profile Page
│       ├── ProfileView Component
│       └── ProfileEdit Component
```

## 🌐 API Architecture

### RESTful Endpoints Pattern
```
/api/[resource]/[id]/[action]

Examples:
GET    /api/reviews           # Get all reviews
POST   /api/reviews           # Create review
GET    /api/reviews/123       # Get specific review
PUT    /api/reviews/123       # Update review
DELETE /api/reviews/123       # Delete review
```

### Service Layer Pattern
```
Route Handler → Service Layer → Data Access
     ↑              ↑              ↑
   HTTP            Business      Database
 Requests          Logic         Queries
```

## 🔒 Security Considerations

### Input Validation
- Server-side validation for all inputs
- SQL injection prevention
- XSS protection through input sanitization

### CORS Configuration
- Controlled cross-origin resource sharing
- Whitelist specific domains

### Error Handling
- Consistent error response format
- No sensitive information in error messages
- Proper HTTP status codes

## 📊 Database Design Principles

### Normalization
- Third Normal Form (3NF) compliance
- Elimination of data redundancy
- Proper foreign key relationships

### Indexing Strategy
- Primary keys on all tables
- Indexes on frequently queried columns
- Foreign key indexes for performance

### Data Integrity
- Foreign key constraints
- NOT NULL constraints where appropriate
- CHECK constraints for data validation

## 🚀 Deployment Architecture

### Development Environment
```
Local Machine
├── React Dev Server (Port 3000)
├── Express Server (Port 5000)
└── MySQL Database (Port 3306)
```

### Production Environment (Future)
```
Frontend: Static hosting (Vercel/Netlify)
Backend: Cloud hosting (Heroku/Railway)
Database: Managed database (AWS RDS/PlanetScale)
```

## 📈 Scalability Considerations

### Horizontal Scaling Options
- Multiple backend instances behind load balancer
- Database read replicas for read-heavy workloads
- CDN for static asset delivery

### Caching Strategy
- Browser caching for static assets
- API response caching (future enhancement)
- Database query optimization

## 🔧 Development Workflow

### Git Workflow
```
main branch (production-ready)
├── develop branch (integration)
│   ├── feature/reviews-crud
│   ├── feature/complaints-system
│   └── feature/profile-management
```

### Testing Strategy
- Unit tests for service layer
- Integration tests for API endpoints
- Component tests for React components
- End-to-end testing for critical paths

## 📝 Architecture Decision Records (ADRs)

### ADR-001: Three-Tier Architecture
**Status**: Accepted  
**Decision**: Use traditional three-tier architecture  
**Rationale**: Clear separation of concerns, easy to understand and maintain  

### ADR-002: MySQL Database
**Status**: Accepted  
**Decision**: Use MySQL as primary database  
**Rationale**: Strong ACID compliance, excellent for relational data, widely supported  

### ADR-003: RESTful API Design
**Status**: Accepted  
**Decision**: Follow REST principles for API design  
**Rationale**: Industry standard, predictable patterns, excellent tooling support  

### ADR-004: Component-Based Frontend
**Status**: Accepted  
**Decision**: Use React functional components with hooks  
**Rationale**: Modern React patterns, better performance, easier testing  

## 🔄 Future Enhancements

### Microservices Migration
- Split backend into smaller services
- Reviews service, Complaints service, Profile service
- API Gateway for routing

### Real-time Features
- WebSocket integration for live updates
- Server-sent events for notifications

### Advanced Caching
- Redis for session storage
- CDN integration for global distribution

---

## 🧭 Implementation Guide

### **📋 Next Steps:**
1. **[🗄️ Design Database Schema](../03_DATABASE/01_SCHEMA_DESIGN.md)** - Plan data structure
2. **[🚀 Setup Backend Server](../04_BACKEND/01_SETUP.md)** - Configure Express.js
3. **[⚛️ Setup React Frontend](../05_FRONTEND/01_SETUP.md)** - Create user interface
4. **[📅 Follow Development Timeline](../timeline/week-01.md)** - Start building

### **📚 Additional Resources:**
- **[🔌 API Design Specifications](03_API_DESIGN.md)** - RESTful API details
- **[🖼️ UI Mockups and Design](02_UI_MOCKUPS.md)** - Interface specifications
- **[📚 Learning Resources](../RESOURCES/README.md)** - Study materials and tutorials

**Note**: This architecture provides a solid foundation for the Campus Voice application while allowing for future growth and enhancements.