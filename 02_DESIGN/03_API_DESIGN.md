# API Design Specification - Campus Voice

## 🔗 API Overview

The Campus Voice API follows RESTful design principles and provides endpoints for managing reviews, complaints, and user profiles.

## 📋 API Design Principles

### 1. REST Compliance
- Use appropriate HTTP methods (GET, POST, PUT, DELETE)
- Stateless communication
- Resource-based URLs
- Consistent response formats

### 2. URL Structure
```
https://api.campusvoice.com/api/v1/{resource}/{id}/{action}
```

### 3. HTTP Status Codes
- `200 OK` - Successful GET, PUT
- `201 Created` - Successful POST
- `204 No Content` - Successful DELETE
- `400 Bad Request` - Invalid request data
- `404 Not Found` - Resource not found
- `500 Internal Server Error` - Server error

## 🏷️ Request/Response Format

### Content Type
```
Content-Type: application/json
Accept: application/json
```

### Standard Response Structure
```json
{
  "success": true,
  "data": {},
  "message": "Operation successful",
  "timestamp": "2025-10-26T10:30:00Z"
}
```

### Error Response Structure
```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Title is required",
    "details": {
      "field": "title",
      "value": "",
      "constraint": "required"
    }
  },
  "timestamp": "2025-10-26T10:30:00Z"
}
```

## 📝 Reviews API

### Base URL: `/api/reviews`

#### 1. Get All Reviews
```http
GET /api/reviews
```

**Query Parameters:**
- `limit` (optional): Number of reviews to return (default: 20)
- `offset` (optional): Number of reviews to skip (default: 0)
- `sort` (optional): Sort order - `newest`, `oldest`, `rating_high`, `rating_low`
- `category` (optional): Filter by category

**Example Request:**
```http
GET /api/reviews?limit=10&sort=newest&category=library
```

**Example Response:**
```json
{
  "success": true,
  "data": {
    "reviews": [
      {
        "id": 1,
        "title": "Amazing library facilities",
        "description": "The new library has excellent study spaces and fast WiFi.",
        "rating": 5,
        "category": "library",
        "student": {
          "id": 1,
          "name": "John Doe",
          "email": "john@college.edu"
        },
        "created_at": "2025-10-26T09:00:00Z",
        "updated_at": "2025-10-26T09:00:00Z"
      }
    ],
    "total": 1,
    "limit": 10,
    "offset": 0
  },
  "message": "Reviews retrieved successfully"
}
```

#### 2. Create Review
```http
POST /api/reviews
```

**Request Body:**
```json
{
  "title": "Amazing library facilities",
  "description": "The new library has excellent study spaces and fast WiFi.",
  "rating": 5,
  "category": "library",
  "student_id": 1
}
```

**Validation Rules:**
- `title`: Required, 1-100 characters
- `description`: Required, 1-1000 characters
- `rating`: Required, integer 1-5
- `category`: Required, string
- `student_id`: Required, valid student ID

**Example Response:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "title": "Amazing library facilities",
    "description": "The new library has excellent study spaces and fast WiFi.",
    "rating": 5,
    "category": "library",
    "student_id": 1,
    "created_at": "2025-10-26T09:00:00Z",
    "updated_at": "2025-10-26T09:00:00Z"
  },
  "message": "Review created successfully"
}
```

#### 3. Get Specific Review
```http
GET /api/reviews/:id
```

**Example Response:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "title": "Amazing library facilities",
    "description": "The new library has excellent study spaces and fast WiFi.",
    "rating": 5,
    "category": "library",
    "student": {
      "id": 1,
      "name": "John Doe",
      "email": "john@college.edu"
    },
    "created_at": "2025-10-26T09:00:00Z",
    "updated_at": "2025-10-26T09:00:00Z"
  },
  "message": "Review retrieved successfully"
}
```

#### 4. Update Review
```http
PUT /api/reviews/:id
```

**Request Body:**
```json
{
  "title": "Updated library review",
  "description": "Updated description...",
  "rating": 4,
  "category": "library"
}
```

#### 5. Delete Review
```http
DELETE /api/reviews/:id
```

**Example Response:**
```json
{
  "success": true,
  "data": null,
  "message": "Review deleted successfully"
}
```

## 📢 Complaints API

### Base URL: `/api/complaints`

#### 1. Get All Complaints
```http
GET /api/complaints
```

**Query Parameters:**
- `status` (optional): Filter by status - `open`, `in_progress`, `resolved`, `closed`
- `priority` (optional): Filter by priority - `low`, `medium`, `high`, `critical`
- `category` (optional): Filter by category
- `limit` (optional): Number to return (default: 20)
- `offset` (optional): Number to skip (default: 0)

**Example Request:**
```http
GET /api/complaints?status=open&priority=high&limit=10
```

**Example Response:**
```json
{
  "success": true,
  "data": {
    "complaints": [
      {
        "id": 1,
        "title": "Broken AC in Hostel Block A",
        "description": "The air conditioning has been broken for 3 days.",
        "category": "accommodation",
        "priority": "critical",
        "status": "open",
        "student": {
          "id": 1,
          "name": "Jane Smith",
          "email": "jane@college.edu"
        },
        "created_at": "2025-10-26T09:00:00Z",
        "updated_at": "2025-10-26T09:00:00Z"
      }
    ],
    "total": 1,
    "limit": 10,
    "offset": 0
  },
  "message": "Complaints retrieved successfully"
}
```

#### 2. Create Complaint
```http
POST /api/complaints
```

**Request Body:**
```json
{
  "title": "Broken AC in Hostel Block A",
  "description": "The air conditioning has been broken for 3 days.",
  "category": "accommodation",
  "priority": "critical",
  "student_id": 1
}
```

**Validation Rules:**
- `title`: Required, 1-100 characters
- `description`: Required, 1-1000 characters
- `category`: Required, string
- `priority`: Required, enum: `low`, `medium`, `high`, `critical`
- `student_id`: Required, valid student ID
- `status`: Auto-set to `open`

#### 3. Update Complaint
```http
PUT /api/complaints/:id
```

**Request Body:**
```json
{
  "title": "Updated complaint title",
  "description": "Updated description...",
  "priority": "high",
  "status": "in_progress"
}
```

**Note**: Only the complaint creator can update their complaints, and only if status is `open`.

## 👤 Profiles API

### Base URL: `/api/profiles`

#### 1. Get All Profiles
```http
GET /api/profiles
```

**Example Response:**
```json
{
  "success": true,
  "data": {
    "profiles": [
      {
        "id": 1,
        "name": "John Doe",
        "email": "john@college.edu",
        "department": "Computer Science",
        "year_of_study": "3rd Year",
        "bio": "Passionate about tech and campus improvements",
        "profile_picture": null,
        "created_at": "2025-10-26T09:00:00Z",
        "stats": {
          "reviews_count": 5,
          "complaints_count": 2
        }
      }
    ]
  },
  "message": "Profiles retrieved successfully"
}
```

#### 2. Create Profile
```http
POST /api/profiles
```

**Request Body:**
```json
{
  "name": "John Doe",
  "email": "john@college.edu",
  "department": "Computer Science",
  "year_of_study": "3rd Year",
  "bio": "Passionate about tech and campus improvements"
}
```

**Validation Rules:**
- `name`: Required, 1-100 characters
- `email`: Required, valid email format, unique
- `department`: Optional, string
- `year_of_study`: Optional, string
- `bio`: Optional, max 300 characters

#### 3. Get Specific Profile
```http
GET /api/profiles/:id
```

#### 4. Update Profile
```http
PUT /api/profiles/:id
```

#### 5. Delete Profile
```http
DELETE /api/profiles/:id
```

## 🔍 Search API

### Base URL: `/api/search`

#### Global Search
```http
GET /api/search?q=library&type=reviews,complaints
```

**Query Parameters:**
- `q`: Search query string
- `type`: Resource types to search (`reviews`, `complaints`, `profiles`)
- `limit`: Results per type (default: 10)

## 📊 Error Codes

| Code | Description | HTTP Status |
|------|-------------|-------------|
| `VALIDATION_ERROR` | Invalid request data | 400 |
| `RESOURCE_NOT_FOUND` | Resource doesn't exist | 404 |
| `DUPLICATE_ENTRY` | Unique constraint violation | 409 |
| `UNAUTHORIZED` | Authentication required | 401 |
| `FORBIDDEN` | Access denied | 403 |
| `INTERNAL_ERROR` | Server error | 500 |

## 🔧 Rate Limiting

### Limits
- `100 requests/minute` per IP for GET requests
- `20 requests/minute` per IP for POST/PUT/DELETE requests

### Headers
```http
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 95
X-RateLimit-Reset: 1635249600
```

## 🧪 Testing

### Postman Collection
A Postman collection with all endpoints, example requests, and tests should be maintained at:
`/docs/postman/campus-voice-api.json`

### Example cURL Commands

#### Create Review
```bash
curl -X POST http://localhost:5000/api/reviews \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Great cafeteria food",
    "description": "The new menu items are delicious",
    "rating": 4,
    "category": "dining",
    "student_id": 1
  }'
```

#### Get Reviews with Filters
```bash
curl "http://localhost:5000/api/reviews?category=library&sort=newest&limit=5"
```

#### Create Complaint
```bash
curl -X POST http://localhost:5000/api/complaints \
  -H "Content-Type: application/json" \
  -d '{
    "title": "WiFi issues in library",
    "description": "Internet connection keeps dropping",
    "category": "infrastructure",
    "priority": "medium",
    "student_id": 1
  }'
```

## 📝 API Documentation

### OpenAPI/Swagger Specification
A complete OpenAPI 3.0 specification should be maintained at:
`/docs/api/openapi.yaml`

### Interactive Documentation
Use Swagger UI or similar tool to provide interactive API documentation accessible at:
`http://localhost:5000/docs`

---

**Note**: All API endpoints should include proper error handling, input validation, and security measures in the actual implementation.