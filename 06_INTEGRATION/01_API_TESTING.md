# API Testing Guide - Campus Voice Integration

## 🎯 Overview

This guide covers comprehensive API testing for the Campus Voice application, including unit tests, integration tests, and end-to-end API validation.

## 🛠️ Testing Setup

### Test Environment Configuration

Create test configuration files:

### tests/setup.js

```javascript
import { beforeAll, afterAll, beforeEach, afterEach } from '@jest/globals';
import { MongoMemoryServer } from 'mongodb-memory-server';
import mongoose from 'mongoose';
import request from 'supertest';
import app from '../src/app.js';

let mongoServer;

beforeAll(async () => {
  // Start in-memory MongoDB
  mongoServer = await MongoMemoryServer.create();
  const mongoUri = mongoServer.getUri();
  
  await mongoose.connect(mongoUri);
  
  // Set test environment
  process.env.NODE_ENV = 'test';
  process.env.JWT_SECRET = 'test-secret';
});

afterAll(async () => {
  await mongoose.disconnect();
  await mongoServer.stop();
});

beforeEach(async () => {
  // Clear all collections before each test
  const collections = mongoose.connection.collections;
  for (const key in collections) {
    const collection = collections[key];
    await collection.deleteMany({});
  }
});

export { request, app };
```

### jest.config.js

```javascript
export default {
  testEnvironment: 'node',
  setupFilesAfterEnv: ['<rootDir>/tests/setup.js'],
  testMatch: ['**/__tests__/**/*.test.js', '**/?(*.)+(spec|test).js'],
  collectCoverageFrom: [
    'src/**/*.js',
    '!src/server.js',
    '!src/config/**',
    '!**/*.test.js'
  ],
  coverageThreshold: {
    global: {
      branches: 80,
      functions: 80,
      lines: 80,
      statements: 80
    }
  },
  moduleFileExtensions: ['js', 'json'],
  transform: {
    '^.+\\.js$': 'babel-jest'
  }
};
```

## 🧪 Unit Tests

### Model Tests

Test MongoDB models and schemas:

### tests/models/review.test.js

```javascript
import { describe, test, expect } from '@jest/globals';
import Review from '../../src/models/Review.js';
import User from '../../src/models/User.js';

describe('Review Model', () => {
  let testUser;

  beforeEach(async () => {
    testUser = await User.create({
      name: 'Test User',
      email: 'test@example.com',
      password: 'password123',
      role: 'student'
    });
  });

  test('should create a valid review', async () => {
    const reviewData = {
      title: 'Great Campus Library',
      content: 'The library has excellent facilities and quiet study areas.',
      category: 'facilities',
      rating: 5,
      user: testUser._id
    };

    const review = await Review.create(reviewData);
    
    expect(review.title).toBe(reviewData.title);
    expect(review.content).toBe(reviewData.content);
    expect(review.category).toBe(reviewData.category);
    expect(review.rating).toBe(reviewData.rating);
    expect(review.user.toString()).toBe(testUser._id.toString());
    expect(review.likeCount).toBe(0);
    expect(review.isActive).toBe(true);
  });

  test('should require mandatory fields', async () => {
    const review = new Review({});
    
    await expect(review.save()).rejects.toThrow();
  });

  test('should validate rating range', async () => {
    const reviewData = {
      title: 'Test Review',
      content: 'Test content',
      category: 'general',
      rating: 6, // Invalid rating
      user: testUser._id
    };

    await expect(Review.create(reviewData)).rejects.toThrow();
  });

  test('should validate category enum', async () => {
    const reviewData = {
      title: 'Test Review',
      content: 'Test content',
      category: 'invalid-category',
      rating: 5,
      user: testUser._id
    };

    await expect(Review.create(reviewData)).rejects.toThrow();
  });

  test('should auto-populate timestamps', async () => {
    const review = await Review.create({
      title: 'Test Review',
      content: 'Test content',
      category: 'general',
      rating: 5,
      user: testUser._id
    });

    expect(review.createdAt).toBeDefined();
    expect(review.updatedAt).toBeDefined();
  });
});
```

### Service Tests

Test business logic in service layer:

### tests/services/reviewService.test.js

```javascript
import { describe, test, expect, beforeEach } from '@jest/globals';
import reviewService from '../../src/services/reviewService.js';
import Review from '../../src/models/Review.js';
import User from '../../src/models/User.js';

describe('Review Service', () => {
  let testUser;

  beforeEach(async () => {
    testUser = await User.create({
      name: 'Test User',
      email: 'test@example.com',
      password: 'password123',
      role: 'student'
    });
  });

  describe('createReview', () => {
    test('should create review successfully', async () => {
      const reviewData = {
        title: 'Test Review',
        content: 'Test content',
        category: 'general',
        rating: 5
      };

      const result = await reviewService.createReview(testUser._id, reviewData);
      
      expect(result.success).toBe(true);
      expect(result.data.title).toBe(reviewData.title);
      expect(result.data.user.toString()).toBe(testUser._id.toString());
    });

    test('should handle missing user', async () => {
      const reviewData = {
        title: 'Test Review',
        content: 'Test content',
        category: 'general',
        rating: 5
      };

      const result = await reviewService.createReview('invalid-user-id', reviewData);
      
      expect(result.success).toBe(false);
      expect(result.error.code).toBe('USER_NOT_FOUND');
    });

    test('should validate content length', async () => {
      const reviewData = {
        title: 'Test Review',
        content: 'a'.repeat(1001), // Exceeds max length
        category: 'general',
        rating: 5
      };

      const result = await reviewService.createReview(testUser._id, reviewData);
      
      expect(result.success).toBe(false);
      expect(result.error.code).toBe('VALIDATION_ERROR');
    });
  });

  describe('getReviews', () => {
    beforeEach(async () => {
      // Create test reviews
      await Review.create([
        {
          title: 'Review 1',
          content: 'Content 1',
          category: 'academics',
          rating: 5,
          user: testUser._id
        },
        {
          title: 'Review 2',
          content: 'Content 2',
          category: 'facilities',
          rating: 4,
          user: testUser._id
        }
      ]);
    });

    test('should get all reviews with pagination', async () => {
      const result = await reviewService.getReviews({
        page: 1,
        limit: 10
      });

      expect(result.success).toBe(true);
      expect(result.data.reviews).toHaveLength(2);
      expect(result.data.pagination.total).toBe(2);
      expect(result.data.pagination.page).toBe(1);
    });

    test('should filter by category', async () => {
      const result = await reviewService.getReviews({
        category: 'academics',
        page: 1,
        limit: 10
      });

      expect(result.success).toBe(true);
      expect(result.data.reviews).toHaveLength(1);
      expect(result.data.reviews[0].category).toBe('academics');
    });

    test('should sort by rating', async () => {
      const result = await reviewService.getReviews({
        sortBy: 'rating',
        sortOrder: 'desc',
        page: 1,
        limit: 10
      });

      expect(result.success).toBe(true);
      expect(result.data.reviews[0].rating).toBeGreaterThanOrEqual(
        result.data.reviews[1].rating
      );
    });
  });

  describe('updateReview', () => {
    let testReview;

    beforeEach(async () => {
      testReview = await Review.create({
        title: 'Original Title',
        content: 'Original content',
        category: 'general',
        rating: 3,
        user: testUser._id
      });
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
    });

    test('should prevent unauthorized updates', async () => {
      const otherUser = await User.create({
        name: 'Other User',
        email: 'other@example.com',
        password: 'password123',
        role: 'student'
      });

      const updateData = { title: 'Hacked Title' };

      const result = await reviewService.updateReview(
        testReview._id,
        otherUser._id,
        updateData
      );

      expect(result.success).toBe(false);
      expect(result.error.code).toBe('UNAUTHORIZED');
    });
  });

  describe('deleteReview', () => {
    let testReview;

    beforeEach(async () => {
      testReview = await Review.create({
        title: 'Test Review',
        content: 'Test content',
        category: 'general',
        rating: 3,
        user: testUser._id
      });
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
      const otherUser = await User.create({
        name: 'Other User',
        email: 'other@example.com',
        password: 'password123',
        role: 'student'
      });

      const result = await reviewService.deleteReview(
        testReview._id,
        otherUser._id
      );

      expect(result.success).toBe(false);
      expect(result.error.code).toBe('UNAUTHORIZED');
    });
  });
});
```

## 🔗 Integration Tests

### API Endpoint Tests

Test complete API endpoints:

### tests/integration/reviews.test.js

```javascript
import { describe, test, expect, beforeEach } from '@jest/globals';
import { request, app } from '../setup.js';
import User from '../../src/models/User.js';
import Review from '../../src/models/Review.js';
import jwt from 'jsonwebtoken';

describe('Reviews API Integration', () => {
  let authToken;
  let testUser;

  beforeEach(async () => {
    // Create test user
    testUser = await User.create({
      name: 'Test User',
      email: 'test@example.com',
      password: 'password123',
      role: 'student'
    });

    // Generate auth token
    authToken = jwt.sign(
      { userId: testUser._id },
      process.env.JWT_SECRET,
      { expiresIn: '1h' }
    );
  });

  describe('POST /api/reviews', () => {
    test('should create review with valid data', async () => {
      const reviewData = {
        title: 'Great Campus Library',
        content: 'Excellent facilities and quiet study areas.',
        category: 'facilities',
        rating: 5
      };

      const response = await request(app)
        .post('/api/reviews')
        .set('Authorization', `Bearer ${authToken}`)
        .send(reviewData)
        .expect(201);

      expect(response.body.success).toBe(true);
      expect(response.body.data.title).toBe(reviewData.title);
      expect(response.body.data.user._id).toBe(testUser._id.toString());
    });

    test('should require authentication', async () => {
      const reviewData = {
        title: 'Test Review',
        content: 'Test content',
        category: 'general',
        rating: 5
      };

      await request(app)
        .post('/api/reviews')
        .send(reviewData)
        .expect(401);
    });

    test('should validate required fields', async () => {
      const invalidData = {
        title: '', // Missing title
        content: 'Test content',
        category: 'general',
        rating: 5
      };

      const response = await request(app)
        .post('/api/reviews')
        .set('Authorization', `Bearer ${authToken}`)
        .send(invalidData)
        .expect(400);

      expect(response.body.success).toBe(false);
      expect(response.body.error.code).toBe('VALIDATION_ERROR');
    });

    test('should validate rating range', async () => {
      const invalidData = {
        title: 'Test Review',
        content: 'Test content',
        category: 'general',
        rating: 6 // Invalid rating
      };

      const response = await request(app)
        .post('/api/reviews')
        .set('Authorization', `Bearer ${authToken}`)
        .send(invalidData)
        .expect(400);

      expect(response.body.success).toBe(false);
    });
  });

  describe('GET /api/reviews', () => {
    beforeEach(async () => {
      // Create test reviews
      await Review.create([
        {
          title: 'Review 1',
          content: 'Content 1',
          category: 'academics',
          rating: 5,
          user: testUser._id
        },
        {
          title: 'Review 2',
          content: 'Content 2',
          category: 'facilities',
          rating: 4,
          user: testUser._id
        },
        {
          title: 'Review 3',
          content: 'Content 3',
          category: 'academics',
          rating: 3,
          user: testUser._id
        }
      ]);
    });

    test('should get all reviews with default pagination', async () => {
      const response = await request(app)
        .get('/api/reviews')
        .expect(200);

      expect(response.body.success).toBe(true);
      expect(response.body.data.reviews).toHaveLength(3);
      expect(response.body.data.pagination.total).toBe(3);
      expect(response.body.data.pagination.page).toBe(1);
    });

    test('should filter by category', async () => {
      const response = await request(app)
        .get('/api/reviews?category=academics')
        .expect(200);

      expect(response.body.success).toBe(true);
      expect(response.body.data.reviews).toHaveLength(2);
      expect(response.body.data.reviews.every(r => r.category === 'academics')).toBe(true);
    });

    test('should sort by rating descending', async () => {
      const response = await request(app)
        .get('/api/reviews?sortBy=rating&sortOrder=desc')
        .expect(200);

      expect(response.body.success).toBe(true);
      const ratings = response.body.data.reviews.map(r => r.rating);
      expect(ratings).toEqual([5, 4, 3]);
    });

    test('should paginate results', async () => {
      const response = await request(app)
        .get('/api/reviews?page=1&limit=2')
        .expect(200);

      expect(response.body.success).toBe(true);
      expect(response.body.data.reviews).toHaveLength(2);
      expect(response.body.data.pagination.page).toBe(1);
      expect(response.body.data.pagination.limit).toBe(2);
      expect(response.body.data.pagination.total).toBe(3);
      expect(response.body.data.pagination.totalPages).toBe(2);
    });
  });

  describe('PUT /api/reviews/:id', () => {
    let testReview;

    beforeEach(async () => {
      testReview = await Review.create({
        title: 'Original Title',
        content: 'Original content',
        category: 'general',
        rating: 3,
        user: testUser._id
      });
    });

    test('should update own review', async () => {
      const updateData = {
        title: 'Updated Title',
        content: 'Updated content',
        rating: 5
      };

      const response = await request(app)
        .put(`/api/reviews/${testReview._id}`)
        .set('Authorization', `Bearer ${authToken}`)
        .send(updateData)
        .expect(200);

      expect(response.body.success).toBe(true);
      expect(response.body.data.title).toBe(updateData.title);
      expect(response.body.data.content).toBe(updateData.content);
      expect(response.body.data.rating).toBe(updateData.rating);
    });

    test('should not update other user\'s review', async () => {
      const otherUser = await User.create({
        name: 'Other User',
        email: 'other@example.com',
        password: 'password123',
        role: 'student'
      });

      const otherToken = jwt.sign(
        { userId: otherUser._id },
        process.env.JWT_SECRET,
        { expiresIn: '1h' }
      );

      const updateData = { title: 'Hacked Title' };

      await request(app)
        .put(`/api/reviews/${testReview._id}`)
        .set('Authorization', `Bearer ${otherToken}`)
        .send(updateData)
        .expect(403);
    });

    test('should validate update data', async () => {
      const invalidData = {
        rating: 10 // Invalid rating
      };

      const response = await request(app)
        .put(`/api/reviews/${testReview._id}`)
        .set('Authorization', `Bearer ${authToken}`)
        .send(invalidData)
        .expect(400);

      expect(response.body.success).toBe(false);
    });
  });

  describe('DELETE /api/reviews/:id', () => {
    let testReview;

    beforeEach(async () => {
      testReview = await Review.create({
        title: 'Test Review',
        content: 'Test content',
        category: 'general',
        rating: 3,
        user: testUser._id
      });
    });

    test('should delete own review', async () => {
      await request(app)
        .delete(`/api/reviews/${testReview._id}`)
        .set('Authorization', `Bearer ${authToken}`)
        .expect(200);

      const deletedReview = await Review.findById(testReview._id);
      expect(deletedReview).toBeNull();
    });

    test('should not delete other user\'s review', async () => {
      const otherUser = await User.create({
        name: 'Other User',
        email: 'other@example.com',
        password: 'password123',
        role: 'student'
      });

      const otherToken = jwt.sign(
        { userId: otherUser._id },
        process.env.JWT_SECRET,
        { expiresIn: '1h' }
      );

      await request(app)
        .delete(`/api/reviews/${testReview._id}`)
        .set('Authorization', `Bearer ${otherToken}`)
        .expect(403);
    });

    test('should return 404 for non-existent review', async () => {
      const nonExistentId = '507f1f77bcf86cd799439011';
      
      await request(app)
        .delete(`/api/reviews/${nonExistentId}`)
        .set('Authorization', `Bearer ${authToken}`)
        .expect(404);
    });
  });

  describe('POST /api/reviews/:id/like', () => {
    let testReview;

    beforeEach(async () => {
      testReview = await Review.create({
        title: 'Test Review',
        content: 'Test content',
        category: 'general',
        rating: 5,
        user: testUser._id
      });
    });

    test('should like a review', async () => {
      const response = await request(app)
        .post(`/api/reviews/${testReview._id}/like`)
        .set('Authorization', `Bearer ${authToken}`)
        .expect(200);

      expect(response.body.success).toBe(true);
      expect(response.body.data.liked).toBe(true);

      const updatedReview = await Review.findById(testReview._id);
      expect(updatedReview.likeCount).toBe(1);
    });

    test('should unlike a review when already liked', async () => {
      // First like
      await request(app)
        .post(`/api/reviews/${testReview._id}/like`)
        .set('Authorization', `Bearer ${authToken}`);

      // Then unlike
      const response = await request(app)
        .post(`/api/reviews/${testReview._id}/like`)
        .set('Authorization', `Bearer ${authToken}`)
        .expect(200);

      expect(response.body.success).toBe(true);
      expect(response.body.data.liked).toBe(false);

      const updatedReview = await Review.findById(testReview._id);
      expect(updatedReview.likeCount).toBe(0);
    });
  });
});
```

## 🔄 Performance Tests

### Load Testing

Create performance tests for high-load scenarios:

### tests/performance/api-load.test.js

```javascript
import { describe, test, expect } from '@jest/globals';
import { request, app } from '../setup.js';
import User from '../../src/models/User.js';
import Review from '../../src/models/Review.js';
import jwt from 'jsonwebtoken';

describe('API Performance Tests', () => {
  let authToken;
  let testUser;

  beforeEach(async () => {
    testUser = await User.create({
      name: 'Test User',
      email: 'test@example.com',
      password: 'password123',
      role: 'student'
    });

    authToken = jwt.sign(
      { userId: testUser._id },
      process.env.JWT_SECRET,
      { expiresIn: '1h' }
    );
  });

  test('should handle concurrent review creation', async () => {
    const promises = [];
    const numberOfRequests = 10;

    for (let i = 0; i < numberOfRequests; i++) {
      const promise = request(app)
        .post('/api/reviews')
        .set('Authorization', `Bearer ${authToken}`)
        .send({
          title: `Review ${i}`,
          content: `Content for review ${i}`,
          category: 'general',
          rating: 5
        });
      promises.push(promise);
    }

    const responses = await Promise.all(promises);
    
    responses.forEach(response => {
      expect(response.status).toBe(201);
      expect(response.body.success).toBe(true);
    });

    const reviewCount = await Review.countDocuments();
    expect(reviewCount).toBe(numberOfRequests);
  });

  test('should handle large dataset pagination efficiently', async () => {
    // Create large dataset
    const reviews = [];
    for (let i = 0; i < 100; i++) {
      reviews.push({
        title: `Review ${i}`,
        content: `Content ${i}`,
        category: 'general',
        rating: Math.floor(Math.random() * 5) + 1,
        user: testUser._id
      });
    }
    await Review.insertMany(reviews);

    const startTime = Date.now();
    
    const response = await request(app)
      .get('/api/reviews?page=5&limit=10')
      .expect(200);

    const endTime = Date.now();
    const responseTime = endTime - startTime;

    expect(response.body.success).toBe(true);
    expect(response.body.data.reviews).toHaveLength(10);
    expect(responseTime).toBeLessThan(1000); // Response under 1 second
  });

  test('should handle complex filtering queries efficiently', async () => {
    // Create diverse dataset
    const categories = ['academics', 'facilities', 'food', 'hostel'];
    const reviews = [];
    
    for (let i = 0; i < 50; i++) {
      reviews.push({
        title: `Review ${i}`,
        content: `Content ${i}`,
        category: categories[i % categories.length],
        rating: Math.floor(Math.random() * 5) + 1,
        user: testUser._id
      });
    }
    await Review.insertMany(reviews);

    const startTime = Date.now();
    
    const response = await request(app)
      .get('/api/reviews?category=academics&rating=5&sortBy=createdAt&sortOrder=desc')
      .expect(200);

    const endTime = Date.now();
    const responseTime = endTime - startTime;

    expect(response.body.success).toBe(true);
    expect(responseTime).toBeLessThan(500); // Response under 500ms
  });
});
```

## 🔍 Error Handling Tests

### Error Scenarios

Test various error conditions:

### tests/integration/error-handling.test.js

```javascript
import { describe, test, expect } from '@jest/globals';
import { request, app } from '../setup.js';
import mongoose from 'mongoose';

describe('Error Handling', () => {
  test('should handle invalid MongoDB ObjectId gracefully', async () => {
    const response = await request(app)
      .get('/api/reviews/invalid-id')
      .expect(400);

    expect(response.body.success).toBe(false);
    expect(response.body.error.code).toBe('INVALID_ID');
  });

  test('should handle non-existent resource', async () => {
    const nonExistentId = new mongoose.Types.ObjectId();
    
    const response = await request(app)
      .get(`/api/reviews/${nonExistentId}`)
      .expect(404);

    expect(response.body.success).toBe(false);
    expect(response.body.error.code).toBe('NOT_FOUND');
  });

  test('should handle malformed JSON', async () => {
    const response = await request(app)
      .post('/api/reviews')
      .set('Content-Type', 'application/json')
      .send('{ invalid json }')
      .expect(400);

    expect(response.body.success).toBe(false);
    expect(response.body.error.code).toBe('INVALID_JSON');
  });

  test('should handle rate limiting', async () => {
    // This would require implementing rate limiting middleware
    // and testing it with multiple rapid requests
    
    const promises = [];
    for (let i = 0; i < 100; i++) {
      promises.push(
        request(app)
          .get('/api/reviews')
          .then(res => res.status)
          .catch(err => err.status)
      );
    }

    const responses = await Promise.all(promises);
    const tooManyRequests = responses.filter(status => status === 429);
    
    // Expect some requests to be rate limited
    expect(tooManyRequests.length).toBeGreaterThan(0);
  });
});
```

## 📊 Test Coverage and Reporting

### Coverage Configuration

Add to `package.json`:

```json
{
  "scripts": {
    "test": "jest",
    "test:watch": "jest --watch",
    "test:coverage": "jest --coverage",
    "test:integration": "jest tests/integration",
    "test:unit": "jest tests/unit",
    "test:performance": "jest tests/performance"
  }
}
```

### CI/CD Integration

Create GitHub Actions workflow:

### .github/workflows/test.yml

```yaml
name: Test Suite

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  test:
    runs-on: ubuntu-latest

    strategy:
      matrix:
        node-version: [16.x, 18.x, 20.x]

    services:
      mongodb:
        image: mongo:5.0
        ports:
          - 27017:27017

    steps:
    - uses: actions/checkout@v3
    
    - name: Use Node.js ${{ matrix.node-version }}
      uses: actions/setup-node@v3
      with:
        node-version: ${{ matrix.node-version }}
        cache: 'npm'
    
    - run: npm ci
    
    - name: Run unit tests
      run: npm run test:unit
    
    - name: Run integration tests
      run: npm run test:integration
      env:
        NODE_ENV: test
        JWT_SECRET: test-secret
        MONGODB_URI: mongodb://localhost:27017/campus-voice-test
    
    - name: Generate coverage report
      run: npm run test:coverage
    
    - name: Upload coverage to Codecov
      uses: codecov/codecov-action@v3
      with:
        file: ./coverage/lcov.info
```

## 🛡️ Security Testing

### Authentication Tests

Test security vulnerabilities:

### tests/security/auth.test.js

```javascript
import { describe, test, expect } from '@jest/globals';
import { request, app } from '../setup.js';
import jwt from 'jsonwebtoken';

describe('Authentication Security', () => {
  test('should reject expired tokens', async () => {
    const expiredToken = jwt.sign(
      { userId: 'test-user-id' },
      process.env.JWT_SECRET,
      { expiresIn: '-1h' } // Expired 1 hour ago
    );

    await request(app)
      .get('/api/reviews')
      .set('Authorization', `Bearer ${expiredToken}`)
      .expect(401);
  });

  test('should reject invalid tokens', async () => {
    const invalidToken = 'invalid.token.here';

    await request(app)
      .get('/api/reviews')
      .set('Authorization', `Bearer ${invalidToken}`)
      .expect(401);
  });

  test('should reject tokens with wrong signature', async () => {
    const wrongToken = jwt.sign(
      { userId: 'test-user-id' },
      'wrong-secret',
      { expiresIn: '1h' }
    );

    await request(app)
      .get('/api/reviews')
      .set('Authorization', `Bearer ${wrongToken}`)
      .expect(401);
  });

  test('should handle SQL injection attempts', async () => {
    const maliciousInput = {
      title: "'; DROP TABLE reviews; --",
      content: 'Malicious content',
      category: 'general',
      rating: 5
    };

    // This should be safely handled by mongoose/mongodb
    const response = await request(app)
      .post('/api/reviews')
      .send(maliciousInput)
      .expect(401); // Should fail auth first

    expect(response.body.success).toBe(false);
  });
});
```

## 📝 Next Steps

1. **Add E2E Tests** - Cypress or Playwright for full user flows
2. **Performance Monitoring** - APM tools integration
3. **Security Scanning** - SAST/DAST tools
4. **Database Testing** - Migration and backup tests
5. **API Documentation** - OpenAPI/Swagger integration

---

**Next**: Proceed to `07_TESTING/01_UNIT_TESTS.md` for detailed unit testing strategies.