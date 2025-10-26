# Layout Components - Campus Voice Frontend

## 🎯 Overview

This guide covers creating the main layout components for the Campus Voice application, including the Twitter-inspired sidebar navigation and main content area.

## 📁 Component Structure

```
src/components/
├── Sidebar.js               # Left navigation sidebar
├── MainContent.js          # Main content wrapper
├── LoadingSpinner.js       # Loading component
└── styles/
    ├── Sidebar.css
    ├── MainContent.css
    └── LoadingSpinner.css
```

## 🔧 Sidebar Component

### src/components/Sidebar.js

```jsx
import React from 'react';
import { NavLink, useLocation } from 'react-router-dom';
import './styles/Sidebar.css';

const Sidebar = () => {
  const location = useLocation();

  const navItems = [
    {
      path: '/reviews',
      name: 'Reviews',
      icon: '⭐',
      description: 'Campus feedback and reviews'
    },
    {
      path: '/complaints',
      name: 'Complaints',
      icon: '📢',
      description: 'Issues and complaints'
    },
    {
      path: '/profile',
      name: 'Profile',
      icon: '👤',
      description: 'Your profile and posts'
    }
  ];

  return (
    <div className="sidebar">
      {/* Logo Section */}
      <div className="sidebar-header">
        <div className="logo">
          <span className="logo-icon">🎓</span>
          <span className="logo-text">Campus Voice</span>
        </div>
      </div>

      {/* Navigation */}
      <nav className="sidebar-nav">
        {navItems.map((item) => (
          <NavLink
            key={item.path}
            to={item.path}
            className={({ isActive }) =>
              `nav-item ${isActive ? 'nav-item-active' : ''}`
            }
          >
            <div className="nav-item-content">
              <span className="nav-icon">{item.icon}</span>
              <div className="nav-text">
                <span className="nav-name">{item.name}</span>
                <span className="nav-description">{item.description}</span>
              </div>
            </div>
          </NavLink>
        ))}
      </nav>

      {/* User Section */}
      <div className="sidebar-footer">
        <div className="user-section">
          <div className="user-avatar">
            <span>👨‍🎓</span>
          </div>
          <div className="user-info">
            <div className="user-name">Student User</div>
            <div className="user-handle">@student</div>
          </div>
          <button className="user-menu-btn">⋯</button>
        </div>
      </div>

      {/* Mobile Menu Toggle */}
      <button className="mobile-menu-toggle">
        <span></span>
        <span></span>
        <span></span>
      </button>
    </div>
  );
};

export default Sidebar;
```

### src/components/styles/Sidebar.css

```css
.sidebar {
  width: 280px;
  height: 100vh;
  background-color: var(--black);
  border-right: 1px solid var(--gray-800);
  display: flex;
  flex-direction: column;
  position: fixed;
  left: 0;
  top: 0;
  z-index: 1000;
  overflow-y: auto;
}

/* Header */
.sidebar-header {
  padding: var(--space-6) var(--space-4);
  border-bottom: 1px solid var(--gray-800);
}

.logo {
  display: flex;
  align-items: center;
  gap: var(--space-3);
}

.logo-icon {
  font-size: var(--font-size-2xl);
}

.logo-text {
  font-size: var(--font-size-xl);
  font-weight: bold;
  color: var(--white);
}

/* Navigation */
.sidebar-nav {
  flex: 1;
  padding: var(--space-4) 0;
}

.nav-item {
  display: block;
  margin: var(--space-1) var(--space-4);
  padding: var(--space-3) var(--space-4);
  border-radius: 12px;
  transition: all 0.2s ease;
  text-decoration: none;
  color: var(--white);
}

.nav-item:hover {
  background-color: var(--gray-900);
}

.nav-item-active {
  background-color: var(--gray-800);
  border: 1px solid var(--gray-700);
}

.nav-item-content {
  display: flex;
  align-items: center;
  gap: var(--space-4);
}

.nav-icon {
  font-size: var(--font-size-xl);
  width: 24px;
  text-align: center;
}

.nav-text {
  display: flex;
  flex-direction: column;
  gap: var(--space-1);
}

.nav-name {
  font-size: var(--font-size-base);
  font-weight: bold;
  color: var(--white);
}

.nav-description {
  font-size: var(--font-size-xs);
  color: var(--gray-600);
}

/* Footer */
.sidebar-footer {
  padding: var(--space-4);
  border-top: 1px solid var(--gray-800);
}

.user-section {
  display: flex;
  align-items: center;
  gap: var(--space-3);
  padding: var(--space-3);
  border-radius: 12px;
  transition: background-color 0.2s ease;
  cursor: pointer;
}

.user-section:hover {
  background-color: var(--gray-900);
}

.user-avatar {
  width: 40px;
  height: 40px;
  border-radius: 50%;
  background-color: var(--gray-800);
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: var(--font-size-lg);
}

.user-info {
  flex: 1;
}

.user-name {
  font-size: var(--font-size-sm);
  font-weight: bold;
  color: var(--white);
}

.user-handle {
  font-size: var(--font-size-xs);
  color: var(--gray-600);
}

.user-menu-btn {
  color: var(--gray-600);
  padding: var(--space-1);
  border-radius: 4px;
  transition: color 0.2s ease;
}

.user-menu-btn:hover {
  color: var(--white);
  background-color: var(--gray-800);
}

/* Mobile Menu Toggle */
.mobile-menu-toggle {
  display: none;
  flex-direction: column;
  position: absolute;
  top: var(--space-4);
  right: var(--space-4);
  width: 24px;
  height: 18px;
  background: none;
  border: none;
  cursor: pointer;
}

.mobile-menu-toggle span {
  display: block;
  width: 100%;
  height: 2px;
  background-color: var(--white);
  margin: 2px 0;
  transition: all 0.3s ease;
}

/* Responsive Design */
@media (max-width: 1024px) {
  .sidebar {
    width: 260px;
  }
  
  .nav-text {
    display: none;
  }
  
  .nav-item-content {
    justify-content: center;
  }
  
  .user-info {
    display: none;
  }
}

@media (max-width: 768px) {
  .sidebar {
    width: 100%;
    height: auto;
    position: relative;
    border-right: none;
    border-bottom: 1px solid var(--gray-800);
  }
  
  .sidebar-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: var(--space-4);
  }
  
  .sidebar-nav {
    display: none;
    position: absolute;
    top: 100%;
    left: 0;
    right: 0;
    background-color: var(--black);
    border-bottom: 1px solid var(--gray-800);
    z-index: 1001;
  }
  
  .sidebar-nav.mobile-open {
    display: block;
  }
  
  .sidebar-footer {
    display: none;
  }
  
  .mobile-menu-toggle {
    display: flex;
  }
  
  .nav-text {
    display: flex;
  }
  
  .nav-item-content {
    justify-content: flex-start;
  }
}

/* Accessibility */
@media (prefers-reduced-motion: reduce) {
  .nav-item,
  .user-section,
  .mobile-menu-toggle span {
    transition: none;
  }
}

/* Focus Styles */
.nav-item:focus-visible,
.user-section:focus-visible,
.mobile-menu-toggle:focus-visible {
  outline: 2px solid var(--twitter-blue);
  outline-offset: 2px;
}
```

## 🖼️ MainContent Component

### src/components/MainContent.js

```jsx
import React from 'react';
import './styles/MainContent.css';

const MainContent = ({ children }) => {
  return (
    <div className="main-content">
      <div className="content-wrapper">
        {children}
      </div>
    </div>
  );
};

export default MainContent;
```

### src/components/styles/MainContent.css

```css
.main-content {
  flex: 1;
  margin-left: 280px;
  min-height: 100vh;
  background-color: var(--black);
}

.content-wrapper {
  max-width: 600px;
  margin: 0 auto;
  border-left: 1px solid var(--gray-800);
  border-right: 1px solid var(--gray-800);
  min-height: 100vh;
  background-color: var(--black);
}

/* Responsive Design */
@media (max-width: 1024px) {
  .main-content {
    margin-left: 260px;
  }
}

@media (max-width: 768px) {
  .main-content {
    margin-left: 0;
    margin-top: 0;
  }
  
  .content-wrapper {
    border-left: none;
    border-right: none;
    max-width: 100%;
  }
}

/* Content Area Styling */
.page-header {
  position: sticky;
  top: 0;
  background-color: rgba(0, 0, 0, 0.9);
  backdrop-filter: blur(12px);
  border-bottom: 1px solid var(--gray-800);
  padding: var(--space-4) var(--space-6);
  z-index: 100;
}

.page-title {
  font-size: var(--font-size-xl);
  font-weight: bold;
  color: var(--white);
  margin: 0;
}

.page-subtitle {
  font-size: var(--font-size-sm);
  color: var(--gray-600);
  margin: var(--space-1) 0 0 0;
}

.content-section {
  padding: var(--space-6);
}

.content-section h2 {
  font-size: var(--font-size-lg);
  font-weight: bold;
  color: var(--white);
  margin-bottom: var(--space-4);
}

.content-section h3 {
  font-size: var(--font-size-base);
  font-weight: bold;
  color: var(--white);
  margin-bottom: var(--space-3);
}

.content-section p {
  color: var(--gray-600);
  line-height: 1.6;
  margin-bottom: var(--space-4);
}

/* Form Styling */
.form-group {
  margin-bottom: var(--space-4);
}

.form-label {
  display: block;
  font-size: var(--font-size-sm);
  font-weight: bold;
  color: var(--white);
  margin-bottom: var(--space-2);
}

.form-input {
  width: 100%;
  padding: var(--space-3) var(--space-4);
  border: 1px solid var(--gray-800);
  border-radius: 8px;
  background-color: var(--black);
  color: var(--white);
  font-size: var(--font-size-base);
  transition: border-color 0.2s ease;
}

.form-input:focus {
  outline: none;
  border-color: var(--twitter-blue);
}

.form-textarea {
  min-height: 120px;
  resize: vertical;
}

.form-error {
  color: var(--red);
  font-size: var(--font-size-xs);
  margin-top: var(--space-1);
}

/* Button Groups */
.button-group {
  display: flex;
  gap: var(--space-3);
  margin-top: var(--space-4);
}

.button-group .btn {
  flex: 1;
}

/* Cards Grid */
.cards-grid {
  display: grid;
  gap: var(--space-4);
  margin-top: var(--space-4);
}

/* Loading States */
.loading-container {
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 200px;
}

.empty-state {
  text-align: center;
  padding: var(--space-8);
  color: var(--gray-600);
}

.empty-state-icon {
  font-size: 48px;
  margin-bottom: var(--space-4);
}

.empty-state-title {
  font-size: var(--font-size-lg);
  font-weight: bold;
  color: var(--white);
  margin-bottom: var(--space-2);
}

.empty-state-description {
  font-size: var(--font-size-sm);
  line-height: 1.6;
}

/* Responsive Content */
@media (max-width: 768px) {
  .page-header {
    padding: var(--space-3) var(--space-4);
  }
  
  .page-title {
    font-size: var(--font-size-lg);
  }
  
  .content-section {
    padding: var(--space-4);
  }
  
  .button-group {
    flex-direction: column;
  }
  
  .cards-grid {
    gap: var(--space-3);
  }
}
```

## ⚡ Loading Spinner Component

### src/components/LoadingSpinner.js

```jsx
import React from 'react';
import './styles/LoadingSpinner.css';

const LoadingSpinner = ({ 
  size = 'medium', 
  color = 'blue', 
  text = '',
  center = false 
}) => {
  const spinnerClass = `spinner spinner-${size} spinner-${color}`;
  const containerClass = `spinner-container ${center ? 'center' : ''}`;

  return (
    <div className={containerClass}>
      <div className={spinnerClass}></div>
      {text && <span className="spinner-text">{text}</span>}
    </div>
  );
};

export default LoadingSpinner;
```

### src/components/styles/LoadingSpinner.css

```css
.spinner-container {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: var(--space-3);
}

.spinner-container.center {
  justify-content: center;
  min-height: 200px;
}

.spinner {
  border-radius: 50%;
  animation: spin 1s linear infinite;
}

/* Sizes */
.spinner-small {
  width: 16px;
  height: 16px;
  border-width: 2px;
}

.spinner-medium {
  width: 24px;
  height: 24px;
  border-width: 3px;
}

.spinner-large {
  width: 32px;
  height: 32px;
  border-width: 4px;
}

/* Colors */
.spinner-blue {
  border: 3px solid var(--gray-800);
  border-top: 3px solid var(--twitter-blue);
}

.spinner-white {
  border: 3px solid var(--gray-700);
  border-top: 3px solid var(--white);
}

.spinner-green {
  border: 3px solid var(--gray-800);
  border-top: 3px solid var(--green);
}

.spinner-red {
  border: 3px solid var(--gray-800);
  border-top: 3px solid var(--red);
}

.spinner-text {
  font-size: var(--font-size-sm);
  color: var(--gray-600);
  text-align: center;
}

@keyframes spin {
  0% { transform: rotate(0deg); }
  100% { transform: rotate(360deg); }
}

/* Reduced motion */
@media (prefers-reduced-motion: reduce) {
  .spinner {
    animation: none;
    border-top-color: transparent;
  }
}
```

## 📱 Mobile Sidebar Toggle Functionality

### Enhanced Sidebar with Mobile Toggle

Update `src/components/Sidebar.js` to include mobile functionality:

```jsx
import React, { useState, useEffect } from 'react';
import { NavLink, useLocation } from 'react-router-dom';
import './styles/Sidebar.css';

const Sidebar = () => {
  const [isMobileMenuOpen, setIsMobileMenuOpen] = useState(false);
  const location = useLocation();

  // Close mobile menu when route changes
  useEffect(() => {
    setIsMobileMenuOpen(false);
  }, [location]);

  // Close mobile menu when clicking outside
  useEffect(() => {
    const handleClickOutside = (event) => {
      if (isMobileMenuOpen && !event.target.closest('.sidebar')) {
        setIsMobileMenuOpen(false);
      }
    };

    document.addEventListener('click', handleClickOutside);
    return () => document.removeEventListener('click', handleClickOutside);
  }, [isMobileMenuOpen]);

  const toggleMobileMenu = () => {
    setIsMobileMenuOpen(!isMobileMenuOpen);
  };

  const navItems = [
    {
      path: '/reviews',
      name: 'Reviews',
      icon: '⭐',
      description: 'Campus feedback and reviews'
    },
    {
      path: '/complaints',
      name: 'Complaints',
      icon: '📢',
      description: 'Issues and complaints'
    },
    {
      path: '/profile',
      name: 'Profile',
      icon: '👤',
      description: 'Your profile and posts'
    }
  ];

  return (
    <div className="sidebar">
      {/* Logo Section */}
      <div className="sidebar-header">
        <div className="logo">
          <span className="logo-icon">🎓</span>
          <span className="logo-text">Campus Voice</span>
        </div>
        
        {/* Mobile Menu Toggle */}
        <button 
          className="mobile-menu-toggle"
          onClick={toggleMobileMenu}
          aria-label="Toggle navigation menu"
        >
          <span className={isMobileMenuOpen ? 'active' : ''}></span>
          <span className={isMobileMenuOpen ? 'active' : ''}></span>
          <span className={isMobileMenuOpen ? 'active' : ''}></span>
        </button>
      </div>

      {/* Navigation */}
      <nav className={`sidebar-nav ${isMobileMenuOpen ? 'mobile-open' : ''}`}>
        {navItems.map((item) => (
          <NavLink
            key={item.path}
            to={item.path}
            className={({ isActive }) =>
              `nav-item ${isActive ? 'nav-item-active' : ''}`
            }
          >
            <div className="nav-item-content">
              <span className="nav-icon">{item.icon}</span>
              <div className="nav-text">
                <span className="nav-name">{item.name}</span>
                <span className="nav-description">{item.description}</span>
              </div>
            </div>
          </NavLink>
        ))}
      </nav>

      {/* User Section */}
      <div className="sidebar-footer">
        <div className="user-section">
          <div className="user-avatar">
            <span>👨‍🎓</span>
          </div>
          <div className="user-info">
            <div className="user-name">Student User</div>
            <div className="user-handle">@student</div>
          </div>
          <button className="user-menu-btn" aria-label="User menu">
            ⋯
          </button>
        </div>
      </div>
    </div>
  );
};

export default Sidebar;
```

## 🧪 Testing the Layout

### Create a Test Page Component

```jsx
// src/components/TestLayout.js
import React from 'react';
import LoadingSpinner from './LoadingSpinner';

const TestLayout = () => {
  return (
    <div>
      <div className="page-header">
        <h1 className="page-title">Layout Test</h1>
        <p className="page-subtitle">Testing the layout components</p>
      </div>
      
      <div className="content-section">
        <h2>Sidebar Navigation</h2>
        <p>The sidebar should be visible on the left with navigation items.</p>
        
        <h3>Loading Spinner Examples</h3>
        <div style={{ display: 'flex', gap: '20px', alignItems: 'center' }}>
          <LoadingSpinner size="small" color="blue" text="Small" />
          <LoadingSpinner size="medium" color="green" text="Medium" />
          <LoadingSpinner size="large" color="red" text="Large" />
        </div>
        
        <h3>Empty State Example</h3>
        <div className="empty-state">
          <div className="empty-state-icon">📭</div>
          <h3 className="empty-state-title">No content found</h3>
          <p className="empty-state-description">
            This is how empty states will look in the application.
          </p>
        </div>
      </div>
    </div>
  );
};

export default TestLayout;
```

### Update App.js for Testing

```jsx
import React from 'react';
import { BrowserRouter as Router, Routes, Route } from 'react-router-dom';
import './App.css';

import Sidebar from './components/Sidebar';
import MainContent from './components/MainContent';
import TestLayout from './components/TestLayout';

function App() {
  return (
    <Router>
      <div className="app">
        <Sidebar />
        <MainContent>
          <Routes>
            <Route path="/" element={<TestLayout />} />
            <Route path="/reviews" element={<TestLayout />} />
            <Route path="/complaints" element={<TestLayout />} />
            <Route path="/profile" element={<TestLayout />} />
          </Routes>
        </MainContent>
      </div>
    </Router>
  );
}

export default App;
```

## 📏 Responsive Breakpoints

The layout uses these breakpoints:

- **Desktop**: > 1024px (Full sidebar with text)
- **Tablet**: 768px - 1024px (Compact sidebar, icons only)
- **Mobile**: < 768px (Collapsible sidebar)

## ♿ Accessibility Features

- Semantic HTML structure
- ARIA labels for interactive elements
- Focus visible styles
- Keyboard navigation support
- Reduced motion support
- Color contrast compliance

## 🔄 State Management

The layout components are stateless except for:
- Mobile menu toggle state in Sidebar
- No global state needed at this level

## 📝 Next Steps

1. **Create Page Components** - Build Reviews, Complaints, Profile pages
2. **Add Content Cards** - Design ReviewCard and ComplaintCard components
3. **Implement Forms** - Add create/edit forms for posts
4. **Connect API** - Integrate with backend services

---

**Next**: Proceed to `05_FRONTEND/03_COMPONENTS.md` to build the content components.