# Ancora POS Web Dashboard

Next.js web dashboard for managing the Ancora POS system remotely.

## Features

- 🔐 Secure authentication (Name + PIN for managers/admins)
- 👥 Employee management (create, edit, deactivate)
- 📊 Real-time analytics dashboard
- 💳 Transaction history and filtering
- 📈 Financial reports (daily, weekly, monthly)
- 🎨 Modern UI matching the POS app design

## Setup

### Prerequisites
- Node.js 18+ and npm
- Backend API running on http://localhost:5000

### Installation

1. Install dependencies:
```bash
cd web-dashboard
npm install
```

2. Create `.env.local`:
```env
NEXT_PUBLIC_API_URL=http://localhost:5000/api
```

3. Run development server:
```bash
npm run dev
```

The dashboard will be available at http://localhost:3001

4. Login with demo accounts:
- Admin: Name=`Admin`, PIN=`0000`
- Manager: Name=`Manager`, PIN=`1234`

## Project Structure

```
web-dashboard/
├── app/
│   ├── page.tsx                    # Login page
│   ├── layout.tsx                  # Root layout
│   ├── globals.css                 # Global styles
│   └── dashboard/
│       ├── layout.tsx              # Dashboard layout with sidebar
│       ├── page.tsx                # Dashboard home (stats)
│       ├── employees/
│       │   └── page.tsx            # Employee management
│       ├── transactions/
│       │   └── page.tsx            # Transaction history
│       └── reports/
│           └── page.tsx            # Financial reports
├── lib/
│   ├── api.ts                      # Axios API client
│   └── auth-context.tsx            # Authentication context
├── package.json
├── tsconfig.json
├── tailwind.config.js
└── next.config.js
```

## Pages

### Login (`/`)
- Name + PIN authentication
- Validates manager/admin role
- Redirects to dashboard on success

### Dashboard (`/dashboard`)
- Today's statistics
- Revenue overview
- Active employees count
- Quick action buttons

### Employees (`/dashboard/employees`)
- View all employees
- Add new employees (admin only)
- Edit employee details (admin only)
- Deactivate employees (admin only)
- View clock-in status and total hours

### Transactions (`/dashboard/transactions`)
- View all transactions
- Filter by status (completed, voided, refunded)
- Display transaction details
- Export options

### Reports (`/dashboard/reports`)
- Today's revenue
- Weekly revenue (last 7 days)
- Monthly revenue (last 30 days)
- Transaction metrics
- Export functionality

## API Integration

The dashboard connects to the backend API using axios:

```typescript
import api from '@/lib/api';

// Example: Fetch employees
const response = await api.get('/employees');

// Example: Create employee
await api.post('/employees', { name, pin, role, locationId });
```

All requests automatically include the JWT token from localStorage.

## Authentication Flow

1. User enters name and PIN on login page
2. POST request to `/api/auth/login`
3. Backend validates credentials and returns JWT token
4. Token stored in localStorage
5. Token included in all subsequent API requests
6. Token verified on each protected route

## Role-Based Access

- **Staff**: Cannot access web dashboard
- **Manager**: Can view all data, cannot modify employees
- **Admin**: Full access to all features

## Development

```bash
# Development mode with hot reload
npm run dev

# Build for production
npm run build

# Run production build
npm start

# Lint code
npm run lint
```

## Deployment

### Vercel (Recommended)
```bash
npm install -g vercel
vercel login
vercel
```

### Docker
```dockerfile
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY . .
RUN npm run build
EXPOSE 3001
CMD ["npm", "start"]
```

## Environment Variables

- `NEXT_PUBLIC_API_URL`: Backend API URL (default: http://localhost:5000/api)

## Security

- JWT token authentication
- Role-based access control
- Automatic token refresh on 401 errors
- Secure password input (masked)
- HTTPS recommended for production

## Browser Support

- Chrome (latest)
- Firefox (latest)
- Safari (latest)
- Edge (latest)

## Troubleshooting

### Cannot connect to API
- Ensure backend is running on http://localhost:5000
- Check CORS settings in backend `.env`
- Verify `NEXT_PUBLIC_API_URL` is correct

### Login fails
- Verify employee exists in database
- Check employee role (must be manager or admin)
- Ensure employee is active (`isActive: true`)

### 401 Unauthorized errors
- Token may have expired (8-hour lifetime)
- Re-login to get new token
- Check backend JWT_SECRET matches

## Contributing

This dashboard is part of the Ancora POS system and should maintain design consistency with the Flutter app (primary color: #6C5DD3).
