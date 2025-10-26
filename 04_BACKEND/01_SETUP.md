# Backend Setup Guide - Campus Voice

## 🧭 Navigation
- **[⬅️ Database Setup](../03_DATABASE/02_SETUP_GUIDE.md)** | **[📋 Main Assignment](../README.md)** | **[➡️ Frontend Setup](../05_FRONTEND/01_SETUP.md)**

## 🎯 Overview

This guide will help you set up the Express.js backend server for the Campus Voice application, including database connectivity, project structure, and basic server configuration.

### 📚 **Before You Start:**
- **[🗄️ Database Setup Guide](../03_DATABASE/02_SETUP_GUIDE.md)** - Set up MySQL first
- **[🎨 System Architecture](../02_DESIGN/01_ARCHITECTURE.md)** - Understand the overall design
- **[🔌 API Design](../02_DESIGN/03_API_DESIGN.md)** - Review API specifications
- **[📅 Week 3 Timeline](../timeline/week-03.md)** - Follow daily backend tasks

## 📋 Prerequisites

- Node.js 14+ installed
- npm or yarn package manager
- MySQL database set up (see **[🗄️ Database Setup Guide](../03_DATABASE/02_SETUP_GUIDE.md)**)
- Code editor (VS Code recommended)

## 🚀 Project Initialization

### 1. Create Backend Directory

```bash
# Navigate to your project root
cd campus-voice

# Create backend directory
mkdir backend
cd backend

# Initialize npm project
npm init -y
```

### 2. Install Dependencies

```bash
# Core dependencies
npm install express mysql2 cors dotenv body-parser

# Development dependencies
npm install --save-dev nodemon eslint prettier
```

### 3. Update package.json

```json
{
  "name": "campus-voice-backend",
  "version": "1.0.0",
  "description": "Backend API for Campus Voice application",
  "main": "src/server.js",
  "scripts": {
    "start": "node src/server.js",
    "dev": "nodemon src/server.js",
    "lint": "eslint src/",
    "lint:fix": "eslint src/ --fix",
    "test": "echo \"No tests yet\" && exit 0"
  },
  "keywords": ["express", "mysql", "rest-api", "campus-voice"],
  "author": "Your Name",
  "license": "MIT",
  "dependencies": {
    "express": "^4.18.2",
    "mysql2": "^3.6.0",
    "cors": "^2.8.5",
    "dotenv": "^16.3.1",
    "body-parser": "^1.20.2"
  },
  "devDependencies": {
    "nodemon": "^3.0.1",
    "eslint": "^8.45.0",
    "prettier": "^3.0.0"
  }
}
```

## 📁 Project Structure

Create the following directory structure:

```
backend/
├── src/
│   ├── config/
│   │   └── database.js          # Database configuration
│   ├── routes/
│   │   ├── reviews.js           # Reviews routes
│   │   ├── complaints.js        # Complaints routes
│   │   └── profiles.js          # Profiles routes
│   ├── services/
│   │   ├── reviewsService.js    # Reviews business logic
│   │   ├── complaintsService.js # Complaints business logic
│   │   └── profilesService.js   # Profiles business logic
│   ├── middleware/
│   │   ├── errorHandler.js      # Error handling middleware
│   │   └── logger.js            # Request logging
│   ├── utils/
│   │   └── helpers.js           # Utility functions
│   └── server.js                # Main server file
├── .env                         # Environment variables
├── .env.example                 # Environment template
├── .gitignore                   # Git ignore rules
├── package.json                 # Dependencies
└── README.md                    # Backend documentation
```

Create directories:
```bash
mkdir -p src/{config,routes,services,middleware,utils}
```

## ⚙️ Configuration Files

### 1. Environment Variables (.env)

```env
# Server Configuration
PORT=5000
NODE_ENV=development

# Database Configuration
DB_HOST=localhost
DB_PORT=3306
DB_NAME=campus_voice
DB_USER=campusvoice
DB_PASSWORD=secure_password_123

# CORS Configuration
FRONTEND_URL=http://localhost:3000

# Logging
LOG_LEVEL=info
```

### 2. Environment Template (.env.example)

```env
# Server Configuration
PORT=5000
NODE_ENV=development

# Database Configuration
DB_HOST=localhost
DB_PORT=3306
DB_NAME=campus_voice
DB_USER=your_db_user
DB_PASSWORD=your_db_password

# CORS Configuration
FRONTEND_URL=http://localhost:3000

# Logging
LOG_LEVEL=info
```

### 3. Git Ignore (.gitignore)

```gitignore
# Dependencies
node_modules/
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# Environment variables
.env

# Logs
logs/
*.log

# Runtime data
pids/
*.pid
*.seed
*.pid.lock

# Coverage directory used by tools like istanbul
coverage/

# OS generated files
.DS_Store
.DS_Store?
._*
.Spotlight-V100
.Trashes
ehthumbs.db
Thumbs.db

# IDE files
.vscode/
.idea/
*.swp
*.swo
*~
```

## 🗃️ Database Configuration

### src/config/database.js

```javascript
const mysql = require('mysql2');
require('dotenv').config();

// Database configuration
const dbConfig = {
  host: process.env.DB_HOST || 'localhost',
  port: process.env.DB_PORT || 3306,
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'campus_voice',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
};

// Create connection pool
const pool = mysql.createPool(dbConfig);

// Get promisified pool for async/await
const promisePool = pool.promise();

// Test database connection
const testConnection = async () => {
  try {
    const [rows] = await promisePool.execute('SELECT 1 as test');
    console.log('✅ Database connected successfully');
    return true;
  } catch (error) {
    console.error('❌ Database connection failed:', error.message);
    return false;
  }
};

module.exports = {
  pool,
  promisePool,
  testConnection
};
```

## 🖥️ Main Server File

### src/server.js

```javascript
const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
require('dotenv').config();

// Import database connection
const { testConnection } = require('./config/database');

// Import routes
const reviewsRoutes = require('./routes/reviews');
const complaintsRoutes = require('./routes/complaints');
const profilesRoutes = require('./routes/profiles');

// Import middleware
const errorHandler = require('./middleware/errorHandler');
const logger = require('./middleware/logger');

// Create Express app
const app = express();
const PORT = process.env.PORT || 5000;

// Middleware
app.use(cors({
  origin: process.env.FRONTEND_URL || 'http://localhost:3000',
  credentials: true
}));

app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));

// Custom middleware
app.use(logger);

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({
    success: true,
    message: 'Campus Voice API is running',
    timestamp: new Date().toISOString(),
    environment: process.env.NODE_ENV
  });
});

// API routes
app.use('/api/reviews', reviewsRoutes);
app.use('/api/complaints', complaintsRoutes);
app.use('/api/profiles', profilesRoutes);

// 404 handler
app.use('*', (req, res) => {
  res.status(404).json({
    success: false,
    error: {
      code: 'ROUTE_NOT_FOUND',
      message: `Route ${req.originalUrl} not found`
    },
    timestamp: new Date().toISOString()
  });
});

// Error handling middleware (must be last)
app.use(errorHandler);

// Start server
const startServer = async () => {
  try {
    // Test database connection
    const dbConnected = await testConnection();
    
    if (!dbConnected) {
      console.error('Failed to connect to database. Exiting...');
      process.exit(1);
    }

    // Start listening
    app.listen(PORT, () => {
      console.log(`🚀 Campus Voice API running on port ${PORT}`);
      console.log(`📊 Environment: ${process.env.NODE_ENV}`);
      console.log(`🌐 Health check: http://localhost:${PORT}/health`);
    });

  } catch (error) {
    console.error('Failed to start server:', error);
    process.exit(1);
  }
};

// Handle graceful shutdown
process.on('SIGTERM', () => {
  console.log('SIGTERM received. Shutting down gracefully...');
  process.exit(0);
});

process.on('SIGINT', () => {
  console.log('SIGINT received. Shutting down gracefully...');
  process.exit(0);
});

// Start the server
startServer();

module.exports = app;
```

## 🛠️ Middleware Setup

### src/middleware/logger.js

```javascript
const logger = (req, res, next) => {
  const timestamp = new Date().toISOString();
  const method = req.method;
  const url = req.originalUrl;
  const ip = req.ip || req.connection.remoteAddress;

  console.log(`[${timestamp}] ${method} ${url} - ${ip}`);

  // Log response time
  const start = Date.now();
  res.on('finish', () => {
    const duration = Date.now() - start;
    console.log(`[${timestamp}] ${method} ${url} - ${res.statusCode} - ${duration}ms`);
  });

  next();
};

module.exports = logger;
```

### src/middleware/errorHandler.js

```javascript
const errorHandler = (err, req, res, next) => {
  console.error('Error:', err);

  // Default error response
  let status = 500;
  let response = {
    success: false,
    error: {
      code: 'INTERNAL_ERROR',
      message: 'Internal server error'
    },
    timestamp: new Date().toISOString()
  };

  // Handle specific error types
  if (err.code === 'ER_DUP_ENTRY') {
    status = 409;
    response.error = {
      code: 'DUPLICATE_ENTRY',
      message: 'Resource already exists'
    };
  } else if (err.code === 'ER_NO_REFERENCED_ROW_2') {
    status = 400;
    response.error = {
      code: 'INVALID_REFERENCE',
      message: 'Referenced resource does not exist'
    };
  } else if (err.name === 'ValidationError') {
    status = 400;
    response.error = {
      code: 'VALIDATION_ERROR',
      message: err.message
    };
  }

  // Don't expose internal errors in production
  if (process.env.NODE_ENV === 'production') {
    delete err.stack;
  } else {
    response.error.stack = err.stack;
  }

  res.status(status).json(response);
};

module.exports = errorHandler;
```

## 🧪 Testing the Setup

### 1. Start Development Server

```bash
# Install dependencies (if not done already)
npm install

# Start development server
npm run dev
```

### 2. Test Health Endpoint

```bash
# Using curl
curl http://localhost:5000/health

# Using browser
# Navigate to http://localhost:5000/health
```

Expected response:
```json
{
  "success": true,
  "message": "Campus Voice API is running",
  "timestamp": "2025-10-26T10:30:00.000Z",
  "environment": "development"
}
```

### 3. Test Database Connection

Check console output for:
```
✅ Database connected successfully
🚀 Campus Voice API running on port 5000
📊 Environment: development
🌐 Health check: http://localhost:5000/health
```

## 📝 Next Steps

1. **Create Service Layer** - Implement business logic in services
2. **Build API Routes** - Create REST endpoints for each resource
3. **Add Validation** - Implement input validation
4. **Write Tests** - Add unit and integration tests
5. **API Documentation** - Document all endpoints

## 🔧 Development Commands

```bash
# Start development server with auto-restart
npm run dev

# Start production server
npm start

# Run linting
npm run lint

# Fix linting issues automatically
npm run lint:fix

# Run tests (when implemented)
npm test
```

## 🛟 Troubleshooting

### Common Issues

1. **Port Already in Use**
   ```
   Error: listen EADDRINUSE :::5000
   ```
   Solution: Change PORT in .env or kill existing process

2. **Database Connection Failed**
   ```
   ❌ Database connection failed: Access denied
   ```
   Solution: Check database credentials in .env

3. **Module Not Found**
   ```
   Error: Cannot find module 'express'
   ```
   Solution: Run `npm install`

---

## 🧭 What's Next?

### **📋 Backend Development Roadmap:**
1. **[🔌 Study API Design](../02_DESIGN/03_API_DESIGN.md)** - Understand endpoint specifications
2. **[🧪 API Testing Guide](../06_INTEGRATION/01_API_TESTING.md)** - Learn how to test your APIs
3. **[📅 Week 4 Timeline](../timeline/week-04.md)** - Continue backend development
4. **[⚛️ Frontend Setup](../05_FRONTEND/01_SETUP.md)** - Connect frontend to your APIs

### **📚 Additional Resources:**
- **[📚 Node.js Learning Resources](../RESOURCES/README.md#nodejs--express-resources)** - Study materials
- **[🧪 Testing Strategies](../07_TESTING/01_UNIT_TESTS.md)** - Backend testing approaches
- **[📊 Evaluation Criteria](../09_EVALUATION/01_RUBRIC.md)** - How backend work is graded

### **🛟 Need Help?**
- **Common issues?** Check troubleshooting section above
- **Want examples?** Review the **[📚 Learning Resources](../RESOURCES/README.md)** 
- **Stuck on concepts?** Follow the **[📅 Week 3 Timeline](../timeline/week-03.md)** for daily guidance

**Next Step**: Build your first API endpoints and connect to the database!