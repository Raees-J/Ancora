# Ancora POS Backend API Documentation

## Base URL
```
Development: http://localhost:5000/api
Production: https://your-domain.com/api
```

## Authentication

All protected endpoints require a JWT token in the Authorization header:
```
Authorization: Bearer <your_jwt_token>
```

Tokens expire after 8 hours and must be refreshed by logging in again.

## Response Format

### Success Response
```json
{
  "success": true,
  "data": { ... },
  "message": "Optional success message"
}
```

### Error Response
```json
{
  "success": false,
  "message": "Error description",
  "errors": ["Optional array of validation errors"]
}
```

## Endpoints

### Authentication

#### POST /auth/login
Login with name and PIN.

**Request Body:**
```json
{
  "name": "Admin",
  "pin": "0000"
}
```

**Success Response (200):**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "employee": {
    "id": "507f1f77bcf86cd799439011",
    "name": "Admin",
    "role": "admin",
    "isClockedIn": false,
    "locationId": "main"
  }
}
```

**Error Response (401):**
```json
{
  "message": "Invalid credentials"
}
```

---

#### GET /auth/verify
Verify JWT token validity.

**Headers:**
```
Authorization: Bearer <token>
```

**Success Response (200):**
```json
{
  "employee": {
    "id": "507f1f77bcf86cd799439011",
    "name": "Admin",
    "role": "admin",
    "isClockedIn": false,
    "locationId": "main"
  }
}
```

---

#### POST /auth/clock-in
Clock in the authenticated employee.

**Headers:**
```
Authorization: Bearer <token>
```

**Success Response (200):**
```json
{
  "message": "Clocked in successfully",
  "employee": { ... }
}
```

**Error Response (400):**
```json
{
  "message": "Already clocked in"
}
```

---

#### POST /auth/clock-out
Clock out the authenticated employee and calculate hours worked.

**Headers:**
```
Authorization: Bearer <token>
```

**Success Response (200):**
```json
{
  "message": "Clocked out successfully",
  "employee": {
    "id": "...",
    "totalHours": 45.5,
    "lastClockIn": "2025-12-10T08:00:00Z",
    "lastClockOut": "2025-12-10T16:30:00Z"
  }
}
```

---

### Employees

All employee endpoints require **Manager** or **Admin** role, except where noted.

#### GET /employees
Get all employees with optional filtering.

**Query Parameters:**
- `locationId` (optional): Filter by location
- `isActive` (optional): Filter by active status (true/false)

**Success Response (200):**
```json
[
  {
    "_id": "507f1f77bcf86cd799439011",
    "name": "Admin",
    "role": "admin",
    "isActive": true,
    "isClockedIn": false,
    "totalHours": 120.5,
    "locationId": "main",
    "createdAt": "2025-01-01T00:00:00Z",
    "updatedAt": "2025-12-10T10:00:00Z"
  }
]
```

---

#### GET /employees/:id
Get a single employee by ID.

**Success Response (200):**
```json
{
  "_id": "507f1f77bcf86cd799439011",
  "name": "Admin",
  "role": "admin",
  "isActive": true,
  "isClockedIn": false,
  "totalHours": 120.5,
  "locationId": "main"
}
```

**Error Response (404):**
```json
{
  "message": "Employee not found"
}
```

---

#### POST /employees
Create a new employee. **Admin only**.

**Request Body:**
```json
{
  "name": "New Employee",
  "pin": "5555",
  "role": "staff",
  "locationId": "main"
}
```

**Validation:**
- `name`: Required, string
- `pin`: Required, exactly 4 digits
- `role`: Optional, one of: staff, manager, admin (default: staff)
- `locationId`: Optional, string (default: main)

**Success Response (201):**
```json
{
  "id": "507f1f77bcf86cd799439011",
  "name": "New Employee",
  "role": "staff",
  "locationId": "main",
  "isActive": true
}
```

**Error Response (400):**
```json
{
  "message": "PIN must be 4 digits"
}
```

---

#### PUT /employees/:id
Update an existing employee. **Admin only**.

**Request Body:**
```json
{
  "name": "Updated Name",
  "pin": "9999",
  "role": "manager",
  "isActive": true,
  "locationId": "main"
}
```

**Note:** All fields are optional. Only provided fields will be updated.

**Success Response (200):**
```json
{
  "id": "507f1f77bcf86cd799439011",
  "name": "Updated Name",
  "role": "manager",
  "locationId": "main",
  "isActive": true
}
```

---

#### DELETE /employees/:id
Deactivate an employee (soft delete). **Admin only**.

**Success Response (200):**
```json
{
  "message": "Employee deactivated"
}
```

---

### Transactions

#### GET /transactions
Get all transactions with filtering and pagination. **Manager+ only**.

**Query Parameters:**
- `locationId` (optional): Filter by location
- `startDate` (optional): ISO date string for start range
- `endDate` (optional): ISO date string for end range
- `employeeId` (optional): Filter by employee
- `status` (optional): completed, voided, or refunded
- `limit` (optional): Number of results (default: 100)
- `skip` (optional): Number to skip for pagination (default: 0)

**Success Response (200):**
```json
{
  "transactions": [
    {
      "_id": "507f1f77bcf86cd799439011",
      "externalId": "550e8400-e29b-41d4-a716-446655440000",
      "timestamp": "2025-12-10T14:30:00Z",
      "totalAmount": 45.97,
      "lineItems": [
        {
          "productName": "Classic Burger",
          "priceAtSale": 12.99,
          "quantity": 2
        }
      ],
      "paymentMethod": "Card",
      "employeeId": "...",
      "employeeName": "John",
      "locationId": "main",
      "orderType": "Dine In",
      "tableNumber": 5,
      "status": "completed"
    }
  ],
  "total": 150,
  "hasMore": true
}
```

---

#### GET /transactions/:id
Get a single transaction by ID.

**Success Response (200):**
```json
{
  "_id": "507f1f77bcf86cd799439011",
  "externalId": "550e8400-e29b-41d4-a716-446655440000",
  "timestamp": "2025-12-10T14:30:00Z",
  "totalAmount": 45.97,
  "lineItems": [...],
  "paymentMethod": "Card",
  "employeeId": {...},
  "status": "completed"
}
```

---

#### POST /transactions
Create a new transaction (sync from POS).

**Request Body:**
```json
{
  "externalId": "550e8400-e29b-41d4-a716-446655440000",
  "timestamp": "2025-12-10T14:30:00Z",
  "totalAmount": 45.97,
  "lineItems": [
    {
      "productName": "Classic Burger",
      "priceAtSale": 12.99,
      "quantity": 2
    }
  ],
  "paymentMethod": "Card",
  "employeeId": "507f1f77bcf86cd799439011",
  "employeeName": "John",
  "locationId": "main",
  "orderType": "Dine In",
  "tableNumber": 5
}
```

**Success Response (201):**
```json
{
  "_id": "507f1f77bcf86cd799439011",
  "externalId": "550e8400-e29b-41d4-a716-446655440000",
  ...
}
```

**Note:** If a transaction with the same `externalId` already exists, it returns the existing transaction (200) to prevent duplicates.

---

#### POST /transactions/sync
Batch sync multiple transactions from POS.

**Request Body:**
```json
{
  "transactions": [
    {
      "externalId": "uuid-1",
      "timestamp": "2025-12-10T14:00:00Z",
      ...
    },
    {
      "externalId": "uuid-2",
      "timestamp": "2025-12-10T14:15:00Z",
      ...
    }
  ]
}
```

**Success Response (200):**
```json
{
  "synced": 45,
  "failed": 2,
  "skipped": 10,
  "errors": [
    {
      "externalId": "uuid-3",
      "error": "Validation failed"
    }
  ]
}
```

---

#### PUT /transactions/:id/void
Void a transaction. **Manager+ only**.

**Request Body:**
```json
{
  "reason": "Customer requested cancellation"
}
```

**Success Response (200):**
```json
{
  "_id": "507f1f77bcf86cd799439011",
  "status": "voided",
  "voidedBy": "507f1f77bcf86cd799439012",
  "voidReason": "Customer requested cancellation"
}
```

---

#### PUT /transactions/:id/refund
Refund a transaction. **Manager+ only**.

**Request Body:**
```json
{
  "reason": "Item was incorrect"
}
```

**Success Response (200):**
```json
{
  "_id": "507f1f77bcf86cd799439011",
  "status": "refunded",
  "refundedBy": "507f1f77bcf86cd799439012",
  "refundReason": "Item was incorrect"
}
```

---

### Menu Items

#### GET /menu
Get all menu items with optional filtering.

**Query Parameters:**
- `category` (optional): Filter by category
- `locationId` (optional): Filter by location
- `isAvailable` (optional): Filter by availability (true/false)

**Success Response (200):**
```json
[
  {
    "_id": "507f1f77bcf86cd799439011",
    "name": "Classic Burger",
    "category": "Burgers",
    "price": 12.99,
    "description": "Beef patty with lettuce, tomato, and special sauce",
    "imageUrl": "",
    "isAvailable": true,
    "locationId": "main",
    "sortOrder": 0,
    "lastModified": "2025-12-10T10:00:00Z"
  }
]
```

---

#### GET /menu/:id
Get a single menu item by ID.

**Success Response (200):**
```json
{
  "_id": "507f1f77bcf86cd799439011",
  "name": "Classic Burger",
  "category": "Burgers",
  "price": 12.99,
  ...
}
```

---

#### POST /menu
Create a new menu item. **Admin only**.

**Request Body:**
```json
{
  "name": "New Item",
  "category": "Burgers",
  "price": 15.99,
  "description": "Delicious new burger",
  "imageUrl": "https://example.com/image.jpg",
  "locationId": "main",
  "sortOrder": 10
}
```

**Success Response (201):**
```json
{
  "_id": "507f1f77bcf86cd799439011",
  "name": "New Item",
  ...
}
```

---

#### PUT /menu/:id
Update a menu item. **Admin only**.

**Request Body:**
```json
{
  "name": "Updated Name",
  "price": 16.99,
  "isAvailable": false
}
```

**Success Response (200):**
```json
{
  "_id": "507f1f77bcf86cd799439011",
  "name": "Updated Name",
  "price": 16.99,
  ...
}
```

---

#### DELETE /menu/:id
Mark a menu item as unavailable (soft delete). **Admin only**.

**Success Response (200):**
```json
{
  "message": "Menu item marked as unavailable"
}
```

---

#### POST /menu/sync
Batch sync menu items from POS.

**Request Body:**
```json
{
  "items": [
    {
      "name": "Classic Burger",
      "category": "Burgers",
      "price": 12.99,
      "locationId": "main"
    }
  ]
}
```

**Success Response (200):**
```json
{
  "synced": 15,
  "updated": 5,
  "failed": 0,
  "errors": []
}
```

---

## Error Codes

| Code | Description |
|------|-------------|
| 200 | Success |
| 201 | Created |
| 400 | Bad Request (validation error) |
| 401 | Unauthorized (invalid/missing token) |
| 403 | Forbidden (insufficient permissions) |
| 404 | Not Found |
| 500 | Internal Server Error |

## Rate Limiting

Currently no rate limiting is implemented. Consider adding rate limiting in production using packages like `express-rate-limit`.

## Security Best Practices

1. **HTTPS Only**: Always use HTTPS in production
2. **Environment Variables**: Never commit `.env` files
3. **JWT Secret**: Use a strong random string (at least 32 characters)
4. **MongoDB Atlas**: Use IP whitelisting and strong passwords
5. **CORS**: Configure `ALLOWED_ORIGINS` to only allow your domains
6. **Input Validation**: All inputs are validated server-side
7. **PIN Storage**: PINs are stored in plain text for quick comparison (consider hashing for production)

## Testing

Use tools like Postman, Thunder Client, or cURL to test the API.

### Example cURL Request:

```bash
# Login
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"name":"Admin","pin":"0000"}'

# Get Employees (with token)
curl -X GET http://localhost:5000/api/employees \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```
