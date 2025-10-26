# Frontend Setup Guide - Campus Voice

## 🧭 Navigation
- **[⬅️ Backend Setup](../04_BACKEND/01_SETUP.md)** | **[📋 Main Assignment](../README.md)** | **[➡️ Layout Components](02_LAYOUT.md)**

## 🎯 Overview

This guide will help you set up the React.js frontend for the Campus Voice application, including project initialization, dependency installation, and basic structure setup.

### 📚 **Before You Start:**
- **[🚀 Backend Setup](../04_BACKEND/01_SETUP.md)** - Backend server should be running
- **[🖼️ UI Mockups](../02_DESIGN/02_UI_MOCKUPS.md)** - Review interface design
- **[🔌 API Design](../02_DESIGN/03_API_DESIGN.md)** - Understand API endpoints
- **[📅 Week 5 Timeline](../timeline/week-05.md)** - Follow daily frontend tasks

## 📋 Prerequisites

- Node.js 14+ installed
- npm or yarn package manager
- Backend server set up and running (see **[🚀 Backend Setup](../04_BACKEND/01_SETUP.md)**)
- Code editor (VS Code recommended)

## 🚀 Project Initialization

### 1. Create React App

```bash
# Navigate to your project root
cd campus-voice

# Create React app
npx create-react-app frontend
cd frontend

# Start development server to test
npm start
```

### 2. Install Additional Dependencies

```bash
# Core dependencies
npm install axios react-router-dom

# Development dependencies (optional but recommended)
npm install --save-dev prettier eslint-config-prettier
```

### 3. Update package.json

Add proxy configuration and scripts:

```json
{
  "name": "campus-voice-frontend",
  "version": "1.0.0",
  "private": true,
  "proxy": "http://localhost:5000",
  "dependencies": {
    "@testing-library/jest-dom": "^5.16.4",
    "@testing-library/react": "^13.3.0",
    "@testing-library/user-event": "^13.5.0",
    "axios": "^1.5.0",
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-router-dom": "^6.15.0",
    "react-scripts": "5.0.1",
    "web-vitals": "^2.1.4"
  },
  "scripts": {
    "start": "react-scripts start",
    "build": "react-scripts build",
    "test": "react-scripts test",
    "eject": "react-scripts eject",
    "lint": "eslint src/",
    "lint:fix": "eslint src/ --fix",
    "format": "prettier --write src/"
  },
  "eslintConfig": {
    "extends": [
      "react-app",
      "react-app/jest",
      "prettier"
    ]
  },
  "browserslist": {
    "production": [
      ">0.2%",
      "not dead",
      "not op_mini all"
    ],
    "development": [
      "last 1 chrome version",
      "last 1 firefox version",
      "last 1 safari version"
    ]
  },
  "devDependencies": {
    "prettier": "^3.0.0",
    "eslint-config-prettier": "^9.0.0"
  }
}
```

## 📁 Project Structure

Create the following directory structure:

```
frontend/
├── public/
│   ├── index.html
│   ├── favicon.ico
│   └── manifest.json
├── src/
│   ├── components/           # Reusable components
│   │   ├── Sidebar.js
│   │   ├── MainContent.js
│   │   ├── ReviewCard.js
│   │   ├── ComplaintCard.js
│   │   └── LoadingSpinner.js
│   ├── pages/               # Page components
│   │   ├── Reviews.js
│   │   ├── Complaints.js
│   │   └── Profile.js
│   ├── services/            # API service layer
│   │   └── api.js
│   ├── styles/              # CSS files
│   │   ├── components/
│   │   └── pages/
│   ├── utils/               # Utility functions
│   │   └── helpers.js
│   ├── App.js               # Main app component
│   ├── App.css              # App styles
│   ├── index.js             # Entry point
│   └── index.css            # Global styles
├── .env                     # Environment variables
├── .env.example             # Environment template
├── .gitignore               # Git ignore rules
├── package.json             # Dependencies
└── README.md                # Frontend documentation
```

Create directories:
```bash
mkdir -p src/{components,pages,services,styles/components,styles/pages,utils}
```

## ⚙️ Configuration Files

### 1. Environment Variables (.env)

```env
# API Configuration
REACT_APP_API_URL=http://localhost:5000/api
REACT_APP_API_TIMEOUT=10000

# App Configuration
REACT_APP_NAME=Campus Voice
REACT_APP_VERSION=1.0.0

# Development
REACT_APP_DEBUG=true
```

### 2. Environment Template (.env.example)

```env
# API Configuration
REACT_APP_API_URL=http://localhost:5000/api
REACT_APP_API_TIMEOUT=10000

# App Configuration
REACT_APP_NAME=Campus Voice
REACT_APP_VERSION=1.0.0

# Development
REACT_APP_DEBUG=false
```

### 3. Prettier Configuration (.prettierrc)

```json
{
  "semi": true,
  "trailingComma": "es5",
  "singleQuote": true,
  "printWidth": 80,
  "tabWidth": 2,
  "useTabs": false
}
```

## 🎨 Global Styles Setup

### src/index.css (Twitter-inspired Dark Theme)

```css
/* Reset and Base Styles */
* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

:root {
  /* Color Palette */
  --black: #000000;
  --white: #ffffff;
  --twitter-blue: #1d9bf0;
  --gray-900: #16181c;
  --gray-800: #2f3336;
  --gray-700: #3e4042;
  --gray-600: #8b949e;
  --gray-500: #71767b;
  
  /* Status Colors */
  --green: #00ba7c;
  --yellow: #ffd400;
  --orange: #ff7a00;
  --red: #f91880;
  
  /* Spacing */
  --space-1: 4px;
  --space-2: 8px;
  --space-3: 12px;
  --space-4: 16px;
  --space-5: 20px;
  --space-6: 24px;
  --space-8: 32px;
  
  /* Typography */
  --font-size-xs: 12px;
  --font-size-sm: 14px;
  --font-size-base: 16px;
  --font-size-lg: 18px;
  --font-size-xl: 20px;
  --font-size-2xl: 24px;
}

body {
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;
  font-size: var(--font-size-base);
  line-height: 1.4;
  color: var(--white);
  background-color: var(--black);
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
}

/* Remove default button styles */
button {
  border: none;
  background: none;
  font-family: inherit;
  cursor: pointer;
}

/* Remove default link styles */
a {
  color: inherit;
  text-decoration: none;
}

/* Utility Classes */
.flex {
  display: flex;
}

.flex-col {
  flex-direction: column;
}

.items-center {
  align-items: center;
}

.justify-center {
  justify-content: center;
}

.justify-between {
  justify-content: space-between;
}

.text-center {
  text-align: center;
}

.text-sm {
  font-size: var(--font-size-sm);
}

.text-lg {
  font-size: var(--font-size-lg);
}

.text-xl {
  font-size: var(--font-size-xl);
}

.font-bold {
  font-weight: bold;
}

.text-gray {
  color: var(--gray-600);
}

.text-blue {
  color: var(--twitter-blue);
}

.mb-2 {
  margin-bottom: var(--space-2);
}

.mb-4 {
  margin-bottom: var(--space-4);
}

.p-2 {
  padding: var(--space-2);
}

.p-4 {
  padding: var(--space-4);
}

.rounded {
  border-radius: 8px;
}

.border {
  border: 1px solid var(--gray-800);
}

/* Component Base Styles */
.btn {
  padding: var(--space-3) var(--space-4);
  border-radius: 20px;
  font-weight: bold;
  transition: all 0.2s ease;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-size: var(--font-size-sm);
}

.btn:hover {
  transform: translateY(-1px);
}

.btn-primary {
  background-color: var(--twitter-blue);
  color: var(--white);
}

.btn-primary:hover {
  background-color: #1a8cd8;
}

.btn-secondary {
  background-color: transparent;
  color: var(--white);
  border: 1px solid var(--gray-800);
}

.btn-secondary:hover {
  background-color: var(--gray-900);
}

/* Input Styles */
.input {
  width: 100%;
  padding: var(--space-3) var(--space-4);
  border: 1px solid var(--gray-800);
  border-radius: 8px;
  background-color: var(--black);
  color: var(--white);
  font-size: var(--font-size-base);
  transition: border-color 0.2s ease;
}

.input:focus {
  outline: none;
  border-color: var(--twitter-blue);
}

.input::placeholder {
  color: var(--gray-600);
}

/* Card Styles */
.card {
  background-color: var(--black);
  border: 1px solid var(--gray-800);
  border-radius: 8px;
  transition: all 0.2s ease;
}

.card:hover {
  background-color: rgba(255, 255, 255, 0.03);
  border-color: var(--gray-700);
}

/* Loading Spinner */
.spinner {
  width: 20px;
  height: 20px;
  border: 2px solid var(--gray-800);
  border-top: 2px solid var(--twitter-blue);
  border-radius: 50%;
  animation: spin 1s linear infinite;
}

@keyframes spin {
  0% { transform: rotate(0deg); }
  100% { transform: rotate(360deg); }
}

/* Responsive Design */
@media (max-width: 768px) {
  .text-xl {
    font-size: var(--font-size-lg);
  }
  
  .text-lg {
    font-size: var(--font-size-base);
  }
  
  .btn {
    padding: var(--space-2) var(--space-3);
    font-size: var(--font-size-xs);
  }
}

/* Accessibility */
@media (prefers-reduced-motion: reduce) {
  * {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
  }
}

/* Focus Styles for Accessibility */
button:focus-visible,
input:focus-visible,
a:focus-visible {
  outline: 2px solid var(--twitter-blue);
  outline-offset: 2px;
}
```

## 🔌 API Service Setup

### src/services/api.js

```javascript
import axios from 'axios';

// Create axios instance with base configuration
const api = axios.create({
  baseURL: process.env.REACT_APP_API_URL || 'http://localhost:5000/api',
  timeout: parseInt(process.env.REACT_APP_API_TIMEOUT) || 10000,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Request interceptor for logging
api.interceptors.request.use(
  (config) => {
    if (process.env.REACT_APP_DEBUG === 'true') {
      console.log('API Request:', config.method?.toUpperCase(), config.url);
    }
    return config;
  },
  (error) => {
    console.error('API Request Error:', error);
    return Promise.reject(error);
  }
);

// Response interceptor for error handling
api.interceptors.response.use(
  (response) => {
    if (process.env.REACT_APP_DEBUG === 'true') {
      console.log('API Response:', response.status, response.data);
    }
    return response;
  },
  (error) => {
    console.error('API Response Error:', error.response?.data || error.message);
    return Promise.reject(error);
  }
);

// Reviews API
export const reviewsAPI = {
  // Get all reviews
  getAll: (params = {}) => {
    return api.get('/reviews', { params });
  },
  
  // Get single review
  getById: (id) => {
    return api.get(`/reviews/${id}`);
  },
  
  // Create new review
  create: (reviewData) => {
    return api.post('/reviews', reviewData);
  },
  
  // Update review
  update: (id, reviewData) => {
    return api.put(`/reviews/${id}`, reviewData);
  },
  
  // Delete review
  delete: (id) => {
    return api.delete(`/reviews/${id}`);
  }
};

// Complaints API
export const complaintsAPI = {
  // Get all complaints
  getAll: (params = {}) => {
    return api.get('/complaints', { params });
  },
  
  // Get single complaint
  getById: (id) => {
    return api.get(`/complaints/${id}`);
  },
  
  // Create new complaint
  create: (complaintData) => {
    return api.post('/complaints', complaintData);
  },
  
  // Update complaint
  update: (id, complaintData) => {
    return api.put(`/complaints/${id}`, complaintData);
  },
  
  // Delete complaint
  delete: (id) => {
    return api.delete(`/complaints/${id}`);
  }
};

// Profiles API
export const profilesAPI = {
  // Get all profiles
  getAll: () => {
    return api.get('/profiles');
  },
  
  // Get single profile
  getById: (id) => {
    return api.get(`/profiles/${id}`);
  },
  
  // Create new profile
  create: (profileData) => {
    return api.post('/profiles', profileData);
  },
  
  // Update profile
  update: (id, profileData) => {
    return api.put(`/profiles/${id}`, profileData);
  },
  
  // Delete profile
  delete: (id) => {
    return api.delete(`/profiles/${id}`);
  }
};

// Utility functions
export const handleApiError = (error) => {
  if (error.response) {
    // Server responded with error status
    return {
      message: error.response.data?.error?.message || 'Server error occurred',
      status: error.response.status,
      data: error.response.data
    };
  } else if (error.request) {
    // Request was made but no response received
    return {
      message: 'No response from server. Please check your connection.',
      status: 0,
      data: null
    };
  } else {
    // Something else happened
    return {
      message: error.message || 'An unexpected error occurred',
      status: 0,
      data: null
    };
  }
};

export default api;
```

## 🏗️ Main App Component

### src/App.js

```jsx
import React from 'react';
import { BrowserRouter as Router, Routes, Route } from 'react-router-dom';
import './App.css';

// Import components (to be created)
import Sidebar from './components/Sidebar';
import MainContent from './components/MainContent';
import Reviews from './pages/Reviews';
import Complaints from './pages/Complaints';
import Profile from './pages/Profile';

function App() {
  return (
    <Router>
      <div className="app">
        <Sidebar />
        <MainContent>
          <Routes>
            <Route path="/" element={<Reviews />} />
            <Route path="/reviews" element={<Reviews />} />
            <Route path="/complaints" element={<Complaints />} />
            <Route path="/profile" element={<Profile />} />
          </Routes>
        </MainContent>
      </div>
    </Router>
  );
}

export default App;
```

### src/App.css

```css
.app {
  display: flex;
  min-height: 100vh;
  background-color: var(--black);
}

/* Responsive layout */
@media (max-width: 768px) {
  .app {
    flex-direction: column;
  }
}
```

## 🧪 Testing the Setup

### 1. Start Development Server

```bash
# Install dependencies (if not done already)
npm install

# Start development server
npm start
```

The app should open at `http://localhost:3000`

### 2. Test API Connection

Create a simple test component to verify API connectivity:

```jsx
// src/components/ApiTest.js
import React, { useEffect, useState } from 'react';
import { reviewsAPI } from '../services/api';

const ApiTest = () => {
  const [status, setStatus] = useState('Testing...');

  useEffect(() => {
    const testApi = async () => {
      try {
        const response = await reviewsAPI.getAll();
        setStatus('✅ API Connected Successfully');
        console.log('API Response:', response.data);
      } catch (error) {
        setStatus('❌ API Connection Failed');
        console.error('API Error:', error);
      }
    };

    testApi();
  }, []);

  return (
    <div style={{ padding: '20px', color: 'white' }}>
      <h2>API Connection Test</h2>
      <p>{status}</p>
    </div>
  );
};

export default ApiTest;
```

## 📝 Next Steps

1. **Create Layout Components** - Build Sidebar and MainContent
2. **Implement Page Components** - Create Reviews, Complaints, Profile pages
3. **Add Styling** - Apply Twitter-inspired design
4. **Connect to API** - Integrate with backend endpoints
5. **Add Routing** - Implement navigation between pages

## 🔧 Development Commands

```bash
# Start development server
npm start

# Build for production
npm run build

# Run tests
npm test

# Run linting
npm run lint

# Fix linting issues
npm run lint:fix

# Format code with Prettier
npm run format
```

## 🛟 Troubleshooting

### Common Issues

1. **Proxy Not Working**
   ```
   Error: ECONNREFUSED 127.0.0.1:5000
   ```
   Solution: Ensure backend server is running on port 5000

2. **CORS Errors**
   ```
   Access to fetch blocked by CORS policy
   ```
   Solution: Check backend CORS configuration

3. **Module Not Found**
   ```
   Module not found: Can't resolve 'axios'
   ```
   Solution: Run `npm install axios`

### Hot Reload Issues

If hot reload isn't working:
```bash
# Clear npm cache
npm start -- --reset-cache

# Or restart development server
npm start
```

---

## 🧭 What's Next?

### **📋 Frontend Development Roadmap:**
1. **[📱 Build Layout Components](02_LAYOUT.md)** - Create app structure and navigation
2. **[🧩 Create UI Components](03_COMPONENTS.md)** - Build reusable components  
3. **[📄 Implement Pages](04_PAGES.md)** - Create main application pages
4. **[🔗 API Integration](05_INTEGRATION.md)** - Connect to backend services

### **📚 Study Materials:**
- **[🖼️ UI Mockups](../02_DESIGN/02_UI_MOCKUPS.md)** - Interface design reference
- **[📚 React Learning Resources](../RESOURCES/README.md#reactjs-resources)** - Tutorials and guides
- **[📅 Week 5-6 Timeline](../timeline/week-05.md)** - Daily frontend development tasks

### **🛟 Need Help?**
- **Common issues?** Check troubleshooting section above
- **Want examples?** Review the **[📚 Learning Resources](../RESOURCES/README.md)**
- **Stuck on concepts?** Follow the **[📅 Week 5 Timeline](../timeline/week-05.md)** for guidance

**Next Step**: **[📱 Build Layout Components](02_LAYOUT.md)** - Create the main application structure!