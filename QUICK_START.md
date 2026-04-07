# Excavation System - Quick Start Guide

## Fastest Way to Start

### Windows (PowerShell)
```powershell
cd backend
npm install
npm run dev
```

Then in another terminal:
```powershell
cd frontend
npm install
npm run dev
```

Then in a third terminal (optional, for simulated data):
```powershell
cd backend
node generate-data.js
```

### macOS/Linux
```bash
# Make script executable
chmod +x start.sh

# Run the start script
./start.sh --seed --generate
```

Or manually:
```bash
# Terminal 1
cd backend && npm install && npm run dev

# Terminal 2
cd frontend && npm install && npm run dev

# Terminal 3 (optional)
cd backend && node generate-data.js
```

## First Time Users

1. **Start Backend** (http://localhost:5000)
```bash
cd backend
npm install
npm run dev
```

2. **Start Frontend** (http://localhost:5173)
```bash
cd frontend
npm install
npm run dev
```

3. **Login with Demo Account**
   - Email: admin@excavation.com
   - Password: admin123

4. **Generate Sample Data** (optional)
```bash
cd backend
node generate-data.js
```

## Troubleshooting

### MongoDB Connection Error
- Make sure MongoDB is running locally or update MONGODB_URI in backend/.env

### Port Already in Use
```bash
# Find process on port 5000
lsof -i :5000

# Kill it
kill -9 <PID>
```

### Dependencies Installation Failed
```bash
# Clear npm cache and retry
npm cache clean --force
npm install
```

## Docker Deployment

```bash
docker-compose up -d
```

Access at: http://localhost:5173

## Production Build

```bash
# Frontend
cd frontend
npm run build

# Output is in frontend/dist/
```

## Database Seeding

```bash
cd backend
node utils/database.js
```

Creates sample users and vehicles.

## Environment Variables

Backend (.env):
```
PORT=5000
MONGODB_URI=mongodb://localhost:27017/excavation-system
JWT_SECRET=your-secret-key
NODE_ENV=development
CORS_ORIGIN=http://localhost:5173
```

## Common Commands

```bash
# Backend Development
npm run dev

# Frontend Development
npm run dev

# Frontend Build
npm run build

# Generate Telemetry Data
node generate-data.js

# Seed Database
node utils/database.js

# Backend Production
NODE_ENV=production npm start
```

## API Documentation

### Base URL
```
http://localhost:5000/api
```

### Example: Get Dashboard Stats
```bash
curl -H "Authorization: Bearer YOUR_TOKEN" \
  http://localhost:5000/api/dashboard/stats
```

## Live Features

- Real-time vehicle tracking
- Live overload alerts
- Real-time trip monitoring
- Live violation notifications
- Real-time map updates

## Default Accounts

| Role | Email | Password |
|------|-------|----------|
| Admin | admin@excavation.com | admin123 |
| Operator | operator@excavation.com | operator123 |
| Driver | driver1@excavation.com | driver123 |

## Support

- Documentation: See README.md
- Issues: Check troubleshooting section above
- Contact: support@excavation.com
