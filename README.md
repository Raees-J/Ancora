# Ancora POS System

A production-ready, local-first Point of Sale system built with Flutter for desktop, featuring cloud synchronization, RESTful API backend, and web-based management dashboard. Designed for restaurants, cafes, and retail businesses requiring offline-capable operations with centralized data management.

## 🎯 Features

### Desktop POS Application
- ✅ **Local-First Architecture**: Isar embedded database for offline operations
- ✅ **RBAC Authentication**: Name+PIN login with role-based permissions (Staff/Manager/Admin)
- ✅ **Employee Management**: Clock in/out tracking with automatic hours calculation
- ✅ **Multi-Location Support**: Manage multiple branches from a single system
- ✅ **Manager Override**: Supervisor PIN for elevated transactions
- ✅ **Modern UI**: Smooth animations, responsive design, intuitive workflows
- ✅ **Background Sync**: Automatic cloud sync when internet connection available
- ✅ **Transaction Management**: Refunds, voids, dine-in/takeout tracking

### Backend API
- ✅ **RESTful Architecture**: Express.js server with comprehensive endpoints
- ✅ **JWT Authentication**: Secure token-based authentication (8-hour expiry)
- ✅ **Comprehensive Error Handling**: Mongoose validation, duplicate keys, graceful shutdown
- ✅ **Transaction Sync**: Batch sync support for high-volume POS operations
- ✅ **Audit Trail**: Full transaction history with employee attribution
- ✅ **Security**: Request size limits, trust proxy, environment-aware logging

### Web Management Dashboard
- ✅ **Type-Safe TypeScript**: Full type safety with React event handlers
- ✅ **Employee Dashboard**: View all employees, clock status, hours worked
- ✅ **Transaction Reports**: Filter by date, location, employee, status
- ✅ **Menu Management**: Create, edit, and organize menu items
- ✅ **Real-Time Data**: Direct MongoDB queries for instant insights
- ✅ **Responsive Design**: Tailwind CSS for mobile and desktop

## 🚀 Tech Stack

### Desktop POS App
| Technology | Version | Purpose |
|------------|---------|---------|
| Flutter | 3.35.7 | Cross-platform UI framework |
| Dart | 3.9.2 | Programming language |
| Isar | 3.1.0+1 | Local NoSQL embedded database |
| Riverpod | 2.6.1 | Reactive state management with DI |

### Backend API
| Technology | Version | Purpose |
|------------|---------|---------|
| Node.js | 16+ | JavaScript runtime environment |
| Express | 4.18.2 | Web application framework |
| MongoDB | 6.0+ | Cloud NoSQL database |
| Mongoose | 8.0.3 | MongoDB object modeling (ODM) |
| JWT | 9.0.2 | JSON Web Token authentication |
| Morgan | 1.10.0 | HTTP request logging |

### Web Dashboard
| Technology | Version | Purpose |
|------------|---------|---------|
| Next.js | 14.0.4 | React meta-framework with SSR |
| TypeScript | 5.3.3 | Type-safe JavaScript |
| React | 18.2.0 | UI component library |
| Tailwind CSS | 3.4.0 | Utility-first CSS framework |


## 📁 Project Structure

```
Ancora/
├── lib/                           # Flutter Desktop POS Application
│   ├── models/
│   │   ├── employee.dart          # Employee schema with Isar annotations
│   │   ├── transaction.dart       # Transaction schema
│   │   ├── menu_item.dart         # Menu item schema
│   │   └── location.dart          # Location schema
│   ├── providers/
│   │   ├── auth_provider.dart     # Authentication state (login, clock, override)
│   │   ├── cart_provider.dart     # Shopping cart state management
│   │   └── transaction_provider.dart  # Transaction history
│   ├── screens/
│   │   ├── login_screen.dart      # Name+PIN authentication UI
│   │   ├── pos_screen.dart        # Main POS interface
│   │   ├── manager_screen.dart    # Reports and overrides
│   │   └── admin_screen.dart      # Employee and menu management
│   ├── services/
│   │   ├── isar_service.dart      # Local database operations (CRUD)
│   │   ├── api_service.dart       # REST API client for cloud sync
│   │   └── sync_service.dart      # Background sync orchestration
│   └── main.dart                  # App entry point
│
├── backend/                       # Node.js + Express REST API
│   ├── models/
│   │   ├── Employee.js            # Mongoose schema for employees
│   │   ├── Transaction.js         # Transaction schema with validation
│   │   ├── MenuItem.js            # Menu item schema
│   │   └── Location.js            # Location schema
│   ├── routes/
│   │   ├── auth.js                # POST /login, /verify, /clock-in, /clock-out
│   │   ├── employees.js           # CRUD endpoints for employees
│   │   ├── transactions.js        # Transaction endpoints + batch sync
│   │   └── menu.js                # Menu management endpoints
│   ├── middleware/
│   │   ├── auth.js                # JWT verification middleware
│   │   └── roleCheck.js           # Role-based permission checks
│   ├── server.js                  # Express server with error handling
│   ├── seed.js                    # Database seeding script
│   ├── .env                       # Environment configuration (gitignored)
│   ├── API.md                     # Comprehensive API documentation
│   └── package.json               # Dependencies and scripts
│
└── web-dashboard/                 # Next.js Management Dashboard
    ├── app/
    │   ├── page.tsx               # Login page with type-safe forms
    │   ├── dashboard/
    │   │   ├── page.tsx           # Main dashboard overview
    │   │   ├── employees/         # Employee management pages
    │   │   ├── transactions/      # Transaction reports
    │   │   └── menu/              # Menu item management
    │   ├── layout.tsx             # Root layout with providers
    │   └── globals.css            # Tailwind base styles
    ├── components/
    │   ├── EmployeeTable.tsx      # Reusable employee list component
    │   └── TransactionChart.tsx   # Sales analytics visualization
    ├── .env.local                 # Environment variables (gitignored)
    ├── next.config.js             # Next.js configuration
    ├── tailwind.config.ts         # Tailwind CSS customization
    └── package.json               # 430+ dependencies installed
```

## 🛠️ Getting Started

### Prerequisites
- **Flutter SDK**: 3.35.7 or higher ([install](https://flutter.dev/docs/get-started/install))
- **Dart SDK**: 3.9.2 or higher (included with Flutter)
- **Node.js**: 16+ ([install](https://nodejs.org/))
- **npm**: 8+ (included with Node.js)
- **MongoDB Atlas**: Free tier account ([sign up](https://www.mongodb.com/cloud/atlas))
- **Git**: Version control ([install](https://git-scm.com/))

### 1️⃣ Clone Repository

```bash
git clone https://github.com/Raees-J/Ancora.git
cd Ancora
```

### 2️⃣ Backend Setup (Node.js + Express + MongoDB)

```bash
cd backend
npm install

# Create environment configuration
# Windows (PowerShell):
@"
MONGODB_URI=mongodb+srv://username:password@cluster.mongodb.net/ancora
JWT_SECRET=your-super-secret-jwt-key-minimum-32-characters-random-string
PORT=5000
NODE_ENV=development
ALLOWED_ORIGINS=http://localhost:3000,http://localhost:5173
"@ | Out-File -FilePath .env -Encoding UTF8

# Seed the database with demo data
npm run seed

# Start the development server
npm run dev
# Output: Server running on http://localhost:5000
```

**MongoDB Setup:**
1. Create free cluster on [MongoDB Atlas](https://www.mongodb.com/cloud/atlas)
2. Create database user with read/write permissions
3. Whitelist your IP address (or use 0.0.0.0/0 for development)
4. Copy connection string and replace `<password>` with your actual password
5. Replace `MONGODB_URI` in `.env` file

### 3️⃣ Flutter Desktop App Setup

```bash
# Navigate to project root (if in backend/)
cd ..

# Install Flutter dependencies
flutter pub get

# Generate Isar database code
dart run build_runner build --delete-conflicting-outputs
# Output: Succeeded after 1.1s with 0 outputs (4 actions)

# Verify Flutter setup
flutter doctor

# Run the desktop application
flutter run -d windows  # Windows
flutter run -d macos    # macOS
flutter run -d linux    # Linux

# For release build:
flutter build windows --release
```

**Troubleshooting:**
- If Isar code generation fails, ensure `isar` and `isar_flutter_libs` versions match in `pubspec.yaml`
- On macOS, you may need to enable desktop support: `flutter config --enable-macos-desktop`
- On Linux, install required dependencies: `sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev`

### 4️⃣ Web Dashboard Setup (Next.js)

```bash
cd web-dashboard
npm install

# Create environment configuration
# Windows (PowerShell):
echo "NEXT_PUBLIC_API_URL=http://localhost:5000/api" | Out-File -FilePath .env.local -Encoding UTF8

# Start the development server
npm run dev
# Output: Ready on http://localhost:3000

# For production build:
npm run build
npm start
```

## 🔐 Default Demo Accounts

After running `npm run seed` in the backend, use these accounts to log in:

| Name | PIN | Role | Access Level | Use Case |
|------|-----|------|--------------|----------|
| **Admin** | `0000` | Admin | Full system access | System configuration, user management |
| **Manager** | `1234` | Manager | Reports, overrides, employee view | Shift supervision, transaction approvals |
| **Sarah** | `2222` | Staff | POS operations only | Take orders, process payments |
| **Staff** | `5678` | Staff | POS operations only | General cashier duties |
| **John** | `1111` | Staff | POS operations only | Part-time staff member |

**Security Note:** Change default PINs in production! These are for demo purposes only.

## 🏗️ Architecture

### Local-First Design Philosophy
```
┌─────────────────────────────────────────────────────────────┐
│                    Flutter Desktop POS                       │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  UI Layer (Screens)                                   │  │
│  └────────────────────┬─────────────────────────────────┘  │
│  ┌────────────────────▼─────────────────────────────────┐  │
│  │  State Management (Riverpod Providers)               │  │
│  └────────────────────┬─────────────────────────────────┘  │
│  ┌────────────────────▼─────────────────────────────────┐  │
│  │  Business Logic (Services)                            │  │
│  │  • IsarService (Local DB)                            │  │
│  │  • ApiService (REST Client)                          │  │
│  │  • SyncService (Background Sync)                     │  │
│  └────────┬───────────────────────────────┬─────────────┘  │
│           │                               │                 │
│  ┌────────▼──────┐           ┌───────────▼──────────────┐  │
│  │  Isar DB      │           │  REST API Client         │  │
│  │  (Offline)    │           │  (When Online)           │  │
│  └───────────────┘           └──────────┬───────────────┘  │
└────────────────────────────────────────┼──────────────────┘
                                         │
                        ┌────────────────▼────────────────┐
                        │   Express REST API (Node.js)    │
                        │   • JWT Authentication          │
                        │   • Mongoose Validation         │
                        │   • Error Handling              │
                        └────────────────┬────────────────┘
                                         │
                        ┌────────────────▼────────────────┐
                        │      MongoDB Atlas              │
                        │   • Centralized Data Store      │
                        │   • Multi-Location Sync         │
                        └─────────────────────────────────┘
                                         │
                        ┌────────────────▼────────────────┐
                        │   Next.js Web Dashboard         │
                        │   • TypeScript Type Safety      │
                        │   • Real-Time Reports           │
                        └─────────────────────────────────┘
```

### Data Flow

**1. Offline Operation (No Internet)**
```
User Action → Riverpod State → Isar Local DB → UI Update
                                    │
                                    └─→ Queued for Sync
```

**2. Online Sync (Background)**
```
Sync Service (Timer/Trigger) → Isar (Get Unsynced) → API Client (Batch POST) → MongoDB
                                                                                    │
                                                                                    └─→ Update Sync Status
```

**3. Web Dashboard (Real-Time)**
```
User Request → Next.js API Route → Express Backend → MongoDB → JSON Response → UI Render
```

### Role Permissions Matrix

| Feature | Staff | Manager | Admin |
|---------|:-----:|:-------:|:-----:|
| **Authentication** |
| Login/Logout | ✅ | ✅ | ✅ |
| Clock In/Out | ✅ | ✅ | ✅ |
| **POS Operations** |
| Create Transaction | ✅ | ✅ | ✅ |
| View Own Transactions | ✅ | ✅ | ✅ |
| **Manager Functions** |
| View All Transactions | ❌ | ✅ | ✅ |
| Approve Refunds | ❌ | ✅ | ✅ |
| Approve Voids | ❌ | ✅ | ✅ |
| Override Transactions | ❌ | ✅ | ✅ |
| View Reports | ❌ | ✅ | ✅ |
| View All Employees | ❌ | ✅ | ✅ |
| **Admin Functions** |
| Create Employee | ❌ | ❌ | ✅ |
| Edit Employee | ❌ | ❌ | ✅ |
| Deactivate Employee | ❌ | ❌ | ✅ |
| Manage Menu Items | ❌ | ❌ | ✅ |
| Manage Locations | ❌ | ❌ | ✅ |
| System Configuration | ❌ | ❌ | ✅ |

## 📖 API Documentation

Complete API documentation with request/response examples available at:
👉 [backend/API.md](backend/API.md)

**Quick Reference:**
- **Authentication**: `POST /api/auth/login`, `/clock-in`, `/clock-out`
- **Employees**: `GET|POST|PUT|DELETE /api/employees`
- **Transactions**: `GET|POST /api/transactions`, `POST /transactions/sync`
- **Menu**: `GET|POST|PUT|DELETE /api/menu`

**Example API Call:**
```bash
# Login
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"name":"Admin","pin":"0000"}'

# Response:
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "employee": {
    "id": "507f1f77bcf86cd799439011",
    "name": "Admin",
    "role": "admin"
  }
}
```

## 🧪 Development

### Code Generation (Flutter)
When modifying Isar models (`@collection` classes):

```bash
dart run build_runner build --delete-conflicting-outputs

# For continuous watch mode during development:
dart run build_runner watch --delete-conflicting-outputs
```

### Backend Scripts

```bash
cd backend

# Start development server with hot reload
npm run dev

# Seed database with demo data
npm run seed

# Start production server
npm start
```

### Web Dashboard Scripts

```bash
cd web-dashboard

# Development server with hot reload
npm run dev

# Production build
npm run build

# Start production server
npm start
```

## 🚢 Deployment

### Backend Deployment (Railway/Render/Heroku)

**Railway (Recommended)**
1. Create new project on [Railway.app](https://railway.app)
2. Connect GitHub repository
3. Add MongoDB Atlas database (or use Railway's MongoDB)
4. Set environment variables:
   - `MONGODB_URI`: Your MongoDB connection string
   - `JWT_SECRET`: Strong random string (32+ chars)
   - `NODE_ENV`: `production`
   - `ALLOWED_ORIGINS`: Your web dashboard URL
5. Deploy from `main` branch

### Web Dashboard Deployment (Vercel/Netlify)

**Vercel (Recommended)**
```bash
cd web-dashboard
npm install -g vercel
vercel

# Or via GitHub integration:
# 1. Import repository on vercel.com
# 2. Set Root Directory: web-dashboard
# 3. Set Environment Variables:
#    NEXT_PUBLIC_API_URL=https://your-backend-url.com/api
# 4. Deploy
```

### Flutter Desktop Distribution

**Windows**
```bash
flutter build windows --release

# Binary location: build/windows/runner/Release/
```

**macOS**
```bash
flutter build macos --release

# Binary location: build/macos/Build/Products/Release/Ancora.app
```

**Linux**
```bash
flutter build linux --release

# Binary location: build/linux/x64/release/bundle/
```

## 🐛 Troubleshooting

### Common Issues

**1. Flutter: Isar code generation fails**
```bash
# Solution: Clean and regenerate
flutter clean
flutter pub get
dart run build_runner clean
dart run build_runner build --delete-conflicting-outputs
```

**2. Backend: Cannot connect to MongoDB**
```
Error: MongooseServerSelectionError: connect ECONNREFUSED
```
- ✅ Check MongoDB URI in `.env`
- ✅ Verify IP whitelist in MongoDB Atlas (use `0.0.0.0/0` for dev)
- ✅ Confirm username/password are correct
- ✅ Check network firewall settings

**3. Web Dashboard: API calls fail (CORS)**
```
Access to fetch blocked by CORS policy
```
- ✅ Add `http://localhost:3000` to `ALLOWED_ORIGINS` in backend `.env`
- ✅ Restart backend server after changing `.env`

## 🤝 Contributing

Contributions are welcome! Please follow these guidelines:

1. **Fork** the repository
2. **Create** a feature branch: `git checkout -b feature/amazing-feature`
3. **Commit** your changes: `git commit -m 'Add amazing feature'`
4. **Push** to the branch: `git push origin feature/amazing-feature`
5. **Open** a Pull Request with detailed description

### Code Style
- **Flutter/Dart**: Follow [Effective Dart](https://dart.dev/guides/language/effective-dart)
- **TypeScript**: Use ESLint rules defined in project
- **Node.js**: Follow [Airbnb JavaScript Style Guide](https://github.com/airbnb/javascript)

## 📄 License

This project is licensed under the **MIT License** - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Flutter team for excellent desktop support
- Isar database for fast local storage
- MongoDB Atlas for reliable cloud database
- Riverpod for clean state management architecture

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/Raees-J/Ancora/issues)
- **Discussions**: [GitHub Discussions](https://github.com/Raees-J/Ancora/discussions)

---

**Built with ❤️ using Flutter, Node.js, and MongoDB**
