# Frontend Integration - Campus Voice

## 🎯 Overview

This guide covers integrating the frontend React application with the backend API, implementing authentication, real-time features, and ensuring smooth data flow throughout the application.

## 🔌 API Integration Setup

### Authentication Context

Create an authentication context for managing user state:

### src/contexts/AuthContext.js

```jsx
import React, { createContext, useContext, useState, useEffect } from 'react';
import { profilesAPI, handleApiError } from '../services/api';

const AuthContext = createContext();

export const useAuth = () => {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error('useAuth must be used within an AuthProvider');
  }
  return context;
};

export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  // Initialize auth state
  useEffect(() => {
    checkAuthState();
  }, []);

  const checkAuthState = async () => {
    try {
      const token = localStorage.getItem('authToken');
      if (!token) {
        setLoading(false);
        return;
      }

      // Verify token and get user profile
      const response = await profilesAPI.getCurrent();
      setUser(response.data);
      setError(null);
    } catch (err) {
      const errorInfo = handleApiError(err);
      setError(errorInfo.message);
      localStorage.removeItem('authToken');
    } finally {
      setLoading(false);
    }
  };

  const login = async (credentials) => {
    try {
      setLoading(true);
      const response = await fetch('/api/auth/login', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(credentials)
      });

      if (!response.ok) {
        throw new Error('Login failed');
      }

      const data = await response.json();
      localStorage.setItem('authToken', data.token);
      setUser(data.user);
      setError(null);
      return data;
    } catch (err) {
      const errorInfo = handleApiError(err);
      setError(errorInfo.message);
      throw err;
    } finally {
      setLoading(false);
    }
  };

  const logout = () => {
    localStorage.removeItem('authToken');
    setUser(null);
    setError(null);
  };

  const value = {
    user,
    loading,
    error,
    login,
    logout,
    checkAuthState
  };

  return (
    <AuthContext.Provider value={value}>
      {children}
    </AuthContext.Provider>
  );
};
```

### Enhanced API Service with Auth

Update `src/services/api.js` to include authentication:

```jsx
import axios from 'axios';

// Create axios instance with base configuration
const api = axios.create({
  baseURL: process.env.REACT_APP_API_URL || 'http://localhost:5000/api',
  timeout: parseInt(process.env.REACT_APP_API_TIMEOUT) || 10000,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Request interceptor for authentication
api.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('authToken');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    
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

// Response interceptor for error handling and token refresh
api.interceptors.response.use(
  (response) => {
    if (process.env.REACT_APP_DEBUG === 'true') {
      console.log('API Response:', response.status, response.data);
    }
    return response;
  },
  async (error) => {
    const originalRequest = error.config;
    
    if (error.response?.status === 401 && !originalRequest._retry) {
      originalRequest._retry = true;
      
      // Token expired, redirect to login
      localStorage.removeItem('authToken');
      window.location.href = '/login';
      return Promise.reject(error);
    }
    
    console.error('API Response Error:', error.response?.data || error.message);
    return Promise.reject(error);
  }
);

// Authentication API
export const authAPI = {
  login: (credentials) => api.post('/auth/login', credentials),
  register: (userData) => api.post('/auth/register', userData),
  logout: () => api.post('/auth/logout'),
  refreshToken: () => api.post('/auth/refresh'),
  forgotPassword: (email) => api.post('/auth/forgot-password', { email }),
  resetPassword: (token, password) => api.post('/auth/reset-password', { token, password })
};

// Enhanced Profiles API
export const profilesAPI = {
  getCurrent: () => api.get('/profiles/me'),
  getById: (id) => api.get(`/profiles/${id}`),
  update: (profileData) => api.put('/profiles/me', profileData),
  uploadAvatar: (formData) => api.post('/profiles/avatar', formData, {
    headers: { 'Content-Type': 'multipart/form-data' }
  }),
  getStats: () => api.get('/profiles/me/stats')
};

// Enhanced Reviews API with real-time features
export const reviewsAPI = {
  getAll: (params = {}) => api.get('/reviews', { params }),
  getById: (id) => api.get(`/reviews/${id}`),
  create: (reviewData) => {
    const formData = new FormData();
    Object.keys(reviewData).forEach(key => {
      if (key === 'images' && Array.isArray(reviewData[key])) {
        reviewData[key].forEach(image => formData.append('images', image));
      } else {
        formData.append(key, reviewData[key]);
      }
    });
    return api.post('/reviews', formData, {
      headers: { 'Content-Type': 'multipart/form-data' }
    });
  },
  update: (id, reviewData) => api.put(`/reviews/${id}`, reviewData),
  delete: (id) => api.delete(`/reviews/${id}`),
  like: (id) => api.post(`/reviews/${id}/like`),
  unlike: (id) => api.delete(`/reviews/${id}/like`),
  addComment: (id, comment) => api.post(`/reviews/${id}/comments`, { content: comment }),
  getComments: (id) => api.get(`/reviews/${id}/comments`)
};

// Enhanced Complaints API
export const complaintsAPI = {
  getAll: (params = {}) => api.get('/complaints', { params }),
  getById: (id) => api.get(`/complaints/${id}`),
  create: (complaintData) => {
    const formData = new FormData();
    Object.keys(complaintData).forEach(key => {
      if (key === 'images' && Array.isArray(complaintData[key])) {
        complaintData[key].forEach(image => formData.append('images', image));
      } else {
        formData.append(key, complaintData[key]);
      }
    });
    return api.post('/complaints', formData, {
      headers: { 'Content-Type': 'multipart/form-data' }
    });
  },
  update: (id, complaintData) => api.put(`/complaints/${id}`, complaintData),
  delete: (id) => api.delete(`/complaints/${id}`),
  support: (id) => api.post(`/complaints/${id}/support`),
  unsupport: (id) => api.delete(`/complaints/${id}/support`),
  updateStatus: (id, status, update) => api.put(`/complaints/${id}/status`, { status, update }),
  addComment: (id, comment) => api.post(`/complaints/${id}/comments`, { content: comment }),
  getComments: (id) => api.get(`/complaints/${id}/comments`)
};

// Utility functions
export const handleApiError = (error) => {
  if (error.response) {
    return {
      message: error.response.data?.error?.message || error.response.data?.message || 'Server error occurred',
      status: error.response.status,
      data: error.response.data
    };
  } else if (error.request) {
    return {
      message: 'No response from server. Please check your connection.',
      status: 0,
      data: null
    };
  } else {
    return {
      message: error.message || 'An unexpected error occurred',
      status: 0,
      data: null
    };
  }
};

export default api;
```

## 🔄 Real-time Integration

### WebSocket Service

Create a WebSocket service for real-time updates:

### src/services/websocket.js

```jsx
import { io } from 'socket.io-client';

class WebSocketService {
  constructor() {
    this.socket = null;
    this.isConnected = false;
    this.listeners = new Map();
  }

  connect(token) {
    if (this.socket) {
      this.disconnect();
    }

    const wsUrl = process.env.REACT_APP_WS_URL || 'http://localhost:5000';
    
    this.socket = io(wsUrl, {
      auth: { token },
      transports: ['websocket', 'polling']
    });

    this.socket.on('connect', () => {
      console.log('WebSocket connected');
      this.isConnected = true;
    });

    this.socket.on('disconnect', () => {
      console.log('WebSocket disconnected');
      this.isConnected = false;
    });

    this.socket.on('error', (error) => {
      console.error('WebSocket error:', error);
    });

    // Handle incoming events
    this.socket.onAny((eventName, data) => {
      const listeners = this.listeners.get(eventName) || [];
      listeners.forEach(callback => callback(data));
    });
  }

  disconnect() {
    if (this.socket) {
      this.socket.disconnect();
      this.socket = null;
      this.isConnected = false;
    }
  }

  // Subscribe to events
  on(eventName, callback) {
    if (!this.listeners.has(eventName)) {
      this.listeners.set(eventName, []);
    }
    this.listeners.get(eventName).push(callback);

    // Return unsubscribe function
    return () => {
      const listeners = this.listeners.get(eventName) || [];
      const index = listeners.indexOf(callback);
      if (index > -1) {
        listeners.splice(index, 1);
      }
    };
  }

  // Send events
  emit(eventName, data) {
    if (this.socket && this.isConnected) {
      this.socket.emit(eventName, data);
    }
  }

  // Join rooms
  joinRoom(roomName) {
    this.emit('join-room', { room: roomName });
  }

  leaveRoom(roomName) {
    this.emit('leave-room', { room: roomName });
  }
}

export const wsService = new WebSocketService();
export default wsService;
```

### Real-time Hooks

Create custom hooks for real-time features:

### src/hooks/useRealTime.js

```jsx
import { useEffect, useCallback } from 'react';
import { useAuth } from '../contexts/AuthContext';
import wsService from '../services/websocket';

export const useRealTime = () => {
  const { user } = useAuth();

  useEffect(() => {
    if (user) {
      const token = localStorage.getItem('authToken');
      wsService.connect(token);
    }

    return () => {
      wsService.disconnect();
    };
  }, [user]);

  const subscribe = useCallback((eventName, callback) => {
    return wsService.on(eventName, callback);
  }, []);

  const emit = useCallback((eventName, data) => {
    wsService.emit(eventName, data);
  }, []);

  const joinRoom = useCallback((roomName) => {
    wsService.joinRoom(roomName);
  }, []);

  const leaveRoom = useCallback((roomName) => {
    wsService.leaveRoom(roomName);
  }, []);

  return {
    subscribe,
    emit,
    joinRoom,
    leaveRoom,
    isConnected: wsService.isConnected
  };
};

// Hook for real-time review updates
export const useReviewUpdates = (onUpdate) => {
  const { subscribe } = useRealTime();

  useEffect(() => {
    const unsubscribeNew = subscribe('review:new', onUpdate);
    const unsubscribeUpdate = subscribe('review:updated', onUpdate);
    const unsubscribeDelete = subscribe('review:deleted', onUpdate);
    const unsubscribeLike = subscribe('review:liked', onUpdate);

    return () => {
      unsubscribeNew();
      unsubscribeUpdate();
      unsubscribeDelete();
      unsubscribeLike();
    };
  }, [subscribe, onUpdate]);
};

// Hook for real-time complaint updates
export const useComplaintUpdates = (onUpdate) => {
  const { subscribe } = useRealTime();

  useEffect(() => {
    const unsubscribeNew = subscribe('complaint:new', onUpdate);
    const unsubscribeUpdate = subscribe('complaint:updated', onUpdate);
    const unsubscribeDelete = subscribe('complaint:deleted', onUpdate);
    const unsubscribeSupport = subscribe('complaint:supported', onUpdate);
    const unsubscribeStatus = subscribe('complaint:status-changed', onUpdate);

    return () => {
      unsubscribeNew();
      unsubscribeUpdate();
      unsubscribeDelete();
      unsubscribeSupport();
      unsubscribeStatus();
    };
  }, [subscribe, onUpdate]);
};
```

## 🔄 State Management

### Enhanced Pages with Real-time Updates

Update the Reviews page to include real-time functionality:

### src/pages/Reviews.js (Enhanced)

```jsx
import React, { useState, useEffect, useCallback } from 'react';
import { useAuth } from '../contexts/AuthContext';
import { useReviewUpdates } from '../hooks/useRealTime';
import ReviewCard from '../components/cards/ReviewCard';
import ReviewForm from '../components/forms/ReviewForm';
import LoadingSpinner from '../components/LoadingSpinner';
import Button from '../components/ui/Button';
import Modal from '../components/ui/Modal';
import Toast from '../components/ui/Toast';
import { reviewsAPI, handleApiError } from '../services/api';
import './styles/Reviews.css';

const Reviews = () => {
  const { user } = useAuth();
  const [reviews, setReviews] = useState([]);
  const [loading, setLoading] = useState(true);
  const [creating, setCreating] = useState(false);
  const [editing, setEditing] = useState(null);
  const [showForm, setShowForm] = useState(false);
  const [filter, setFilter] = useState('all');
  const [sortBy, setSortBy] = useState('newest');
  const [error, setError] = useState(null);
  const [page, setPage] = useState(1);
  const [hasMore, setHasMore] = useState(true);
  const [toasts, setToasts] = useState([]);

  // Real-time updates
  const handleReviewUpdate = useCallback((update) => {
    switch (update.type) {
      case 'new':
        setReviews(prev => [update.review, ...prev]);
        addToast('New review added!', 'success');
        break;
      case 'updated':
        setReviews(prev => 
          prev.map(review => 
            review.id === update.review.id ? update.review : review
          )
        );
        break;
      case 'deleted':
        setReviews(prev => prev.filter(review => review.id !== update.reviewId));
        break;
      case 'liked':
        setReviews(prev => 
          prev.map(review => 
            review.id === update.reviewId 
              ? { ...review, likeCount: update.likeCount, isLiked: update.isLiked }
              : review
          )
        );
        break;
      default:
        break;
    }
  }, []);

  useReviewUpdates(handleReviewUpdate);

  // Toast management
  const addToast = (message, type = 'info') => {
    const id = Date.now();
    setToasts(prev => [...prev, { id, message, type }]);
    setTimeout(() => removeToast(id), 5000);
  };

  const removeToast = (id) => {
    setToasts(prev => prev.filter(toast => toast.id !== id));
  };

  // Load reviews with error handling
  const loadReviews = useCallback(async (pageNum = 1, append = false) => {
    try {
      setLoading(pageNum === 1);
      
      const params = {
        page: pageNum,
        limit: 10,
        category: filter !== 'all' ? filter : undefined,
        sortBy: sortBy
      };

      const response = await reviewsAPI.getAll(params);
      const newReviews = response.data.reviews || [];
      
      if (append) {
        setReviews(prev => [...prev, ...newReviews]);
      } else {
        setReviews(newReviews);
      }
      
      setHasMore(newReviews.length === 10);
      setPage(pageNum);
      setError(null);
    } catch (err) {
      const errorInfo = handleApiError(err);
      setError(errorInfo.message);
      addToast(errorInfo.message, 'error');
    } finally {
      setLoading(false);
    }
  }, [filter, sortBy]);

  // Enhanced interaction handling
  const handleReviewInteraction = async (reviewId, type, value) => {
    try {
      if (type === 'like') {
        if (value) {
          await reviewsAPI.like(reviewId);
        } else {
          await reviewsAPI.unlike(reviewId);
        }
      }
    } catch (err) {
      const errorInfo = handleApiError(err);
      addToast(errorInfo.message, 'error');
      throw err; // Re-throw to trigger revert in ReviewCard
    }
  };

  // Enhanced create review
  const handleCreateReview = async (reviewData) => {
    try {
      setCreating(true);
      const response = await reviewsAPI.create(reviewData);
      const newReview = response.data;
      
      setReviews(prev => [newReview, ...prev]);
      setShowForm(false);
      addToast('Review posted successfully!', 'success');
    } catch (err) {
      const errorInfo = handleApiError(err);
      addToast(errorInfo.message, 'error');
      throw new Error(errorInfo.message);
    } finally {
      setCreating(false);
    }
  };

  // Rest of the component remains the same...
  // (Include the full Reviews component from previous file)

  return (
    <div className="reviews-page">
      {/* Toast Container */}
      <div className="toast-container">
        {toasts.map(toast => (
          <Toast
            key={toast.id}
            message={toast.message}
            type={toast.type}
            onClose={() => removeToast(toast.id)}
          />
        ))}
      </div>

      {/* Rest of the JSX remains the same... */}
      {/* (Include the full JSX from previous Reviews component) */}
    </div>
  );
};

export default Reviews;
```

## 🔐 Protected Routes

### Route Protection Component

Create a component to protect authenticated routes:

### src/components/ProtectedRoute.js

```jsx
import React from 'react';
import { Navigate } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext';
import LoadingSpinner from './LoadingSpinner';

const ProtectedRoute = ({ children }) => {
  const { user, loading } = useAuth();

  if (loading) {
    return (
      <div style={{ 
        display: 'flex', 
        justifyContent: 'center', 
        alignItems: 'center', 
        height: '100vh' 
      }}>
        <LoadingSpinner size="large" text="Checking authentication..." center />
      </div>
    );
  }

  if (!user) {
    return <Navigate to="/login" replace />;
  }

  return children;
};

export default ProtectedRoute;
```

### Updated App.js with Authentication

```jsx
import React from 'react';
import { BrowserRouter as Router, Routes, Route, Navigate } from 'react-router-dom';
import { AuthProvider } from './contexts/AuthContext';
import ProtectedRoute from './components/ProtectedRoute';
import Sidebar from './components/Sidebar';
import MainContent from './components/MainContent';
import Reviews from './pages/Reviews';
import Complaints from './pages/Complaints';
import Profile from './pages/Profile';
import Login from './pages/Login';
import './App.css';

function App() {
  return (
    <AuthProvider>
      <Router>
        <Routes>
          {/* Public Routes */}
          <Route path="/login" element={<Login />} />
          
          {/* Protected Routes */}
          <Route path="/" element={
            <ProtectedRoute>
              <div className="app">
                <Sidebar />
                <MainContent>
                  <Routes>
                    <Route path="/" element={<Navigate to="/reviews" replace />} />
                    <Route path="/reviews" element={<Reviews />} />
                    <Route path="/complaints" element={<Complaints />} />
                    <Route path="/profile" element={<Profile />} />
                  </Routes>
                </MainContent>
              </div>
            </ProtectedRoute>
          } />
        </Routes>
      </Router>
    </AuthProvider>
  );
}

export default App;
```

## 📊 Performance Optimization

### Lazy Loading Components

Implement lazy loading for better performance:

```jsx
import React, { Suspense, lazy } from 'react';
import LoadingSpinner from './components/LoadingSpinner';

// Lazy load page components
const Reviews = lazy(() => import('./pages/Reviews'));
const Complaints = lazy(() => import('./pages/Complaints'));
const Profile = lazy(() => import('./pages/Profile'));

const AppRoutes = () => (
  <Suspense fallback={
    <div style={{ display: 'flex', justifyContent: 'center', padding: '2rem' }}>
      <LoadingSpinner size="large" text="Loading page..." center />
    </div>
  }>
    <Routes>
      <Route path="/reviews" element={<Reviews />} />
      <Route path="/complaints" element={<Complaints />} />
      <Route path="/profile" element={<Profile />} />
    </Routes>
  </Suspense>
);
```

### Image Optimization

Create an optimized image component:

### src/components/OptimizedImage.js

```jsx
import React, { useState } from 'react';
import LoadingSpinner from './LoadingSpinner';

const OptimizedImage = ({ 
  src, 
  alt, 
  className = '', 
  fallback = '/default-image.png',
  loading = 'lazy',
  ...props 
}) => {
  const [imageLoading, setImageLoading] = useState(true);
  const [imageError, setImageError] = useState(false);

  const handleLoad = () => {
    setImageLoading(false);
  };

  const handleError = () => {
    setImageLoading(false);
    setImageError(true);
  };

  return (
    <div className={`image-container ${className}`} {...props}>
      {imageLoading && (
        <div className="image-loading">
          <LoadingSpinner size="small" />
        </div>
      )}
      <img
        src={imageError ? fallback : src}
        alt={alt}
        loading={loading}
        onLoad={handleLoad}
        onError={handleError}
        style={{ 
          display: imageLoading ? 'none' : 'block',
          width: '100%',
          height: '100%',
          objectFit: 'cover'
        }}
      />
    </div>
  );
};

export default OptimizedImage;
```

## 🧪 Integration Testing

### API Integration Test

Create a test to verify API integration:

### src/tests/integration/api.test.js

```jsx
import { reviewsAPI, complaintsAPI, profilesAPI } from '../../services/api';

describe('API Integration', () => {
  beforeEach(() => {
    // Mock localStorage for auth token
    Storage.prototype.getItem = jest.fn(() => 'mock-token');
  });

  test('should fetch reviews successfully', async () => {
    const mockReviews = [
      { id: 1, title: 'Test Review', content: 'Test content' }
    ];

    global.fetch = jest.fn(() =>
      Promise.resolve({
        ok: true,
        json: () => Promise.resolve({ reviews: mockReviews })
      })
    );

    const response = await reviewsAPI.getAll();
    expect(response.data.reviews).toEqual(mockReviews);
  });

  test('should handle API errors gracefully', async () => {
    global.fetch = jest.fn(() =>
      Promise.resolve({
        ok: false,
        status: 500,
        json: () => Promise.resolve({ error: { message: 'Server error' } })
      })
    );

    await expect(reviewsAPI.getAll()).rejects.toThrow();
  });
});
```

## 📝 Next Steps

1. **Add Error Boundaries** - Catch and handle React errors gracefully
2. **Implement Offline Support** - Cache data for offline usage
3. **Add Analytics** - Track user interactions and performance
4. **Optimize Bundle Size** - Code splitting and tree shaking
5. **Add PWA Features** - Service workers and app manifest

---

**Next**: Proceed to `06_INTEGRATION/01_API_TESTING.md` for comprehensive API testing.