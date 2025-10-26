# Page Components - Campus Voice Frontend

## 🎯 Overview

This guide covers creating the main page components for the Campus Voice application, including the Reviews, Complaints, and Profile pages with full functionality.

## 📁 Page Structure

```
src/pages/
├── Reviews.js              # Reviews feed and management
├── Complaints.js           # Complaints feed and management  
├── Profile.js              # User profile and posts
└── styles/
    ├── Reviews.css
    ├── Complaints.css
    └── Profile.css
```

## 📝 Reviews Page

### src/pages/Reviews.js

```jsx
import React, { useState, useEffect, useCallback } from 'react';
import ReviewCard from '../components/cards/ReviewCard';
import ReviewForm from '../components/forms/ReviewForm';
import LoadingSpinner from '../components/LoadingSpinner';
import Button from '../components/ui/Button';
import Modal from '../components/ui/Modal';
import { reviewsAPI, handleApiError } from '../services/api';
import './styles/Reviews.css';

const Reviews = () => {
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

  const currentUserId = 'current-user-id'; // In real app, get from auth context

  // Filter options
  const filterOptions = [
    { value: 'all', label: 'All Reviews' },
    { value: 'academics', label: 'Academics' },
    { value: 'facilities', label: 'Facilities' },
    { value: 'food', label: 'Food & Dining' },
    { value: 'hostel', label: 'Hostel' },
    { value: 'transport', label: 'Transport' },
    { value: 'general', label: 'General' }
  ];

  // Sort options
  const sortOptions = [
    { value: 'newest', label: 'Newest First' },
    { value: 'oldest', label: 'Oldest First' },
    { value: 'rating-high', label: 'Highest Rating' },
    { value: 'rating-low', label: 'Lowest Rating' },
    { value: 'most-liked', label: 'Most Liked' }
  ];

  // Load reviews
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
      console.error('Failed to load reviews:', err);
    } finally {
      setLoading(false);
    }
  }, [filter, sortBy]);

  // Initial load
  useEffect(() => {
    loadReviews(1, false);
  }, [loadReviews]);

  // Handle filter change
  const handleFilterChange = (newFilter) => {
    setFilter(newFilter);
    setPage(1);
  };

  // Handle sort change
  const handleSortChange = (newSort) => {
    setSortBy(newSort);
    setPage(1);
  };

  // Load more reviews
  const loadMore = () => {
    if (!loading && hasMore) {
      loadReviews(page + 1, true);
    }
  };

  // Create review
  const handleCreateReview = async (reviewData) => {
    try {
      setCreating(true);
      const response = await reviewsAPI.create(reviewData);
      const newReview = response.data;
      
      setReviews(prev => [newReview, ...prev]);
      setShowForm(false);
      setError(null);
    } catch (err) {
      const errorInfo = handleApiError(err);
      throw new Error(errorInfo.message);
    } finally {
      setCreating(false);
    }
  };

  // Edit review
  const handleEditReview = async (reviewData) => {
    try {
      setCreating(true);
      const response = await reviewsAPI.update(editing.id, reviewData);
      const updatedReview = response.data;
      
      setReviews(prev => 
        prev.map(review => 
          review.id === editing.id ? updatedReview : review
        )
      );
      setEditing(null);
      setShowForm(false);
      setError(null);
    } catch (err) {
      const errorInfo = handleApiError(err);
      throw new Error(errorInfo.message);
    } finally {
      setCreating(false);
    }
  };

  // Delete review
  const handleDeleteReview = async (reviewId) => {
    if (!window.confirm('Are you sure you want to delete this review?')) {
      return;
    }

    try {
      await reviewsAPI.delete(reviewId);
      setReviews(prev => prev.filter(review => review.id !== reviewId));
      setError(null);
    } catch (err) {
      const errorInfo = handleApiError(err);
      setError(errorInfo.message);
    }
  };

  // Handle review interaction (like)
  const handleReviewInteraction = async (reviewId, type, value) => {
    try {
      // Update UI optimistically (already done in ReviewCard)
      // Here you would make API call to update the interaction
      console.log(`${type} review ${reviewId}:`, value);
    } catch (err) {
      console.error('Failed to update interaction:', err);
    }
  };

  const startEdit = (review) => {
    setEditing(review);
    setShowForm(true);
  };

  const closeForm = () => {
    setShowForm(false);
    setEditing(null);
  };

  return (
    <div className="reviews-page">
      {/* Header */}
      <div className="page-header">
        <div className="header-content">
          <h1 className="page-title">Reviews</h1>
          <p className="page-subtitle">
            Share and discover campus experiences
          </p>
        </div>
        <Button
          variant="primary"
          onClick={() => setShowForm(true)}
          icon="✍️"
        >
          Write Review
        </Button>
      </div>

      {/* Filters and Sort */}
      <div className="controls-section">
        <div className="filters">
          <label htmlFor="category-filter" className="control-label">
            Category:
          </label>
          <select
            id="category-filter"
            value={filter}
            onChange={(e) => handleFilterChange(e.target.value)}
            className="control-select"
          >
            {filterOptions.map(option => (
              <option key={option.value} value={option.value}>
                {option.label}
              </option>
            ))}
          </select>
        </div>

        <div className="sort">
          <label htmlFor="sort-select" className="control-label">
            Sort by:
          </label>
          <select
            id="sort-select"
            value={sortBy}
            onChange={(e) => handleSortChange(e.target.value)}
            className="control-select"
          >
            {sortOptions.map(option => (
              <option key={option.value} value={option.value}>
                {option.label}
              </option>
            ))}
          </select>
        </div>
      </div>

      {/* Error Message */}
      {error && (
        <div className="error-message">
          <span className="error-icon">⚠️</span>
          <span>{error}</span>
          <Button
            variant="ghost"
            size="small"
            onClick={() => loadReviews(1, false)}
          >
            Retry
          </Button>
        </div>
      )}

      {/* Reviews Feed */}
      <div className="reviews-feed">
        {loading && page === 1 ? (
          <div className="loading-container">
            <LoadingSpinner size="large" text="Loading reviews..." center />
          </div>
        ) : reviews.length === 0 ? (
          <div className="empty-state">
            <div className="empty-state-icon">📝</div>
            <h3 className="empty-state-title">No reviews found</h3>
            <p className="empty-state-description">
              {filter === 'all' 
                ? "Be the first to write a review!"
                : `No reviews found in ${filterOptions.find(f => f.value === filter)?.label}.`
              }
            </p>
            <Button
              variant="primary"
              onClick={() => setShowForm(true)}
              icon="✍️"
            >
              Write First Review
            </Button>
          </div>
        ) : (
          <>
            {reviews.map(review => (
              <ReviewCard
                key={review.id}
                review={review}
                onEdit={startEdit}
                onDelete={handleDeleteReview}
                onInteract={handleReviewInteraction}
                currentUserId={currentUserId}
              />
            ))}

            {/* Load More */}
            {hasMore && (
              <div className="load-more-container">
                <Button
                  variant="secondary"
                  onClick={loadMore}
                  loading={loading}
                  disabled={loading}
                >
                  {loading ? 'Loading...' : 'Load More Reviews'}
                </Button>
              </div>
            )}
          </>
        )}
      </div>

      {/* Review Form Modal */}
      {showForm && (
        <Modal
          isOpen={showForm}
          onClose={closeForm}
          title={editing ? 'Edit Review' : 'Write a Review'}
          size="large"
        >
          <ReviewForm
            initialData={editing}
            onSubmit={editing ? handleEditReview : handleCreateReview}
            onCancel={closeForm}
            isLoading={creating}
          />
        </Modal>
      )}
    </div>
  );
};

export default Reviews;
```

### src/pages/styles/Reviews.css

```css
.reviews-page {
  min-height: 100vh;
  background-color: var(--black);
}

/* Header */
.page-header {
  position: sticky;
  top: 0;
  background-color: rgba(0, 0, 0, 0.9);
  backdrop-filter: blur(12px);
  border-bottom: 1px solid var(--gray-800);
  padding: var(--space-4) var(--space-6);
  display: flex;
  justify-content: space-between;
  align-items: center;
  z-index: 100;
}

.header-content h1 {
  font-size: var(--font-size-xl);
  font-weight: bold;
  color: var(--white);
  margin: 0;
}

.header-content p {
  font-size: var(--font-size-sm);
  color: var(--gray-600);
  margin: var(--space-1) 0 0 0;
}

/* Controls */
.controls-section {
  display: flex;
  gap: var(--space-6);
  padding: var(--space-4) var(--space-6);
  border-bottom: 1px solid var(--gray-800);
  background-color: var(--black);
}

.filters,
.sort {
  display: flex;
  align-items: center;
  gap: var(--space-2);
}

.control-label {
  font-size: var(--font-size-sm);
  font-weight: bold;
  color: var(--white);
  white-space: nowrap;
}

.control-select {
  padding: var(--space-2) var(--space-3);
  border: 1px solid var(--gray-800);
  border-radius: 8px;
  background-color: var(--black);
  color: var(--white);
  font-size: var(--font-size-sm);
  cursor: pointer;
  transition: border-color 0.2s ease;
}

.control-select:focus {
  outline: none;
  border-color: var(--twitter-blue);
}

/* Error Message */
.error-message {
  display: flex;
  align-items: center;
  gap: var(--space-3);
  padding: var(--space-4) var(--space-6);
  background-color: rgba(249, 24, 128, 0.1);
  border: 1px solid var(--red);
  color: var(--red);
  margin: var(--space-4) var(--space-6);
  border-radius: 8px;
}

.error-icon {
  font-size: var(--font-size-lg);
}

/* Reviews Feed */
.reviews-feed {
  background-color: var(--black);
}

.loading-container {
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 300px;
}

.empty-state {
  text-align: center;
  padding: var(--space-8) var(--space-6);
  color: var(--gray-600);
}

.empty-state-icon {
  font-size: 64px;
  margin-bottom: var(--space-4);
}

.empty-state-title {
  font-size: var(--font-size-xl);
  font-weight: bold;
  color: var(--white);
  margin-bottom: var(--space-2);
}

.empty-state-description {
  font-size: var(--font-size-base);
  line-height: 1.6;
  margin-bottom: var(--space-6);
  max-width: 400px;
  margin-left: auto;
  margin-right: auto;
}

/* Load More */
.load-more-container {
  display: flex;
  justify-content: center;
  padding: var(--space-6);
  border-top: 1px solid var(--gray-800);
  background-color: var(--black);
}

/* Responsive Design */
@media (max-width: 768px) {
  .page-header {
    flex-direction: column;
    gap: var(--space-3);
    align-items: stretch;
    padding: var(--space-3) var(--space-4);
  }
  
  .controls-section {
    flex-direction: column;
    gap: var(--space-3);
    padding: var(--space-3) var(--space-4);
  }
  
  .filters,
  .sort {
    width: 100%;
  }
  
  .control-select {
    flex: 1;
  }
  
  .error-message {
    margin: var(--space-3) var(--space-4);
    padding: var(--space-3);
    flex-direction: column;
    text-align: center;
  }
  
  .empty-state {
    padding: var(--space-6) var(--space-4);
  }
  
  .empty-state-icon {
    font-size: 48px;
  }
}

/* Accessibility */
@media (prefers-reduced-motion: reduce) {
  .page-header {
    backdrop-filter: none;
  }
}

/* Focus styles */
.control-select:focus-visible {
  outline: 2px solid var(--twitter-blue);
  outline-offset: 2px;
}
```

## 📢 Complaints Page

### src/pages/Complaints.js

```jsx
import React, { useState, useEffect, useCallback } from 'react';
import ComplaintCard from '../components/cards/ComplaintCard';
import ComplaintForm from '../components/forms/ComplaintForm';
import LoadingSpinner from '../components/LoadingSpinner';
import Button from '../components/ui/Button';
import Modal from '../components/ui/Modal';
import { complaintsAPI, handleApiError } from '../services/api';
import './styles/Complaints.css';

const Complaints = () => {
  const [complaints, setComplaints] = useState([]);
  const [loading, setLoading] = useState(true);
  const [creating, setCreating] = useState(false);
  const [editing, setEditing] = useState(null);
  const [showForm, setShowForm] = useState(false);
  const [statusFilter, setStatusFilter] = useState('all');
  const [categoryFilter, setCategoryFilter] = useState('all');
  const [priorityFilter, setPriorityFilter] = useState('all');
  const [sortBy, setSortBy] = useState('newest');
  const [error, setError] = useState(null);
  const [page, setPage] = useState(1);
  const [hasMore, setHasMore] = useState(true);

  const currentUserId = 'current-user-id';

  // Filter options
  const statusOptions = [
    { value: 'all', label: 'All Status' },
    { value: 'open', label: 'Open' },
    { value: 'in-progress', label: 'In Progress' },
    { value: 'resolved', label: 'Resolved' },
    { value: 'closed', label: 'Closed' }
  ];

  const categoryOptions = [
    { value: 'all', label: 'All Categories' },
    { value: 'infrastructure', label: 'Infrastructure' },
    { value: 'security', label: 'Security' },
    { value: 'cleanliness', label: 'Cleanliness' },
    { value: 'services', label: 'Services' },
    { value: 'academic', label: 'Academic' },
    { value: 'general', label: 'General' }
  ];

  const priorityOptions = [
    { value: 'all', label: 'All Priorities' },
    { value: 'low', label: 'Low' },
    { value: 'medium', label: 'Medium' },
    { value: 'high', label: 'High' },
    { value: 'urgent', label: 'Urgent' }
  ];

  const sortOptions = [
    { value: 'newest', label: 'Newest First' },
    { value: 'oldest', label: 'Oldest First' },
    { value: 'priority', label: 'Priority' },
    { value: 'most-supported', label: 'Most Supported' },
    { value: 'status', label: 'Status' }
  ];

  // Load complaints
  const loadComplaints = useCallback(async (pageNum = 1, append = false) => {
    try {
      setLoading(pageNum === 1);
      
      const params = {
        page: pageNum,
        limit: 10,
        status: statusFilter !== 'all' ? statusFilter : undefined,
        category: categoryFilter !== 'all' ? categoryFilter : undefined,
        priority: priorityFilter !== 'all' ? priorityFilter : undefined,
        sortBy: sortBy
      };

      const response = await complaintsAPI.getAll(params);
      const newComplaints = response.data.complaints || [];
      
      if (append) {
        setComplaints(prev => [...prev, ...newComplaints]);
      } else {
        setComplaints(newComplaints);
      }
      
      setHasMore(newComplaints.length === 10);
      setPage(pageNum);
      setError(null);
    } catch (err) {
      const errorInfo = handleApiError(err);
      setError(errorInfo.message);
      console.error('Failed to load complaints:', err);
    } finally {
      setLoading(false);
    }
  }, [statusFilter, categoryFilter, priorityFilter, sortBy]);

  // Initial load
  useEffect(() => {
    loadComplaints(1, false);
  }, [loadComplaints]);

  // Handle filter changes
  const handleStatusChange = (newStatus) => {
    setStatusFilter(newStatus);
    setPage(1);
  };

  const handleCategoryChange = (newCategory) => {
    setCategoryFilter(newCategory);
    setPage(1);
  };

  const handlePriorityChange = (newPriority) => {
    setPriorityFilter(newPriority);
    setPage(1);
  };

  const handleSortChange = (newSort) => {
    setSortBy(newSort);
    setPage(1);
  };

  // Load more
  const loadMore = () => {
    if (!loading && hasMore) {
      loadComplaints(page + 1, true);
    }
  };

  // Create complaint
  const handleCreateComplaint = async (complaintData) => {
    try {
      setCreating(true);
      const response = await complaintsAPI.create(complaintData);
      const newComplaint = response.data;
      
      setComplaints(prev => [newComplaint, ...prev]);
      setShowForm(false);
      setError(null);
    } catch (err) {
      const errorInfo = handleApiError(err);
      throw new Error(errorInfo.message);
    } finally {
      setCreating(false);
    }
  };

  // Edit complaint
  const handleEditComplaint = async (complaintData) => {
    try {
      setCreating(true);
      const response = await complaintsAPI.update(editing.id, complaintData);
      const updatedComplaint = response.data;
      
      setComplaints(prev => 
        prev.map(complaint => 
          complaint.id === editing.id ? updatedComplaint : complaint
        )
      );
      setEditing(null);
      setShowForm(false);
      setError(null);
    } catch (err) {
      const errorInfo = handleApiError(err);
      throw new Error(errorInfo.message);
    } finally {
      setCreating(false);
    }
  };

  // Delete complaint
  const handleDeleteComplaint = async (complaintId) => {
    if (!window.confirm('Are you sure you want to delete this complaint?')) {
      return;
    }

    try {
      await complaintsAPI.delete(complaintId);
      setComplaints(prev => prev.filter(complaint => complaint.id !== complaintId));
      setError(null);
    } catch (err) {
      const errorInfo = handleApiError(err);
      setError(errorInfo.message);
    }
  };

  // Handle support
  const handleSupport = async (complaintId, isSupported) => {
    try {
      console.log(`Support complaint ${complaintId}:`, isSupported);
      // API call would go here
    } catch (err) {
      console.error('Failed to update support:', err);
    }
  };

  const startEdit = (complaint) => {
    setEditing(complaint);
    setShowForm(true);
  };

  const closeForm = () => {
    setShowForm(false);
    setEditing(null);
  };

  // Get active filters count
  const getActiveFiltersCount = () => {
    let count = 0;
    if (statusFilter !== 'all') count++;
    if (categoryFilter !== 'all') count++;
    if (priorityFilter !== 'all') count++;
    return count;
  };

  return (
    <div className="complaints-page">
      {/* Header */}
      <div className="page-header">
        <div className="header-content">
          <h1 className="page-title">Complaints</h1>
          <p className="page-subtitle">
            Report issues and track their resolution
          </p>
        </div>
        <Button
          variant="primary"
          onClick={() => setShowForm(true)}
          icon="📢"
        >
          File Complaint
        </Button>
      </div>

      {/* Filters and Sort */}
      <div className="controls-section">
        <div className="filters-row">
          <div className="filter-group">
            <label htmlFor="status-filter" className="control-label">
              Status:
            </label>
            <select
              id="status-filter"
              value={statusFilter}
              onChange={(e) => handleStatusChange(e.target.value)}
              className="control-select"
            >
              {statusOptions.map(option => (
                <option key={option.value} value={option.value}>
                  {option.label}
                </option>
              ))}
            </select>
          </div>

          <div className="filter-group">
            <label htmlFor="category-filter" className="control-label">
              Category:
            </label>
            <select
              id="category-filter"
              value={categoryFilter}
              onChange={(e) => handleCategoryChange(e.target.value)}
              className="control-select"
            >
              {categoryOptions.map(option => (
                <option key={option.value} value={option.value}>
                  {option.label}
                </option>
              ))}
            </select>
          </div>

          <div className="filter-group">
            <label htmlFor="priority-filter" className="control-label">
              Priority:
            </label>
            <select
              id="priority-filter"
              value={priorityFilter}
              onChange={(e) => handlePriorityChange(e.target.value)}
              className="control-select"
            >
              {priorityOptions.map(option => (
                <option key={option.value} value={option.value}>
                  {option.label}
                </option>
              ))}
            </select>
          </div>

          <div className="filter-group">
            <label htmlFor="sort-select" className="control-label">
              Sort:
            </label>
            <select
              id="sort-select"
              value={sortBy}
              onChange={(e) => handleSortChange(e.target.value)}
              className="control-select"
            >
              {sortOptions.map(option => (
                <option key={option.value} value={option.value}>
                  {option.label}
                </option>
              ))}
            </select>
          </div>
        </div>

        {getActiveFiltersCount() > 0 && (
          <div className="active-filters">
            <span className="filters-count">
              {getActiveFiltersCount()} filter{getActiveFiltersCount() > 1 ? 's' : ''} active
            </span>
            <Button
              variant="ghost"
              size="small"
              onClick={() => {
                setStatusFilter('all');
                setCategoryFilter('all');
                setPriorityFilter('all');
              }}
            >
              Clear All
            </Button>
          </div>
        )}
      </div>

      {/* Error Message */}
      {error && (
        <div className="error-message">
          <span className="error-icon">⚠️</span>
          <span>{error}</span>
          <Button
            variant="ghost"
            size="small"
            onClick={() => loadComplaints(1, false)}
          >
            Retry
          </Button>
        </div>
      )}

      {/* Complaints Feed */}
      <div className="complaints-feed">
        {loading && page === 1 ? (
          <div className="loading-container">
            <LoadingSpinner size="large" text="Loading complaints..." center />
          </div>
        ) : complaints.length === 0 ? (
          <div className="empty-state">
            <div className="empty-state-icon">📢</div>
            <h3 className="empty-state-title">No complaints found</h3>
            <p className="empty-state-description">
              {getActiveFiltersCount() > 0
                ? "No complaints match your current filters."
                : "No complaints have been filed yet."
              }
            </p>
            <Button
              variant="primary"
              onClick={() => setShowForm(true)}
              icon="📢"
            >
              File First Complaint
            </Button>
          </div>
        ) : (
          <>
            {complaints.map(complaint => (
              <ComplaintCard
                key={complaint.id}
                complaint={complaint}
                onEdit={startEdit}
                onDelete={handleDeleteComplaint}
                onSupport={handleSupport}
                currentUserId={currentUserId}
              />
            ))}

            {/* Load More */}
            {hasMore && (
              <div className="load-more-container">
                <Button
                  variant="secondary"
                  onClick={loadMore}
                  loading={loading}
                  disabled={loading}
                >
                  {loading ? 'Loading...' : 'Load More Complaints'}
                </Button>
              </div>
            )}
          </>
        )}
      </div>

      {/* Complaint Form Modal */}
      {showForm && (
        <Modal
          isOpen={showForm}
          onClose={closeForm}
          title={editing ? 'Edit Complaint' : 'File a Complaint'}
          size="large"
        >
          <ComplaintForm
            initialData={editing}
            onSubmit={editing ? handleEditComplaint : handleCreateComplaint}
            onCancel={closeForm}
            isLoading={creating}
          />
        </Modal>
      )}
    </div>
  );
};

export default Complaints;
```

## 👤 Profile Page

### src/pages/Profile.js

```jsx
import React, { useState, useEffect } from 'react';
import ReviewCard from '../components/cards/ReviewCard';
import ComplaintCard from '../components/cards/ComplaintCard';
import LoadingSpinner from '../components/LoadingSpinner';
import Button from '../components/ui/Button';
import { profilesAPI, reviewsAPI, complaintsAPI, handleApiError } from '../services/api';
import './styles/Profile.css';

const Profile = () => {
  const [profile, setProfile] = useState(null);
  const [userPosts, setUserPosts] = useState([]);
  const [activeTab, setActiveTab] = useState('reviews');
  const [loading, setLoading] = useState(true);
  const [postsLoading, setPostsLoading] = useState(false);
  const [error, setError] = useState(null);

  const currentUserId = 'current-user-id';

  // Load profile data
  useEffect(() => {
    const loadProfile = async () => {
      try {
        setLoading(true);
        const response = await profilesAPI.getById(currentUserId);
        setProfile(response.data);
        setError(null);
      } catch (err) {
        const errorInfo = handleApiError(err);
        setError(errorInfo.message);
      } finally {
        setLoading(false);
      }
    };

    loadProfile();
  }, [currentUserId]);

  // Load user posts when tab changes
  useEffect(() => {
    const loadUserPosts = async () => {
      try {
        setPostsLoading(true);
        let response;
        
        if (activeTab === 'reviews') {
          response = await reviewsAPI.getAll({ userId: currentUserId });
        } else {
          response = await complaintsAPI.getAll({ userId: currentUserId });
        }
        
        setUserPosts(response.data[activeTab] || []);
        setError(null);
      } catch (err) {
        const errorInfo = handleApiError(err);
        setError(errorInfo.message);
      } finally {
        setPostsLoading(false);
      }
    };

    loadUserPosts();
  }, [activeTab, currentUserId]);

  const tabs = [
    { key: 'reviews', label: 'Reviews', icon: '⭐' },
    { key: 'complaints', label: 'Complaints', icon: '📢' }
  ];

  if (loading) {
    return (
      <div className="profile-page">
        <div className="loading-container">
          <LoadingSpinner size="large" text="Loading profile..." center />
        </div>
      </div>
    );
  }

  if (error && !profile) {
    return (
      <div className="profile-page">
        <div className="error-container">
          <div className="error-message">
            <span className="error-icon">⚠️</span>
            <span>{error}</span>
            <Button
              variant="primary"
              onClick={() => window.location.reload()}
            >
              Retry
            </Button>
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className="profile-page">
      {/* Profile Header */}
      <div className="profile-header">
        <div className="profile-info">
          <div className="profile-avatar">
            <img 
              src={profile?.avatar || '/default-avatar.png'} 
              alt={profile?.name}
              onError={(e) => e.target.src = '/default-avatar.png'}
            />
          </div>
          <div className="profile-details">
            <h1 className="profile-name">{profile?.name || 'User'}</h1>
            <p className="profile-handle">@{profile?.handle || 'user'}</p>
            <p className="profile-bio">{profile?.bio || 'No bio available'}</p>
            
            <div className="profile-meta">
              <span className="meta-item">
                <strong>{profile?.reviewCount || 0}</strong> Reviews
              </span>
              <span className="meta-item">
                <strong>{profile?.complaintCount || 0}</strong> Complaints
              </span>
              <span className="meta-item">
                Joined {new Date(profile?.createdAt).toLocaleDateString('en-US', {
                  month: 'long',
                  year: 'numeric'
                })}
              </span>
            </div>
          </div>
        </div>
        
        <div className="profile-actions">
          <Button variant="secondary" icon="⚙️">
            Edit Profile
          </Button>
        </div>
      </div>

      {/* Stats Section */}
      <div className="profile-stats">
        <div className="stat-card">
          <div className="stat-value">{profile?.stats?.totalLikes || 0}</div>
          <div className="stat-label">Total Likes</div>
        </div>
        <div className="stat-card">
          <div className="stat-value">{profile?.stats?.totalComments || 0}</div>
          <div className="stat-label">Comments</div>
        </div>
        <div className="stat-card">
          <div className="stat-value">{profile?.stats?.avgRating || 0}</div>
          <div className="stat-label">Avg Rating</div>
        </div>
        <div className="stat-card">
          <div className="stat-value">{profile?.stats?.resolvedComplaints || 0}</div>
          <div className="stat-label">Resolved</div>
        </div>
      </div>

      {/* Navigation Tabs */}
      <div className="profile-nav">
        {tabs.map(tab => (
          <button
            key={tab.key}
            className={`nav-tab ${activeTab === tab.key ? 'active' : ''}`}
            onClick={() => setActiveTab(tab.key)}
          >
            <span className="tab-icon">{tab.icon}</span>
            <span className="tab-label">{tab.label}</span>
            <span className="tab-count">
              {tab.key === 'reviews' ? profile?.reviewCount || 0 : profile?.complaintCount || 0}
            </span>
          </button>
        ))}
      </div>

      {/* Content Section */}
      <div className="profile-content">
        {postsLoading ? (
          <div className="loading-container">
            <LoadingSpinner size="medium" text={`Loading ${activeTab}...`} center />
          </div>
        ) : userPosts.length === 0 ? (
          <div className="empty-state">
            <div className="empty-state-icon">
              {activeTab === 'reviews' ? '⭐' : '📢'}
            </div>
            <h3 className="empty-state-title">
              No {activeTab} yet
            </h3>
            <p className="empty-state-description">
              {activeTab === 'reviews' 
                ? "You haven't written any reviews yet. Share your campus experiences!"
                : "You haven't filed any complaints yet. Report issues to help improve campus life."
              }
            </p>
            <Button
              variant="primary"
              icon={activeTab === 'reviews' ? '✍️' : '📢'}
            >
              {activeTab === 'reviews' ? 'Write Review' : 'File Complaint'}
            </Button>
          </div>
        ) : (
          <div className="posts-feed">
            {userPosts.map(post => 
              activeTab === 'reviews' ? (
                <ReviewCard
                  key={post.id}
                  review={post}
                  currentUserId={currentUserId}
                />
              ) : (
                <ComplaintCard
                  key={post.id}
                  complaint={post}
                  currentUserId={currentUserId}
                />
              )
            )}
          </div>
        )}
      </div>
    </div>
  );
};

export default Profile;
```

## 📝 Next Steps

1. **Create Modal Component** - For forms and confirmations
2. **Add ComplaintForm Component** - Complete form implementation
3. **Implement Authentication** - User login/signup system
4. **Add Real-time Updates** - WebSocket integration
5. **Optimize Performance** - Pagination, lazy loading

---

**Next**: Proceed to `05_FRONTEND/05_INTEGRATION.md` to integrate with backend APIs.