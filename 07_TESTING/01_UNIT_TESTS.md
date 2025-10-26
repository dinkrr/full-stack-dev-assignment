# Unit Testing Guide - Campus Voice

## 🎯 Overview

This guide covers comprehensive unit testing strategies for the Campus Voice application, including frontend component tests, backend service tests, and utility function tests.

## 🧪 Frontend Unit Tests

### Component Testing Setup

Install testing dependencies:

```bash
npm install --save-dev @testing-library/react @testing-library/jest-dom @testing-library/user-event jest-environment-jsdom
```

### Jest Configuration for React

Update `jest.config.js`:

```javascript
export default {
  testEnvironment: 'jsdom',
  setupFilesAfterEnv: ['<rootDir>/src/setupTests.js'],
  moduleNameMapping: {
    '\\.(css|less|scss|sass)$': 'identity-obj-proxy',
    '\\.(jpg|jpeg|png|gif|eot|otf|webp|svg|ttf|woff|woff2|mp4|webm|wav|mp3|m4a|aac|oga)$': '<rootDir>/src/__mocks__/fileMock.js'
  },
  transform: {
    '^.+\\.(js|jsx)$': 'babel-jest'
  },
  collectCoverageFrom: [
    'src/**/*.{js,jsx}',
    '!src/index.js',
    '!src/serviceWorker.js',
    '!src/**/*.test.{js,jsx}'
  ],
  coverageThreshold: {
    global: {
      branches: 80,
      functions: 80,
      lines: 80,
      statements: 80
    }
  }
};
```

### Test Setup File

Create `src/setupTests.js`:

```javascript
import '@testing-library/jest-dom';

// Mock global objects
global.URL.createObjectURL = jest.fn(() => 'mocked-url');
global.URL.revokeObjectURL = jest.fn();

// Mock localStorage
const localStorageMock = {
  getItem: jest.fn(),
  setItem: jest.fn(),
  removeItem: jest.fn(),
  clear: jest.fn(),
};
global.localStorage = localStorageMock;

// Mock IntersectionObserver
global.IntersectionObserver = class IntersectionObserver {
  constructor() {}
  disconnect() {}
  observe() {}
  unobserve() {}
};

// Mock ResizeObserver
global.ResizeObserver = class ResizeObserver {
  constructor() {}
  disconnect() {}
  observe() {}
  unobserve() {}
};

// Mock window.matchMedia
Object.defineProperty(window, 'matchMedia', {
  writable: true,
  value: jest.fn().mockImplementation(query => ({
    matches: false,
    media: query,
    onchange: null,
    addListener: jest.fn(),
    removeListener: jest.fn(),
    addEventListener: jest.fn(),
    removeEventListener: jest.fn(),
    dispatchEvent: jest.fn(),
  })),
});
```

### Component Tests

#### Button Component Tests

`src/components/ui/__tests__/Button.test.js`:

```javascript
import React from 'react';
import { render, screen, fireEvent } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import Button from '../Button';

describe('Button Component', () => {
  test('renders button with text', () => {
    render(<Button>Click me</Button>);
    expect(screen.getByRole('button', { name: /click me/i })).toBeInTheDocument();
  });

  test('applies variant classes correctly', () => {
    render(<Button variant="primary">Primary Button</Button>);
    const button = screen.getByRole('button');
    expect(button).toHaveClass('btn-primary');
  });

  test('applies size classes correctly', () => {
    render(<Button size="large">Large Button</Button>);
    const button = screen.getByRole('button');
    expect(button).toHaveClass('btn-large');
  });

  test('handles click events', async () => {
    const handleClick = jest.fn();
    const user = userEvent.setup();
    
    render(<Button onClick={handleClick}>Click me</Button>);
    
    await user.click(screen.getByRole('button'));
    expect(handleClick).toHaveBeenCalledTimes(1);
  });

  test('shows loading state', () => {
    render(<Button loading>Loading Button</Button>);
    const button = screen.getByRole('button');
    
    expect(button).toHaveClass('btn-loading');
    expect(button).toBeDisabled();
    expect(screen.getByText('Loading Button')).toBeInTheDocument();
  });

  test('disables button when disabled prop is true', () => {
    render(<Button disabled>Disabled Button</Button>);
    const button = screen.getByRole('button');
    
    expect(button).toBeDisabled();
    expect(button).toHaveClass('btn-disabled');
  });

  test('prevents click when disabled', async () => {
    const handleClick = jest.fn();
    const user = userEvent.setup();
    
    render(<Button disabled onClick={handleClick}>Disabled Button</Button>);
    
    await user.click(screen.getByRole('button'));
    expect(handleClick).not.toHaveBeenCalled();
  });

  test('renders with icon', () => {
    render(<Button icon="⭐">Icon Button</Button>);
    expect(screen.getByText('⭐')).toBeInTheDocument();
    expect(screen.getByText('Icon Button')).toBeInTheDocument();
  });

  test('supports custom className', () => {
    render(<Button className="custom-class">Custom Button</Button>);
    const button = screen.getByRole('button');
    expect(button).toHaveClass('custom-class');
  });

  test('passes through other props', () => {
    render(<Button data-testid="test-button" aria-label="Test">Button</Button>);
    const button = screen.getByTestId('test-button');
    expect(button).toHaveAttribute('aria-label', 'Test');
  });
});
```

#### ReviewCard Component Tests

`src/components/cards/__tests__/ReviewCard.test.js`:

```javascript
import React from 'react';
import { render, screen, fireEvent, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import ReviewCard from '../ReviewCard';

const mockReview = {
  id: '1',
  title: 'Great Campus Library',
  content: 'The library has excellent facilities and quiet study areas. Really helpful for studying.',
  category: 'facilities',
  rating: 5,
  likeCount: 10,
  isLiked: false,
  commentCount: 3,
  userId: 'user-1',
  userName: 'John Doe',
  userHandle: 'johndoe',
  userAvatar: '/avatar.jpg',
  createdAt: '2024-01-01T10:00:00Z',
  images: ['/image1.jpg', '/image2.jpg']
};

describe('ReviewCard Component', () => {
  const defaultProps = {
    review: mockReview,
    currentUserId: 'current-user',
    onEdit: jest.fn(),
    onDelete: jest.fn(),
    onInteract: jest.fn()
  };

  beforeEach(() => {
    jest.clearAllMocks();
  });

  test('renders review information correctly', () => {
    render(<ReviewCard {...defaultProps} />);
    
    expect(screen.getByText('Great Campus Library')).toBeInTheDocument();
    expect(screen.getByText(/The library has excellent facilities/)).toBeInTheDocument();
    expect(screen.getByText('John Doe')).toBeInTheDocument();
    expect(screen.getByText('@johndoe')).toBeInTheDocument();
    expect(screen.getByText('facilities')).toBeInTheDocument();
    expect(screen.getByText('5/5')).toBeInTheDocument();
  });

  test('displays rating stars correctly', () => {
    render(<ReviewCard {...defaultProps} />);
    const ratingStars = screen.getByText('⭐⭐⭐⭐⭐');
    expect(ratingStars).toBeInTheDocument();
  });

  test('shows edit and delete buttons for owner', () => {
    const props = {
      ...defaultProps,
      review: { ...mockReview, userId: 'current-user' },
      currentUserId: 'current-user'
    };
    
    render(<ReviewCard {...props} />);
    
    expect(screen.getByLabelText('Edit review')).toBeInTheDocument();
    expect(screen.getByLabelText('Delete review')).toBeInTheDocument();
  });

  test('hides edit and delete buttons for non-owner', () => {
    render(<ReviewCard {...defaultProps} />);
    
    expect(screen.queryByLabelText('Edit review')).not.toBeInTheDocument();
    expect(screen.queryByLabelText('Delete review')).not.toBeInTheDocument();
  });

  test('handles like button click', async () => {
    const user = userEvent.setup();
    render(<ReviewCard {...defaultProps} />);
    
    const likeButton = screen.getByLabelText('Like review');
    await user.click(likeButton);
    
    expect(defaultProps.onInteract).toHaveBeenCalledWith('1', 'like', true);
  });

  test('toggles like state correctly', async () => {
    const user = userEvent.setup();
    const likedReview = { ...mockReview, isLiked: true, likeCount: 11 };
    const props = { ...defaultProps, review: likedReview };
    
    render(<ReviewCard {...props} />);
    
    const likeButton = screen.getByLabelText('Unlike review');
    expect(screen.getByText('❤️')).toBeInTheDocument();
    expect(screen.getByText('11')).toBeInTheDocument();
    
    await user.click(likeButton);
    
    expect(defaultProps.onInteract).toHaveBeenCalledWith('1', 'like', false);
  });

  test('handles edit button click', async () => {
    const user = userEvent.setup();
    const props = {
      ...defaultProps,
      review: { ...mockReview, userId: 'current-user' },
      currentUserId: 'current-user'
    };
    
    render(<ReviewCard {...props} />);
    
    const editButton = screen.getByLabelText('Edit review');
    await user.click(editButton);
    
    expect(defaultProps.onEdit).toHaveBeenCalledWith(props.review);
  });

  test('handles delete button click', async () => {
    const user = userEvent.setup();
    const props = {
      ...defaultProps,
      review: { ...mockReview, userId: 'current-user' },
      currentUserId: 'current-user'
    };
    
    render(<ReviewCard {...props} />);
    
    const deleteButton = screen.getByLabelText('Delete review');
    await user.click(deleteButton);
    
    expect(defaultProps.onDelete).toHaveBeenCalledWith('1');
  });

  test('truncates long content and shows expand button', () => {
    const longContent = 'a'.repeat(300);
    const longReview = { ...mockReview, content: longContent };
    const props = { ...defaultProps, review: longReview };
    
    render(<ReviewCard {...props} />);
    
    expect(screen.getByText('Show more')).toBeInTheDocument();
    expect(screen.queryByText(longContent)).not.toBeInTheDocument();
  });

  test('expands content when show more is clicked', async () => {
    const user = userEvent.setup();
    const longContent = 'a'.repeat(300);
    const longReview = { ...mockReview, content: longContent };
    const props = { ...defaultProps, review: longReview };
    
    render(<ReviewCard {...props} />);
    
    const showMoreButton = screen.getByText('Show more');
    await user.click(showMoreButton);
    
    expect(screen.getByText('Show less')).toBeInTheDocument();
    expect(screen.getByText(longContent)).toBeInTheDocument();
  });

  test('displays images when provided', () => {
    render(<ReviewCard {...defaultProps} />);
    
    const images = screen.getAllByRole('img');
    // User avatar + 2 review images = 3 total
    expect(images).toHaveLength(3);
    expect(images[1]).toHaveAttribute('src', '/image1.jpg');
    expect(images[2]).toHaveAttribute('src', '/image2.jpg');
  });

  test('handles image load error with fallback', () => {
    render(<ReviewCard {...defaultProps} />);
    
    const userAvatar = screen.getByAltText('John Doe');
    fireEvent.error(userAvatar);
    
    expect(userAvatar).toHaveAttribute('src', '/default-avatar.png');
  });

  test('applies correct category color', () => {
    render(<ReviewCard {...defaultProps} />);
    
    const categoryTag = screen.getByText('facilities');
    expect(categoryTag).toHaveStyle({ backgroundColor: 'var(--twitter-blue)' });
  });

  test('formats timestamp correctly', () => {
    render(<ReviewCard {...defaultProps} />);
    
    // Should show relative time like "3 months ago"
    expect(screen.getByText(/ago$/)).toBeInTheDocument();
  });

  test('handles share functionality', async () => {
    const user = userEvent.setup();
    
    // Mock navigator.share
    const mockShare = jest.fn();
    Object.defineProperty(navigator, 'share', {
      value: mockShare,
      writable: true
    });
    
    render(<ReviewCard {...defaultProps} />);
    
    const shareButton = screen.getByLabelText('Share review');
    await user.click(shareButton);
    
    expect(mockShare).toHaveBeenCalledWith({
      title: 'Review: Great Campus Library',
      text: mockReview.content,
      url: window.location.href
    });
  });

  test('handles share fallback when navigator.share is not available', async () => {
    const user = userEvent.setup();
    
    // Mock clipboard API
    const mockWriteText = jest.fn();
    Object.defineProperty(navigator, 'clipboard', {
      value: { writeText: mockWriteText },
      writable: true
    });
    
    // Remove navigator.share
    delete navigator.share;
    
    render(<ReviewCard {...defaultProps} />);
    
    const shareButton = screen.getByLabelText('Share review');
    await user.click(shareButton);
    
    expect(mockWriteText).toHaveBeenCalledWith(window.location.href);
  });
});
```

#### Form Component Tests

`src/components/forms/__tests__/ReviewForm.test.js`:

```javascript
import React from 'react';
import { render, screen, fireEvent, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import ReviewForm from '../ReviewForm';

describe('ReviewForm Component', () => {
  const defaultProps = {
    onSubmit: jest.fn(),
    onCancel: jest.fn(),
    isLoading: false
  };

  beforeEach(() => {
    jest.clearAllMocks();
  });

  test('renders form fields correctly', () => {
    render(<ReviewForm {...defaultProps} />);
    
    expect(screen.getByLabelText(/title/i)).toBeInTheDocument();
    expect(screen.getByLabelText(/category/i)).toBeInTheDocument();
    expect(screen.getByLabelText(/rating/i)).toBeInTheDocument();
    expect(screen.getByLabelText(/review content/i)).toBeInTheDocument();
    expect(screen.getByText(/add photos/i)).toBeInTheDocument();
    expect(screen.getByText('Post Review')).toBeInTheDocument();
    expect(screen.getByText('Cancel')).toBeInTheDocument();
  });

  test('populates form when editing', () => {
    const initialData = {
      title: 'Existing Review',
      content: 'Existing content',
      category: 'academics',
      rating: 4
    };
    
    render(<ReviewForm {...defaultProps} initialData={initialData} />);
    
    expect(screen.getByDisplayValue('Existing Review')).toBeInTheDocument();
    expect(screen.getByDisplayValue('Existing content')).toBeInTheDocument();
    expect(screen.getByDisplayValue('academics')).toBeInTheDocument();
    expect(screen.getByText('Edit Review')).toBeInTheDocument();
    expect(screen.getByText('Update Review')).toBeInTheDocument();
  });

  test('validates required fields', async () => {
    const user = userEvent.setup();
    render(<ReviewForm {...defaultProps} />);
    
    const submitButton = screen.getByText('Post Review');
    await user.click(submitButton);
    
    expect(screen.getByText('Title is required')).toBeInTheDocument();
    expect(screen.getByText('Review content is required')).toBeInTheDocument();
    expect(defaultProps.onSubmit).not.toHaveBeenCalled();
  });

  test('validates title length', async () => {
    const user = userEvent.setup();
    render(<ReviewForm {...defaultProps} />);
    
    const titleInput = screen.getByLabelText(/title/i);
    await user.type(titleInput, 'a'.repeat(101)); // Exceeds max length
    
    const submitButton = screen.getByText('Post Review');
    await user.click(submitButton);
    
    expect(screen.getByText('Title must be 100 characters or less')).toBeInTheDocument();
  });

  test('validates content length', async () => {
    const user = userEvent.setup();
    render(<ReviewForm {...defaultProps} />);
    
    const contentInput = screen.getByLabelText(/review content/i);
    await user.type(contentInput, 'a'.repeat(1001)); // Exceeds max length
    
    const submitButton = screen.getByText('Post Review');
    await user.click(submitButton);
    
    expect(screen.getByText('Review must be 1000 characters or less')).toBeInTheDocument();
  });

  test('updates character count', async () => {
    const user = userEvent.setup();
    render(<ReviewForm {...defaultProps} />);
    
    const titleInput = screen.getByLabelText(/title/i);
    await user.type(titleInput, 'Test title');
    
    expect(screen.getByText('10/100')).toBeInTheDocument();
  });

  test('handles rating selection', async () => {
    const user = userEvent.setup();
    render(<ReviewForm {...defaultProps} />);
    
    const fourthStar = screen.getAllByLabelText(/rate \d stars/)[3]; // 4th star (rating 4)
    await user.click(fourthStar);
    
    expect(screen.getByText('Very Good')).toBeInTheDocument();
  });

  test('shows rating labels correctly', () => {
    render(<ReviewForm {...defaultProps} />);
    
    expect(screen.getByText('Excellent')).toBeInTheDocument(); // Default rating 5
  });

  test('handles category selection', async () => {
    const user = userEvent.setup();
    render(<ReviewForm {...defaultProps} />);
    
    const categorySelect = screen.getByLabelText(/category/i);
    await user.selectOptions(categorySelect, 'academics');
    
    expect(screen.getByDisplayValue('academics')).toBeInTheDocument();
  });

  test('handles image upload', async () => {
    const user = userEvent.setup();
    render(<ReviewForm {...defaultProps} />);
    
    const file = new File(['test'], 'test.jpg', { type: 'image/jpeg' });
    const fileInput = screen.getByLabelText(/add photos/i);
    
    await user.upload(fileInput, file);
    
    expect(fileInput.files[0]).toStrictEqual(file);
    expect(fileInput.files).toHaveLength(1);
  });

  test('prevents uploading more than 4 images', async () => {
    const user = userEvent.setup();
    render(<ReviewForm {...defaultProps} />);
    
    const files = [
      new File(['test1'], 'test1.jpg', { type: 'image/jpeg' }),
      new File(['test2'], 'test2.jpg', { type: 'image/jpeg' }),
      new File(['test3'], 'test3.jpg', { type: 'image/jpeg' }),
      new File(['test4'], 'test4.jpg', { type: 'image/jpeg' }),
      new File(['test5'], 'test5.jpg', { type: 'image/jpeg' })
    ];
    
    const fileInput = screen.getByLabelText(/add photos/i);
    await user.upload(fileInput, files);
    
    expect(screen.getByText('Maximum 4 images allowed')).toBeInTheDocument();
  });

  test('handles image removal', async () => {
    const user = userEvent.setup();
    render(<ReviewForm {...defaultProps} />);
    
    const file = new File(['test'], 'test.jpg', { type: 'image/jpeg' });
    const fileInput = screen.getByLabelText(/add photos/i);
    
    await user.upload(fileInput, file);
    
    // Wait for preview to appear
    await waitFor(() => {
      expect(screen.getByAltText('Preview 1')).toBeInTheDocument();
    });
    
    const removeButton = screen.getByLabelText('Remove image');
    await user.click(removeButton);
    
    expect(screen.queryByAltText('Preview 1')).not.toBeInTheDocument();
  });

  test('submits form with valid data', async () => {
    const user = userEvent.setup();
    render(<ReviewForm {...defaultProps} />);
    
    await user.type(screen.getByLabelText(/title/i), 'Great Review');
    await user.type(screen.getByLabelText(/review content/i), 'This is a great review');
    await user.selectOptions(screen.getByLabelText(/category/i), 'academics');
    await user.click(screen.getAllByLabelText(/rate \d stars/)[3]); // 4 stars
    
    const submitButton = screen.getByText('Post Review');
    await user.click(submitButton);
    
    expect(defaultProps.onSubmit).toHaveBeenCalledWith({
      title: 'Great Review',
      content: 'This is a great review',
      category: 'academics',
      rating: 4,
      images: []
    });
  });

  test('handles cancel button click', async () => {
    const user = userEvent.setup();
    render(<ReviewForm {...defaultProps} />);
    
    const cancelButton = screen.getByText('Cancel');
    await user.click(cancelButton);
    
    expect(defaultProps.onCancel).toHaveBeenCalled();
  });

  test('disables form when loading', () => {
    render(<ReviewForm {...defaultProps} isLoading={true} />);
    
    const submitButton = screen.getByText('Post Review');
    const cancelButton = screen.getByText('Cancel');
    
    expect(submitButton).toBeDisabled();
    expect(cancelButton).toBeDisabled();
  });

  test('clears field errors when user starts typing', async () => {
    const user = userEvent.setup();
    render(<ReviewForm {...defaultProps} />);
    
    // Trigger validation error
    const submitButton = screen.getByText('Post Review');
    await user.click(submitButton);
    expect(screen.getByText('Title is required')).toBeInTheDocument();
    
    // Start typing to clear error
    const titleInput = screen.getByLabelText(/title/i);
    await user.type(titleInput, 'T');
    
    expect(screen.queryByText('Title is required')).not.toBeInTheDocument();
  });
});
```

## 🔧 Backend Unit Tests

### Service Layer Tests

`src/services/__tests__/reviewService.test.js`:

```javascript
import { describe, test, expect, beforeEach, afterEach } from '@jest/globals';
import mongoose from 'mongoose';
import reviewService from '../reviewService.js';
import Review from '../../models/Review.js';
import User from '../../models/User.js';

describe('ReviewService', () => {
  let testUser;

  beforeEach(async () => {
    // Create test user
    testUser = new User({
      _id: new mongoose.Types.ObjectId(),
      name: 'Test User',
      email: 'test@example.com',
      password: 'hashedpassword',
      role: 'student'
    });
    await testUser.save();
  });

  afterEach(async () => {
    // Clean up
    await Review.deleteMany({});
    await User.deleteMany({});
  });

  describe('createReview', () => {
    test('should create review successfully', async () => {
      const reviewData = {
        title: 'Great Library',
        content: 'Excellent facilities',
        category: 'facilities',
        rating: 5
      };

      const result = await reviewService.createReview(testUser._id, reviewData);

      expect(result.success).toBe(true);
      expect(result.data.title).toBe(reviewData.title);
      expect(result.data.user.toString()).toBe(testUser._id.toString());
      expect(result.data.likeCount).toBe(0);
      expect(result.data.isActive).toBe(true);
    });

    test('should validate required fields', async () => {
      const invalidData = {
        content: 'Content without title',
        category: 'general',
        rating: 5
      };

      const result = await reviewService.createReview(testUser._id, invalidData);

      expect(result.success).toBe(false);
      expect(result.error.code).toBe('VALIDATION_ERROR');
      expect(result.error.details).toContain('title');
    });

    test('should validate rating range', async () => {
      const invalidData = {
        title: 'Test Review',
        content: 'Test content',
        category: 'general',
        rating: 6 // Invalid rating
      };

      const result = await reviewService.createReview(testUser._id, invalidData);

      expect(result.success).toBe(false);
      expect(result.error.code).toBe('VALIDATION_ERROR');
    });

    test('should handle non-existent user', async () => {
      const reviewData = {
        title: 'Test Review',
        content: 'Test content',
        category: 'general',
        rating: 5
      };

      const nonExistentUserId = new mongoose.Types.ObjectId();
      const result = await reviewService.createReview(nonExistentUserId, reviewData);

      expect(result.success).toBe(false);
      expect(result.error.code).toBe('USER_NOT_FOUND');
    });

    test('should validate content length', async () => {
      const invalidData = {
        title: 'Test Review',
        content: 'a'.repeat(1001), // Exceeds limit
        category: 'general',
        rating: 5
      };

      const result = await reviewService.createReview(testUser._id, invalidData);

      expect(result.success).toBe(false);
      expect(result.error.code).toBe('VALIDATION_ERROR');
    });
  });

  describe('getReviews', () => {
    beforeEach(async () => {
      // Create test reviews
      const reviews = [
        {
          title: 'Review 1',
          content: 'Content 1',
          category: 'academics',
          rating: 5,
          user: testUser._id,
          createdAt: new Date('2024-01-01')
        },
        {
          title: 'Review 2',
          content: 'Content 2',
          category: 'facilities',
          rating: 4,
          user: testUser._id,
          createdAt: new Date('2024-01-02')
        },
        {
          title: 'Review 3',
          content: 'Content 3',
          category: 'academics',
          rating: 3,
          user: testUser._id,
          createdAt: new Date('2024-01-03')
        }
      ];

      await Review.insertMany(reviews);
    });

    test('should get all reviews with pagination', async () => {
      const filters = {
        page: 1,
        limit: 2
      };

      const result = await reviewService.getReviews(filters);

      expect(result.success).toBe(true);
      expect(result.data.reviews).toHaveLength(2);
      expect(result.data.pagination.total).toBe(3);
      expect(result.data.pagination.page).toBe(1);
      expect(result.data.pagination.totalPages).toBe(2);
    });

    test('should filter by category', async () => {
      const filters = {
        category: 'academics',
        page: 1,
        limit: 10
      };

      const result = await reviewService.getReviews(filters);

      expect(result.success).toBe(true);
      expect(result.data.reviews).toHaveLength(2);
      expect(result.data.reviews.every(r => r.category === 'academics')).toBe(true);
    });

    test('should filter by rating', async () => {
      const filters = {
        rating: 5,
        page: 1,
        limit: 10
      };

      const result = await reviewService.getReviews(filters);

      expect(result.success).toBe(true);
      expect(result.data.reviews).toHaveLength(1);
      expect(result.data.reviews[0].rating).toBe(5);
    });

    test('should sort by rating descending', async () => {
      const filters = {
        sortBy: 'rating',
        sortOrder: 'desc',
        page: 1,
        limit: 10
      };

      const result = await reviewService.getReviews(filters);

      expect(result.success).toBe(true);
      const ratings = result.data.reviews.map(r => r.rating);
      expect(ratings).toEqual([5, 4, 3]);
    });

    test('should sort by date descending by default', async () => {
      const filters = {
        page: 1,
        limit: 10
      };

      const result = await reviewService.getReviews(filters);

      expect(result.success).toBe(true);
      const dates = result.data.reviews.map(r => new Date(r.createdAt));
      expect(dates[0]).toBeInstanceOf(Date);
      expect(dates[0] >= dates[1]).toBe(true);
      expect(dates[1] >= dates[2]).toBe(true);
    });

    test('should handle empty results', async () => {
      const filters = {
        category: 'nonexistent',
        page: 1,
        limit: 10
      };

      const result = await reviewService.getReviews(filters);

      expect(result.success).toBe(true);
      expect(result.data.reviews).toHaveLength(0);
      expect(result.data.pagination.total).toBe(0);
    });
  });

  describe('updateReview', () => {
    let testReview;

    beforeEach(async () => {
      testReview = new Review({
        title: 'Original Title',
        content: 'Original content',
        category: 'general',
        rating: 3,
        user: testUser._id
      });
      await testReview.save();
    });

    test('should update review successfully', async () => {
      const updateData = {
        title: 'Updated Title',
        content: 'Updated content',
        rating: 5
      };

      const result = await reviewService.updateReview(
        testReview._id,
        testUser._id,
        updateData
      );

      expect(result.success).toBe(true);
      expect(result.data.title).toBe(updateData.title);
      expect(result.data.content).toBe(updateData.content);
      expect(result.data.rating).toBe(updateData.rating);
      expect(result.data.category).toBe('general'); // Should remain unchanged
    });

    test('should prevent unauthorized updates', async () => {
      const otherUser = new User({
        _id: new mongoose.Types.ObjectId(),
        name: 'Other User',
        email: 'other@example.com',
        password: 'hashedpassword',
        role: 'student'
      });
      await otherUser.save();

      const updateData = { title: 'Hacked Title' };

      const result = await reviewService.updateReview(
        testReview._id,
        otherUser._id,
        updateData
      );

      expect(result.success).toBe(false);
      expect(result.error.code).toBe('UNAUTHORIZED');
    });

    test('should handle non-existent review', async () => {
      const nonExistentId = new mongoose.Types.ObjectId();
      const updateData = { title: 'Updated Title' };

      const result = await reviewService.updateReview(
        nonExistentId,
        testUser._id,
        updateData
      );

      expect(result.success).toBe(false);
      expect(result.error.code).toBe('NOT_FOUND');
    });

    test('should validate update data', async () => {
      const invalidData = {
        rating: 10 // Invalid rating
      };

      const result = await reviewService.updateReview(
        testReview._id,
        testUser._id,
        invalidData
      );

      expect(result.success).toBe(false);
      expect(result.error.code).toBe('VALIDATION_ERROR');
    });
  });

  describe('deleteReview', () => {
    let testReview;

    beforeEach(async () => {
      testReview = new Review({
        title: 'Test Review',
        content: 'Test content',
        category: 'general',
        rating: 3,
        user: testUser._id
      });
      await testReview.save();
    });

    test('should delete review successfully', async () => {
      const result = await reviewService.deleteReview(
        testReview._id,
        testUser._id
      );

      expect(result.success).toBe(true);

      const deletedReview = await Review.findById(testReview._id);
      expect(deletedReview).toBeNull();
    });

    test('should prevent unauthorized deletion', async () => {
      const otherUser = new User({
        _id: new mongoose.Types.ObjectId(),
        name: 'Other User',
        email: 'other@example.com',
        password: 'hashedpassword',
        role: 'student'
      });
      await otherUser.save();

      const result = await reviewService.deleteReview(
        testReview._id,
        otherUser._id
      );

      expect(result.success).toBe(false);
      expect(result.error.code).toBe('UNAUTHORIZED');
    });

    test('should handle non-existent review', async () => {
      const nonExistentId = new mongoose.Types.ObjectId();

      const result = await reviewService.deleteReview(
        nonExistentId,
        testUser._id
      );

      expect(result.success).toBe(false);
      expect(result.error.code).toBe('NOT_FOUND');
    });
  });

  describe('likeReview', () => {
    let testReview;

    beforeEach(async () => {
      testReview = new Review({
        title: 'Test Review',
        content: 'Test content',
        category: 'general',
        rating: 5,
        user: testUser._id,
        likeCount: 0,
        likes: []
      });
      await testReview.save();
    });

    test('should like review successfully', async () => {
      const result = await reviewService.likeReview(
        testReview._id,
        testUser._id
      );

      expect(result.success).toBe(true);
      expect(result.data.liked).toBe(true);
      expect(result.data.likeCount).toBe(1);
    });

    test('should unlike review when already liked', async () => {
      // First like
      await reviewService.likeReview(testReview._id, testUser._id);

      // Then unlike
      const result = await reviewService.likeReview(
        testReview._id,
        testUser._id
      );

      expect(result.success).toBe(true);
      expect(result.data.liked).toBe(false);
      expect(result.data.likeCount).toBe(0);
    });

    test('should handle non-existent review', async () => {
      const nonExistentId = new mongoose.Types.ObjectId();

      const result = await reviewService.likeReview(
        nonExistentId,
        testUser._id
      );

      expect(result.success).toBe(false);
      expect(result.error.code).toBe('NOT_FOUND');
    });
  });
});
```

## 🔄 Utility Function Tests

### Helper Function Tests

`src/utils/__tests__/helpers.test.js`:

```javascript
import { describe, test, expect } from '@jest/globals';
import {
  validateEmail,
  formatDate,
  truncateText,
  generateSlug,
  sanitizeInput,
  calculateReadTime
} from '../helpers.js';

describe('Helper Functions', () => {
  describe('validateEmail', () => {
    test('should validate correct email addresses', () => {
      expect(validateEmail('test@example.com')).toBe(true);
      expect(validateEmail('user.name@domain.co.uk')).toBe(true);
      expect(validateEmail('test+tag@example.org')).toBe(true);
    });

    test('should reject invalid email addresses', () => {
      expect(validateEmail('invalid-email')).toBe(false);
      expect(validateEmail('test@')).toBe(false);
      expect(validateEmail('@example.com')).toBe(false);
      expect(validateEmail('test..test@example.com')).toBe(false);
    });

    test('should handle edge cases', () => {
      expect(validateEmail('')).toBe(false);
      expect(validateEmail(null)).toBe(false);
      expect(validateEmail(undefined)).toBe(false);
    });
  });

  describe('formatDate', () => {
    test('should format dates correctly', () => {
      const date = new Date('2024-01-15T10:30:00Z');
      expect(formatDate(date)).toBe('Jan 15, 2024');
    });

    test('should handle different date formats', () => {
      const dateString = '2024-01-15';
      expect(formatDate(dateString)).toBe('Jan 15, 2024');
    });

    test('should handle custom formats', () => {
      const date = new Date('2024-01-15T10:30:00Z');
      expect(formatDate(date, { 
        year: 'numeric', 
        month: 'long', 
        day: 'numeric' 
      })).toBe('January 15, 2024');
    });

    test('should handle invalid dates', () => {
      expect(formatDate('invalid-date')).toBe('Invalid Date');
      expect(formatDate(null)).toBe('Invalid Date');
    });
  });

  describe('truncateText', () => {
    test('should truncate long text', () => {
      const longText = 'This is a very long text that should be truncated';
      expect(truncateText(longText, 20)).toBe('This is a very long...');
    });

    test('should not truncate short text', () => {
      const shortText = 'Short text';
      expect(truncateText(shortText, 20)).toBe('Short text');
    });

    test('should handle edge cases', () => {
      expect(truncateText('', 10)).toBe('');
      expect(truncateText(null, 10)).toBe('');
      expect(truncateText(undefined, 10)).toBe('');
    });

    test('should use custom ellipsis', () => {
      const text = 'This is a long text';
      expect(truncateText(text, 10, '---')).toBe('This is a---');
    });
  });

  describe('generateSlug', () => {
    test('should generate slug from text', () => {
      expect(generateSlug('Hello World')).toBe('hello-world');
      expect(generateSlug('This is a Test!')).toBe('this-is-a-test');
    });

    test('should handle special characters', () => {
      expect(generateSlug('Hello & World @ 2024')).toBe('hello-world-2024');
      expect(generateSlug('Test...Multiple...Dots')).toBe('test-multiple-dots');
    });

    test('should handle unicode characters', () => {
      expect(generateSlug('Café & Restaurant')).toBe('cafe-restaurant');
      expect(generateSlug('Naïve résumé')).toBe('naive-resume');
    });

    test('should handle empty input', () => {
      expect(generateSlug('')).toBe('');
      expect(generateSlug(null)).toBe('');
      expect(generateSlug(undefined)).toBe('');
    });
  });

  describe('sanitizeInput', () => {
    test('should remove HTML tags', () => {
      expect(sanitizeInput('<script>alert("xss")</script>Hello')).toBe('Hello');
      expect(sanitizeInput('<b>Bold</b> text')).toBe('Bold text');
    });

    test('should handle malicious input', () => {
      expect(sanitizeInput('javascript:alert("xss")')).toBe('');
      expect(sanitizeInput('onclick="alert(1)"')).toBe('');
    });

    test('should preserve safe content', () => {
      expect(sanitizeInput('Hello World 123')).toBe('Hello World 123');
      expect(sanitizeInput('Test-string_with.symbols')).toBe('Test-string_with.symbols');
    });

    test('should handle empty input', () => {
      expect(sanitizeInput('')).toBe('');
      expect(sanitizeInput(null)).toBe('');
      expect(sanitizeInput(undefined)).toBe('');
    });
  });

  describe('calculateReadTime', () => {
    test('should calculate read time correctly', () => {
      const shortText = 'This is a short text.';
      expect(calculateReadTime(shortText)).toBe(1); // minimum 1 minute
    });

    test('should handle longer text', () => {
      const words = Array(500).fill('word').join(' ');
      const readTime = calculateReadTime(words);
      expect(readTime).toBeGreaterThan(1);
      expect(readTime).toBeLessThan(5); // 500 words should be 2-3 minutes
    });

    test('should handle empty content', () => {
      expect(calculateReadTime('')).toBe(1);
      expect(calculateReadTime(null)).toBe(1);
      expect(calculateReadTime(undefined)).toBe(1);
    });

    test('should use custom reading speed', () => {
      const text = Array(400).fill('word').join(' ');
      const normalSpeed = calculateReadTime(text);
      const fastSpeed = calculateReadTime(text, 400); // 400 WPM
      
      expect(fastSpeed).toBeLessThan(normalSpeed);
    });
  });
});
```

## 📊 Test Coverage and Reporting

### Coverage Configuration

Update `package.json`:

```json
{
  "scripts": {
    "test": "jest",
    "test:watch": "jest --watch",
    "test:coverage": "jest --coverage",
    "test:unit": "jest src/",
    "test:components": "jest src/components/",
    "test:services": "jest src/services/",
    "test:utils": "jest src/utils/"
  },
  "jest": {
    "collectCoverageFrom": [
      "src/**/*.{js,jsx}",
      "!src/index.js",
      "!src/serviceWorker.js",
      "!src/**/*.test.{js,jsx}",
      "!src/setupTests.js"
    ],
    "coverageReporters": ["text", "lcov", "html"],
    "coverageDirectory": "coverage"
  }
}
```

## 📝 Next Steps

1. **Integration Tests** - Test component interactions
2. **E2E Tests** - Complete user workflows
3. **Visual Regression Tests** - UI consistency
4. **Performance Tests** - Component rendering speed
5. **Accessibility Tests** - Screen reader compatibility

---

**Next**: Proceed to `08_DEPLOYMENT/01_PRODUCTION_SETUP.md` for production deployment guide.