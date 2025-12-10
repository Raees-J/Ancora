# Ancora POS Backend API

Node.js + Express + MongoDB backend for the Ancora POS system.

## Setup

### Prerequisites
- Node.js 18+ and npm
- MongoDB (local or Atlas)

### Installation

1. Install dependencies:
```bash
cd backend
npm install
```

2. Create `.env` file:
```bash
cp .env.example .env
```

3. Configure `.env`:
```env
MONGODB_URI=mongodb://localhost:27017/ancora_pos
# Or for MongoDB Atlas:
# MONGODB_URI=mongodb+srv://username:password@cluster.mongodb.net/ancora_pos

PORT=5000
NODE_ENV=development
JWT_SECRET=your_super_secret_jwt_key_change_this_in_production
ALLOWED_ORIGINS=http://localhost:3000,http://localhost:3001
```

4. Start MongoDB (if using local):
```bash
# Windows
net start MongoDB

# macOS/Linux
sudo systemctl start mongod
```

5. Run the server:
```bash
# Development (auto-reload)
npm run dev

# Production
npm start
```

## API Endpoints

### Authentication
- `POST /api/auth/login` - Login with name and PIN
- `GET /api/auth/verify` - Verify token
- `POST /api/auth/clock-in` - Clock in
- `POST /api/auth/clock-out` - Clock out

### Employees (Manager+ only)
- `GET /api/employees` - Get all employees
- `GET /api/employees/:id` - Get single employee
- `POST /api/employees` - Create employee (Admin only)
- `PUT /api/employees/:id` - Update employee (Admin only)
- `DELETE /api/employees/:id` - Deactivate employee (Admin only)

### Transactions
- `GET /api/transactions` - Get transactions (Manager+)
- `GET /api/transactions/:id` - Get single transaction
- `POST /api/transactions` - Create transaction
- `POST /api/transactions/sync` - Batch sync transactions
- `PUT /api/transactions/:id/void` - Void transaction (Manager+)
- `PUT /api/transactions/:id/refund` - Refund transaction (Manager+)

### Menu Items
- `GET /api/menu` - Get menu items
- `GET /api/menu/:id` - Get single menu item
- `POST /api/menu` - Create menu item (Admin only)
- `PUT /api/menu/:id` - Update menu item (Admin only)
- `DELETE /api/menu/:id` - Deactivate menu item (Admin only)
- `POST /api/menu/sync` - Batch sync menu items

### Health Check
- `GET /health` - Server status

## Authentication

All protected routes require a JWT token in the Authorization header:
```
Authorization: Bearer <token>
```

## Seeding Initial Data

To create an initial admin account, you can use MongoDB Compass or the MongoDB shell:

```javascript
db.employees.insertOne({
  name: "Admin",
  pin: "0000",
  role: "admin",
  isActive: true,
  isClockedIn: false,
  totalHours: 0,
  locationId: "main",
  createdAt: new Date(),
  updatedAt: new Date()
});
```

## MongoDB Atlas Setup (Cloud)

1. Create a free cluster at https://www.mongodb.com/cloud/atlas
2. Create a database user
3. Whitelist your IP address (or 0.0.0.0/0 for development)
4. Get your connection string and update MONGODB_URI in `.env`

## Project Structure

```
backend/
├── config/
│   └── db.js              # Database connection
├── controllers/
│   ├── authController.js
│   ├── employeeController.js
│   ├── transactionController.js
│   └── menuController.js
├── middleware/
│   └── auth.js            # JWT authentication
├── models/
│   ├── Employee.js
│   ├── Transaction.js
│   ├── MenuItem.js
│   └── Location.js
├── routes/
│   ├── authRoutes.js
│   ├── employeeRoutes.js
│   ├── transactionRoutes.js
│   └── menuRoutes.js
├── .env.example
├── package.json
├── server.js
└── README.md
```

## Development

The server uses nodemon for auto-reload during development:
```bash
npm run dev
```

## Testing

Test the API using:
- Postman
- cURL
- Thunder Client (VS Code extension)

Example login request:
```bash
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"name":"Admin","pin":"0000"}'
```
