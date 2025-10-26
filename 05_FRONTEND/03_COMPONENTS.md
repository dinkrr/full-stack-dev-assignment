# Frontend Components - Campus Voice

## 🎯 Overview

This guide covers creating the core components for the Campus Voice application, including cards, forms, and interactive elements that make up the user interface.

## 📁 Component Structure

```
src/components/
├── cards/
│   ├── ReviewCard.js           # Individual review display
│   ├── ComplaintCard.js        # Individual complaint display
│   └── PostCard.js             # Generic post component
├── forms/
│   ├── ReviewForm.js           # Create/edit review form
│   ├── ComplaintForm.js        # Create/edit complaint form
│   └── FormElements.js         # Reusable form elements
├── ui/
│   ├── Button.js               # Button component
│   ├── Modal.js                # Modal/dialog component
│   ├── Dropdown.js             # Dropdown menu
│   └── Toast.js                # Notification toasts
└── styles/
    ├── cards/
    ├── forms/
    └── ui/
```

## 🃏 Card Components

### src/components/cards/ReviewCard.js

```jsx
import React, { useState } from 'react';
import { formatDistanceToNow } from 'date-fns';
import Button from '../ui/Button';
import './styles/ReviewCard.css';

const ReviewCard = ({ 
  review, 
  onEdit, 
  onDelete, 
  onInteract,
  currentUserId 
}) => {
  const [isExpanded, setIsExpanded] = useState(false);
  const [isLiked, setIsLiked] = useState(review.isLiked || false);
  const [likeCount, setLikeCount] = useState(review.likeCount || 0);

  const handleLike = async () => {
    try {
      const newLikedState = !isLiked;
      const newCount = newLikedState ? likeCount + 1 : likeCount - 1;
      
      setIsLiked(newLikedState);
      setLikeCount(newCount);
      
      // Call parent handler for API call
      if (onInteract) {
        await onInteract(review.id, 'like', newLikedState);
      }
    } catch (error) {
      // Revert on error
      setIsLiked(!isLiked);
      setLikeCount(likeCount);
      console.error('Failed to update like:', error);
    }
  };

  const handleShare = () => {
    if (navigator.share) {
      navigator.share({
        title: `Review: ${review.title}`,
        text: review.content,
        url: window.location.href
      });
    } else {
      // Fallback: copy to clipboard
      navigator.clipboard.writeText(window.location.href);
    }
  };

  const getRatingStars = (rating) => {
    return '⭐'.repeat(rating) + '☆'.repeat(5 - rating);
  };

  const getCategoryColor = (category) => {
    const colors = {
      'academics': 'var(--green)',
      'facilities': 'var(--twitter-blue)',
      'food': 'var(--orange)',
      'hostel': 'var(--yellow)',
      'transport': 'var(--red)',
      'general': 'var(--gray-600)'
    };
    return colors[category] || colors.general;
  };

  const isOwner = currentUserId === review.userId;
  const shouldTruncate = review.content.length > 280;
  const displayContent = shouldTruncate && !isExpanded 
    ? review.content.substring(0, 280) + '...' 
    : review.content;

  return (
    <div className="review-card">
      {/* Header */}
      <div className="card-header">
        <div className="user-info">
          <div className="user-avatar">
            <img 
              src={review.userAvatar || '/default-avatar.png'} 
              alt={review.userName}
              onError={(e) => e.target.src = '/default-avatar.png'}
            />
          </div>
          <div className="user-details">
            <span className="user-name">{review.userName}</span>
            <span className="user-handle">@{review.userHandle}</span>
            <span className="timestamp">
              {formatDistanceToNow(new Date(review.createdAt), { addSuffix: true })}
            </span>
          </div>
        </div>
        
        {isOwner && (
          <div className="card-actions">
            <Button
              variant="ghost"
              size="small"
              onClick={() => onEdit && onEdit(review)}
              aria-label="Edit review"
            >
              ✏️
            </Button>
            <Button
              variant="ghost"
              size="small"
              onClick={() => onDelete && onDelete(review.id)}
              aria-label="Delete review"
            >
              🗑️
            </Button>
          </div>
        )}
      </div>

      {/* Content */}
      <div className="card-content">
        <div className="review-meta">
          <span 
            className="category-tag"
            style={{ backgroundColor: getCategoryColor(review.category) }}
          >
            {review.category}
          </span>
          <div className="rating">
            <span className="rating-stars">{getRatingStars(review.rating)}</span>
            <span className="rating-value">{review.rating}/5</span>
          </div>
        </div>

        <h3 className="review-title">{review.title}</h3>
        
        <p className="review-content">
          {displayContent}
          {shouldTruncate && (
            <button
              className="expand-button"
              onClick={() => setIsExpanded(!isExpanded)}
            >
              {isExpanded ? 'Show less' : 'Show more'}
            </button>
          )}
        </p>

        {review.images && review.images.length > 0 && (
          <div className="review-images">
            {review.images.map((image, index) => (
              <img
                key={index}
                src={image}
                alt={`Review image ${index + 1}`}
                className="review-image"
                loading="lazy"
              />
            ))}
          </div>
        )}
      </div>

      {/* Footer */}
      <div className="card-footer">
        <div className="interaction-buttons">
          <Button
            variant="ghost"
            size="small"
            onClick={handleLike}
            className={`like-button ${isLiked ? 'liked' : ''}`}
            aria-label={isLiked ? 'Unlike review' : 'Like review'}
          >
            <span className="icon">{isLiked ? '❤️' : '🤍'}</span>
            <span className="count">{likeCount}</span>
          </Button>

          <Button
            variant="ghost"
            size="small"
            onClick={() => {/* Handle comment */}}
            aria-label="Comment on review"
          >
            <span className="icon">💬</span>
            <span className="count">{review.commentCount || 0}</span>
          </Button>

          <Button
            variant="ghost"
            size="small"
            onClick={handleShare}
            aria-label="Share review"
          >
            <span className="icon">🔄</span>
          </Button>

          <Button
            variant="ghost"
            size="small"
            onClick={() => {/* Handle bookmark */}}
            aria-label="Bookmark review"
          >
            <span className="icon">🔖</span>
          </Button>
        </div>
      </div>
    </div>
  );
};

export default ReviewCard;
```

### src/components/cards/styles/ReviewCard.css

```css
.review-card {
  background-color: var(--black);
  border: 1px solid var(--gray-800);
  border-radius: 0;
  padding: var(--space-4);
  transition: all 0.2s ease;
  cursor: pointer;
  border-bottom: 1px solid var(--gray-800);
}

.review-card:hover {
  background-color: rgba(255, 255, 255, 0.03);
}

.review-card:last-child {
  border-bottom: none;
}

/* Header */
.card-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  margin-bottom: var(--space-3);
}

.user-info {
  display: flex;
  align-items: center;
  gap: var(--space-3);
}

.user-avatar {
  width: 40px;
  height: 40px;
  border-radius: 50%;
  overflow: hidden;
}

.user-avatar img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.user-details {
  display: flex;
  flex-direction: column;
  gap: var(--space-1);
}

.user-name {
  font-weight: bold;
  color: var(--white);
  font-size: var(--font-size-sm);
}

.user-handle {
  color: var(--gray-600);
  font-size: var(--font-size-xs);
}

.timestamp {
  color: var(--gray-600);
  font-size: var(--font-size-xs);
}

.card-actions {
  display: flex;
  gap: var(--space-1);
  opacity: 0;
  transition: opacity 0.2s ease;
}

.review-card:hover .card-actions {
  opacity: 1;
}

/* Content */
.card-content {
  margin-bottom: var(--space-4);
}

.review-meta {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: var(--space-3);
}

.category-tag {
  padding: var(--space-1) var(--space-2);
  border-radius: 12px;
  font-size: var(--font-size-xs);
  font-weight: bold;
  color: var(--white);
  text-transform: uppercase;
}

.rating {
  display: flex;
  align-items: center;
  gap: var(--space-2);
}

.rating-stars {
  font-size: var(--font-size-sm);
}

.rating-value {
  font-size: var(--font-size-xs);
  color: var(--gray-600);
  font-weight: bold;
}

.review-title {
  font-size: var(--font-size-base);
  font-weight: bold;
  color: var(--white);
  margin-bottom: var(--space-2);
  line-height: 1.3;
}

.review-content {
  color: var(--white);
  line-height: 1.5;
  margin-bottom: var(--space-3);
}

.expand-button {
  color: var(--twitter-blue);
  background: none;
  border: none;
  cursor: pointer;
  font-size: var(--font-size-sm);
  margin-left: var(--space-1);
}

.expand-button:hover {
  text-decoration: underline;
}

.review-images {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(120px, 1fr));
  gap: var(--space-2);
  margin-top: var(--space-3);
  border-radius: 12px;
  overflow: hidden;
}

.review-image {
  width: 100%;
  height: 120px;
  object-fit: cover;
  border-radius: 8px;
}

/* Footer */
.card-footer {
  border-top: 1px solid var(--gray-800);
  padding-top: var(--space-3);
}

.interaction-buttons {
  display: flex;
  justify-content: space-between;
  max-width: 400px;
}

.interaction-buttons .btn {
  display: flex;
  align-items: center;
  gap: var(--space-1);
  padding: var(--space-2);
  border-radius: 20px;
  transition: all 0.2s ease;
  color: var(--gray-600);
}

.interaction-buttons .btn:hover {
  background-color: var(--gray-900);
  color: var(--white);
}

.like-button.liked {
  color: var(--red);
}

.like-button.liked .icon {
  animation: heartBeat 0.3s ease;
}

@keyframes heartBeat {
  0% { transform: scale(1); }
  50% { transform: scale(1.2); }
  100% { transform: scale(1); }
}

.icon {
  font-size: var(--font-size-sm);
}

.count {
  font-size: var(--font-size-xs);
  font-weight: bold;
}

/* Responsive Design */
@media (max-width: 768px) {
  .review-card {
    padding: var(--space-3);
  }
  
  .user-info {
    gap: var(--space-2);
  }
  
  .user-avatar {
    width: 32px;
    height: 32px;
  }
  
  .review-meta {
    flex-direction: column;
    align-items: flex-start;
    gap: var(--space-2);
  }
  
  .review-images {
    grid-template-columns: repeat(2, 1fr);
  }
  
  .interaction-buttons {
    max-width: none;
  }
}

/* Accessibility */
@media (prefers-reduced-motion: reduce) {
  .review-card,
  .card-actions,
  .interaction-buttons .btn {
    transition: none;
  }
  
  .like-button.liked .icon {
    animation: none;
  }
}
```

### src/components/cards/ComplaintCard.js

```jsx
import React, { useState } from 'react';
import { formatDistanceToNow } from 'date-fns';
import Button from '../ui/Button';
import './styles/ComplaintCard.css';

const ComplaintCard = ({ 
  complaint, 
  onEdit, 
  onDelete, 
  onStatusUpdate,
  onSupport,
  currentUserId 
}) => {
  const [isExpanded, setIsExpanded] = useState(false);
  const [isSupported, setIsSupported] = useState(complaint.isSupported || false);
  const [supportCount, setSupportCount] = useState(complaint.supportCount || 0);

  const handleSupport = async () => {
    try {
      const newSupportedState = !isSupported;
      const newCount = newSupportedState ? supportCount + 1 : supportCount - 1;
      
      setIsSupported(newSupportedState);
      setSupportCount(newCount);
      
      if (onSupport) {
        await onSupport(complaint.id, newSupportedState);
      }
    } catch (error) {
      setIsSupported(!isSupported);
      setSupportCount(supportCount);
      console.error('Failed to update support:', error);
    }
  };

  const getStatusColor = (status) => {
    const colors = {
      'open': 'var(--red)',
      'in-progress': 'var(--yellow)',
      'resolved': 'var(--green)',
      'closed': 'var(--gray-600)'
    };
    return colors[status] || colors.open;
  };

  const getStatusIcon = (status) => {
    const icons = {
      'open': '🔴',
      'in-progress': '🟡',
      'resolved': '🟢',
      'closed': '⚫'
    };
    return icons[status] || icons.open;
  };

  const getPriorityColor = (priority) => {
    const colors = {
      'low': 'var(--green)',
      'medium': 'var(--yellow)',
      'high': 'var(--orange)',
      'urgent': 'var(--red)'
    };
    return colors[priority] || colors.medium;
  };

  const getCategoryColor = (category) => {
    const colors = {
      'infrastructure': 'var(--orange)',
      'security': 'var(--red)',
      'cleanliness': 'var(--green)',
      'services': 'var(--twitter-blue)',
      'academic': 'var(--yellow)',
      'general': 'var(--gray-600)'
    };
    return colors[category] || colors.general;
  };

  const isOwner = currentUserId === complaint.userId;
  const shouldTruncate = complaint.description.length > 280;
  const displayContent = shouldTruncate && !isExpanded 
    ? complaint.description.substring(0, 280) + '...' 
    : complaint.description;

  return (
    <div className={`complaint-card priority-${complaint.priority}`}>
      {/* Header */}
      <div className="card-header">
        <div className="user-info">
          <div className="user-avatar">
            <img 
              src={complaint.userAvatar || '/default-avatar.png'} 
              alt={complaint.userName}
              onError={(e) => e.target.src = '/default-avatar.png'}
            />
          </div>
          <div className="user-details">
            <span className="user-name">{complaint.userName}</span>
            <span className="user-handle">@{complaint.userHandle}</span>
            <span className="timestamp">
              {formatDistanceToNow(new Date(complaint.createdAt), { addSuffix: true })}
            </span>
          </div>
        </div>
        
        {isOwner && (
          <div className="card-actions">
            <Button
              variant="ghost"
              size="small"
              onClick={() => onEdit && onEdit(complaint)}
              aria-label="Edit complaint"
            >
              ✏️
            </Button>
            <Button
              variant="ghost"
              size="small"
              onClick={() => onDelete && onDelete(complaint.id)}
              aria-label="Delete complaint"
            >
              🗑️
            </Button>
          </div>
        )}
      </div>

      {/* Content */}
      <div className="card-content">
        <div className="complaint-meta">
          <div className="meta-tags">
            <span 
              className="category-tag"
              style={{ backgroundColor: getCategoryColor(complaint.category) }}
            >
              {complaint.category}
            </span>
            <span 
              className="priority-tag"
              style={{ backgroundColor: getPriorityColor(complaint.priority) }}
            >
              {complaint.priority}
            </span>
          </div>
          
          <div className="status-info">
            <span 
              className="status-badge"
              style={{ color: getStatusColor(complaint.status) }}
            >
              {getStatusIcon(complaint.status)} {complaint.status}
            </span>
          </div>
        </div>

        <h3 className="complaint-title">{complaint.title}</h3>
        
        {complaint.location && (
          <div className="location-info">
            📍 {complaint.location}
          </div>
        )}
        
        <p className="complaint-description">
          {displayContent}
          {shouldTruncate && (
            <button
              className="expand-button"
              onClick={() => setIsExpanded(!isExpanded)}
            >
              {isExpanded ? 'Show less' : 'Show more'}
            </button>
          )}
        </p>

        {complaint.images && complaint.images.length > 0 && (
          <div className="complaint-images">
            {complaint.images.map((image, index) => (
              <img
                key={index}
                src={image}
                alt={`Complaint evidence ${index + 1}`}
                className="complaint-image"
                loading="lazy"
              />
            ))}
          </div>
        )}

        {complaint.lastUpdate && (
          <div className="last-update">
            <strong>Last Update:</strong> {complaint.lastUpdate}
            <span className="update-time">
              {formatDistanceToNow(new Date(complaint.updatedAt), { addSuffix: true })}
            </span>
          </div>
        )}
      </div>

      {/* Footer */}
      <div className="card-footer">
        <div className="interaction-buttons">
          <Button
            variant="ghost"
            size="small"
            onClick={handleSupport}
            className={`support-button ${isSupported ? 'supported' : ''}`}
            aria-label={isSupported ? 'Remove support' : 'Support complaint'}
          >
            <span className="icon">{isSupported ? '👍' : '👍🏻'}</span>
            <span className="count">{supportCount}</span>
          </Button>

          <Button
            variant="ghost"
            size="small"
            onClick={() => {/* Handle comment */}}
            aria-label="Comment on complaint"
          >
            <span className="icon">💬</span>
            <span className="count">{complaint.commentCount || 0}</span>
          </Button>

          <Button
            variant="ghost"
            size="small"
            onClick={() => {/* Handle share */}}
            aria-label="Share complaint"
          >
            <span className="icon">📤</span>
          </Button>

          {complaint.status !== 'resolved' && complaint.status !== 'closed' && (
            <Button
              variant="ghost"
              size="small"
              onClick={() => {/* Handle follow up */}}
              aria-label="Follow up on complaint"
            >
              <span className="icon">🔔</span>
            </Button>
          )}
        </div>
      </div>
    </div>
  );
};

export default ComplaintCard;
```

## 📝 Form Components

### src/components/forms/ReviewForm.js

```jsx
import React, { useState, useEffect } from 'react';
import Button from '../ui/Button';
import './styles/ReviewForm.css';

const ReviewForm = ({ 
  initialData = null, 
  onSubmit, 
  onCancel,
  isLoading = false 
}) => {
  const [formData, setFormData] = useState({
    title: '',
    content: '',
    category: 'general',
    rating: 5,
    images: []
  });
  
  const [errors, setErrors] = useState({});
  const [imagePreview, setImagePreview] = useState([]);

  // Populate form for editing
  useEffect(() => {
    if (initialData) {
      setFormData({
        title: initialData.title || '',
        content: initialData.content || '',
        category: initialData.category || 'general',
        rating: initialData.rating || 5,
        images: initialData.images || []
      });
      setImagePreview(initialData.images || []);
    }
  }, [initialData]);

  const categories = [
    { value: 'academics', label: 'Academics' },
    { value: 'facilities', label: 'Facilities' },
    { value: 'food', label: 'Food & Dining' },
    { value: 'hostel', label: 'Hostel' },
    { value: 'transport', label: 'Transport' },
    { value: 'general', label: 'General' }
  ];

  const handleInputChange = (e) => {
    const { name, value } = e.target;
    setFormData(prev => ({
      ...prev,
      [name]: value
    }));
    
    // Clear error when user starts typing
    if (errors[name]) {
      setErrors(prev => ({
        ...prev,
        [name]: ''
      }));
    }
  };

  const handleRatingChange = (rating) => {
    setFormData(prev => ({
      ...prev,
      rating
    }));
  };

  const handleImageUpload = (e) => {
    const files = Array.from(e.target.files);
    
    if (files.length + formData.images.length > 4) {
      setErrors(prev => ({
        ...prev,
        images: 'Maximum 4 images allowed'
      }));
      return;
    }

    // Create preview URLs
    const newPreviews = files.map(file => URL.createObjectURL(file));
    setImagePreview(prev => [...prev, ...newPreviews]);
    
    setFormData(prev => ({
      ...prev,
      images: [...prev.images, ...files]
    }));
    
    if (errors.images) {
      setErrors(prev => ({
        ...prev,
        images: ''
      }));
    }
  };

  const removeImage = (index) => {
    setFormData(prev => ({
      ...prev,
      images: prev.images.filter((_, i) => i !== index)
    }));
    setImagePreview(prev => {
      const newPreviews = prev.filter((_, i) => i !== index);
      // Revoke object URL to prevent memory leak
      URL.revokeObjectURL(prev[index]);
      return newPreviews;
    });
  };

  const validateForm = () => {
    const newErrors = {};

    if (!formData.title.trim()) {
      newErrors.title = 'Title is required';
    } else if (formData.title.length > 100) {
      newErrors.title = 'Title must be 100 characters or less';
    }

    if (!formData.content.trim()) {
      newErrors.content = 'Review content is required';
    } else if (formData.content.length > 1000) {
      newErrors.content = 'Review must be 1000 characters or less';
    }

    if (formData.rating < 1 || formData.rating > 5) {
      newErrors.rating = 'Rating must be between 1 and 5';
    }

    setErrors(newErrors);
    return Object.keys(newErrors).length === 0;
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    
    if (!validateForm()) {
      return;
    }

    try {
      await onSubmit(formData);
    } catch (error) {
      setErrors({
        submit: 'Failed to submit review. Please try again.'
      });
    }
  };

  const getRatingLabel = (rating) => {
    const labels = {
      1: 'Poor',
      2: 'Fair',
      3: 'Good',
      4: 'Very Good',
      5: 'Excellent'
    };
    return labels[rating];
  };

  return (
    <form className="review-form" onSubmit={handleSubmit}>
      <div className="form-header">
        <h2>{initialData ? 'Edit Review' : 'Write a Review'}</h2>
        <p>Share your experience with the campus community</p>
      </div>

      {/* Title */}
      <div className="form-group">
        <label htmlFor="title" className="form-label">
          Title *
        </label>
        <input
          type="text"
          id="title"
          name="title"
          value={formData.title}
          onChange={handleInputChange}
          className={`form-input ${errors.title ? 'error' : ''}`}
          placeholder="Summarize your review..."
          maxLength={100}
        />
        {errors.title && <span className="form-error">{errors.title}</span>}
        <span className="character-count">{formData.title.length}/100</span>
      </div>

      {/* Category and Rating Row */}
      <div className="form-row">
        <div className="form-group">
          <label htmlFor="category" className="form-label">
            Category
          </label>
          <select
            id="category"
            name="category"
            value={formData.category}
            onChange={handleInputChange}
            className="form-select"
          >
            {categories.map(category => (
              <option key={category.value} value={category.value}>
                {category.label}
              </option>
            ))}
          </select>
        </div>

        <div className="form-group">
          <label className="form-label">
            Rating * - {getRatingLabel(formData.rating)}
          </label>
          <div className="rating-input">
            {[1, 2, 3, 4, 5].map(star => (
              <button
                key={star}
                type="button"
                className={`star-button ${star <= formData.rating ? 'active' : ''}`}
                onClick={() => handleRatingChange(star)}
                aria-label={`Rate ${star} stars`}
              >
                ⭐
              </button>
            ))}
          </div>
          {errors.rating && <span className="form-error">{errors.rating}</span>}
        </div>
      </div>

      {/* Content */}
      <div className="form-group">
        <label htmlFor="content" className="form-label">
          Review Content *
        </label>
        <textarea
          id="content"
          name="content"
          value={formData.content}
          onChange={handleInputChange}
          className={`form-textarea ${errors.content ? 'error' : ''}`}
          placeholder="Share your detailed experience..."
          rows={6}
          maxLength={1000}
        />
        {errors.content && <span className="form-error">{errors.content}</span>}
        <span className="character-count">{formData.content.length}/1000</span>
      </div>

      {/* Image Upload */}
      <div className="form-group">
        <label className="form-label">
          Images (Optional)
        </label>
        <div className="image-upload-area">
          <input
            type="file"
            id="images"
            multiple
            accept="image/*"
            onChange={handleImageUpload}
            className="image-input"
            disabled={formData.images.length >= 4}
          />
          <label htmlFor="images" className="image-upload-label">
            <span className="upload-icon">📷</span>
            <span>Add photos (up to 4)</span>
          </label>
        </div>
        
        {errors.images && <span className="form-error">{errors.images}</span>}
        
        {imagePreview.length > 0 && (
          <div className="image-preview">
            {imagePreview.map((preview, index) => (
              <div key={index} className="preview-item">
                <img src={preview} alt={`Preview ${index + 1}`} />
                <button
                  type="button"
                  className="remove-image"
                  onClick={() => removeImage(index)}
                  aria-label="Remove image"
                >
                  ❌
                </button>
              </div>
            ))}
          </div>
        )}
      </div>

      {/* Submit Error */}
      {errors.submit && (
        <div className="form-error submit-error">{errors.submit}</div>
      )}

      {/* Actions */}
      <div className="form-actions">
        <Button
          type="button"
          variant="secondary"
          onClick={onCancel}
          disabled={isLoading}
        >
          Cancel
        </Button>
        <Button
          type="submit"
          variant="primary"
          disabled={isLoading}
          loading={isLoading}
        >
          {initialData ? 'Update Review' : 'Post Review'}
        </Button>
      </div>
    </form>
  );
};

export default ReviewForm;
```

## 🎨 UI Components

### src/components/ui/Button.js

```jsx
import React from 'react';
import LoadingSpinner from '../LoadingSpinner';
import './styles/Button.css';

const Button = ({
  children,
  variant = 'primary',
  size = 'medium',
  loading = false,
  disabled = false,
  icon = null,
  className = '',
  onClick,
  type = 'button',
  ...props
}) => {
  const baseClass = 'btn';
  const variantClass = `btn-${variant}`;
  const sizeClass = `btn-${size}`;
  const disabledClass = (disabled || loading) ? 'btn-disabled' : '';
  const loadingClass = loading ? 'btn-loading' : '';
  
  const buttonClass = [
    baseClass,
    variantClass,
    sizeClass,
    disabledClass,
    loadingClass,
    className
  ].filter(Boolean).join(' ');

  const handleClick = (e) => {
    if (disabled || loading) {
      e.preventDefault();
      return;
    }
    if (onClick) {
      onClick(e);
    }
  };

  return (
    <button
      type={type}
      className={buttonClass}
      onClick={handleClick}
      disabled={disabled || loading}
      {...props}
    >
      {loading && (
        <LoadingSpinner 
          size="small" 
          color={variant === 'primary' ? 'white' : 'blue'} 
        />
      )}
      {icon && !loading && <span className="btn-icon">{icon}</span>}
      <span className={`btn-content ${loading ? 'loading' : ''}`}>
        {children}
      </span>
    </button>
  );
};

export default Button;
```

### src/components/ui/styles/Button.css

```css
.btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: var(--space-2);
  border: none;
  border-radius: 20px;
  font-family: inherit;
  font-weight: bold;
  cursor: pointer;
  transition: all 0.2s ease;
  text-decoration: none;
  position: relative;
  overflow: hidden;
}

.btn:focus-visible {
  outline: 2px solid var(--twitter-blue);
  outline-offset: 2px;
}

/* Variants */
.btn-primary {
  background-color: var(--twitter-blue);
  color: var(--white);
  border: 1px solid var(--twitter-blue);
}

.btn-primary:hover:not(.btn-disabled) {
  background-color: #1a8cd8;
  border-color: #1a8cd8;
  transform: translateY(-1px);
}

.btn-secondary {
  background-color: transparent;
  color: var(--white);
  border: 1px solid var(--gray-800);
}

.btn-secondary:hover:not(.btn-disabled) {
  background-color: var(--gray-900);
  border-color: var(--gray-700);
}

.btn-ghost {
  background-color: transparent;
  color: var(--gray-600);
  border: 1px solid transparent;
}

.btn-ghost:hover:not(.btn-disabled) {
  background-color: var(--gray-900);
  color: var(--white);
}

.btn-danger {
  background-color: var(--red);
  color: var(--white);
  border: 1px solid var(--red);
}

.btn-danger:hover:not(.btn-disabled) {
  background-color: #e1005e;
  border-color: #e1005e;
  transform: translateY(-1px);
}

.btn-success {
  background-color: var(--green);
  color: var(--white);
  border: 1px solid var(--green);
}

.btn-success:hover:not(.btn-disabled) {
  background-color: #009c6b;
  border-color: #009c6b;
  transform: translateY(-1px);
}

/* Sizes */
.btn-small {
  padding: var(--space-1) var(--space-3);
  font-size: var(--font-size-xs);
  border-radius: 16px;
}

.btn-medium {
  padding: var(--space-3) var(--space-4);
  font-size: var(--font-size-sm);
}

.btn-large {
  padding: var(--space-4) var(--space-6);
  font-size: var(--font-size-base);
  border-radius: 24px;
}

/* States */
.btn-disabled {
  opacity: 0.5;
  cursor: not-allowed;
  transform: none !important;
}

.btn-loading {
  cursor: wait;
}

.btn-loading .btn-content {
  opacity: 0.7;
}

/* Icon */
.btn-icon {
  display: flex;
  align-items: center;
  font-size: 1em;
}

/* Content */
.btn-content {
  transition: opacity 0.2s ease;
}

.btn-content.loading {
  opacity: 0.7;
}

/* Responsive */
@media (max-width: 768px) {
  .btn-large {
    padding: var(--space-3) var(--space-5);
    font-size: var(--font-size-sm);
  }
  
  .btn-medium {
    padding: var(--space-2) var(--space-3);
    font-size: var(--font-size-xs);
  }
}

/* Accessibility */
@media (prefers-reduced-motion: reduce) {
  .btn {
    transition: none;
    transform: none !important;
  }
}

/* Special button states */
.like-button.liked {
  color: var(--red) !important;
}

.support-button.supported {
  color: var(--twitter-blue) !important;
}
```

## 📝 Next Steps

1. **Create Page Components** - Build Reviews, Complaints, Profile pages
2. **Add Modal Component** - For forms and confirmations  
3. **Implement Toast Notifications** - User feedback system
4. **Add More Form Components** - ComplaintForm, etc.
5. **Connect to API** - Integrate with backend services

---

**Next**: Proceed to `05_FRONTEND/04_PAGES.md` to build the main page components.