# Deployment Guide

## Smart Excavation Transport Monitoring System

This guide covers local development, staging, and production deployment options.

## Prerequisites

- Node.js >= 16
- npm or yarn
- MongoDB (local or cloud)
- Docker & Docker Compose (optional)
- Git

## Local Development Setup

### 1. Quick Start

```bash
# Navigate to project
cd "Excavation System"

# Start Backend
cd backend
npm install
npm run dev

# In another terminal, start Frontend
cd frontend
npm install
npm run dev

# Optional: Generate test data
cd backend
node generate-data.js
```

**Access:**
- Frontend: http://localhost:5173
- Backend API: http://localhost:5000
- API Docs: http://localhost:5000/api

### 2. Environment Configuration

**Backend (.env):**
```
PORT=5000
MONGODB_URI=mongodb://localhost:27017/excavation-system
JWT_SECRET=your-super-secret-key-change-this
NODE_ENV=development
CORS_ORIGIN=http://localhost:5173
```

**Frontend (Vite auto-detects):**
Configured in `vite.config.js` for local proxy to backend.

## Docker Deployment

### Quick Docker Start

```bash
# Build and run all services
docker-compose up -d

# Stop services
docker-compose down

# View logs
docker-compose logs -f backend
docker-compose logs -f frontend
```

**Access:**
- Frontend: http://localhost:5173
- Backend: http://localhost:5000
- MongoDB: mongodb://localhost:27017

### Docker Compose Services

1. **MongoDB** - Database (port 27017)
2. **Backend** - Node.js/Express API (port 5000)
3. **Frontend** - React/Vite app (port 5173)

## Production Deployment

### Backend (Node.js)

#### Option 1: Heroku

```bash
# Create Heroku app
heroku create your-app-name

# Set environment variables
heroku config:set MONGODB_URI=your_mongodb_atlas_uri
heroku config:set JWT_SECRET=your_production_secret
heroku config:set NODE_ENV=production
heroku config:set CORS_ORIGIN=https://your-domain.com

# Deploy
git subtree push --prefix backend heroku main
```

#### Option 2: AWS EC2

```bash
# SSH into EC2
ssh -i key.pem ec2-user@your-instance

# Install Node.js
curl -fsSL https://rpm.nodesource.com/setup_18.x | sudo bash -
sudo yum install nodejs -y

# Install PM2 (process manager)
sudo npm install -g pm2

# Clone repo and setup
git clone your-repo
cd your-repo/backend
npm install --production

# Start with PM2
pm2 start server.js --name "excavation-api"
pm2 save
```

#### Option 3: DigitalOcean App Platform

```bash
# Create app.yaml
name: excavation-api
services:
- name: api
  github:
    repo: your/repo
    branch: main
  build_command: npm ci && npm run build
  run_command: node server.js
  http_port: 5000
  envs:
  - key: MONGODB_URI
    value: ${mongodb_uri}
  - key: JWT_SECRET
    value: ${jwt_secret}
```

### Frontend (React)

#### Option 1: Vercel

```bash
# Install Vercel CLI
npm i -g vercel

# Deploy
cd frontend
vercel

# Configure environment
vercel env add VITE_API_URL
vercel env add VITE_SOCKET_URL
```

#### Option 2: Netlify

```bash
# Install Netlify CLI
npm i -g netlify-cli

# Build
cd frontend
npm run build

# Deploy
netlify deploy --prod --dir=dist
```

#### Option 3: AWS S3 + CloudFront

```bash
# Build
npm run build

# Upload to S3
aws s3 sync dist/ s3://your-bucket-name --delete

# Create CloudFront distribution
# Set origin to S3 bucket
# Set default root to index.html
```

## Database Options

### MongoDB Atlas (Cloud)

```bash
# 1. Create cluster at mongodb.com/atlas
# 2. Create database user
# 3. Whitelist IP address
# 4. Get connection string

# Use in .env:
MONGODB_URI=mongodb+srv://user:password@cluster.mongodb.net/excavation-system?retryWrites=true&w=majority
```

### Self-Hosted MongoDB

```bash
# Install
docker run -d -p 27017:27017 --name mongodb mongo:5.0

# Backup
mongodump --uri="mongodb://localhost:27017/excavation-system"

# Restore
mongorestore --uri="mongodb://localhost:27017" dump/
```

## Security Best Practices

### Environment Variables
- Never commit .env files
- Use `.env.example` for template
- Rotate secrets regularly
- Use strong JWT secrets (min 32 chars)

### CORS Configuration
```javascript
// backend/server.js
const corsOptions = {
  origin: process.env.CORS_ORIGIN || 'http://localhost:5173',
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'DELETE']
};
```

### SSL/HTTPS
```bash
# Use Let's Encrypt with Nginx
sudo certbot certonly --nginx -d your-domain.com

# Enable in Nginx config
ssl_certificate /etc/letsencrypt/live/your-domain.com/fullchain.pem;
ssl_certificate_key /etc/letsencrypt/live/your-domain.com/privkey.pem;
```

### Rate Limiting
```javascript
// backend/server.js
const rateLimit = require('express-rate-limit');

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 100
});

app.use(limiter);
```

## Monitoring & Logging

### Backend Logging
```javascript
// Use Winston or Bunyan
const winston = require('winston');

const logger = winston.createLogger({
  level: 'info',
  format: winston.format.json(),
  transports: [
    new winston.transports.File({ filename: 'error.log', level: 'error' }),
    new winston.transports.File({ filename: 'combined.log' })
  ]
});
```

### Application Monitoring
- Use New Relic or Datadog
- Set up APM
- Monitor MongoDB performance
- Track Socket.io connections

### Logging Services
- Sentry for error tracking
- LogRocket for frontend
- Papertrail for centralized logging

## Scaling Considerations

### Load Balancing
- Use Nginx as reverse proxy
- Load balance across multiple backend instances
- Use Redis for session management

### Database Scaling
- Enable MongoDB replication
- Use sharding for large datasets
- Archive old telemetry data

### Caching
```javascript
// Redis caching
const redis = require('redis');
const client = redis.createClient();

// Cache dashboard stats
const cacheKey = 'dashboard:stats';
```

### CDN
- Cloudflare for static assets
- CloudFront for S3
- Compress assets (gzip)

## Backup & Recovery

### Database Backup

```bash
# Automated daily backups
0 2 * * * mongodump --uri="mongodb://localhost:27017" --out /backups/$(date +\%Y\%m\%d)

# Keep 30 days of backups
find /backups -type d -mtime +30 -delete
```

### Database Recovery

```bash
mongorestore --uri="mongodb://localhost:27017" /backups/20240101
```

## Performance Optimization

### Backend
- Enable compression: `app.use(express.static(...))`
- Use clustering for multi-core
- Implement caching layer
- Database query optimization

### Frontend
- Code splitting with Vite
- Image optimization
- Lazy loading
- Minification (Vite default)

### Network
- Gzip compression
- HTTP/2 push
- CDN for static assets
- API response caching

## CI/CD Pipeline

### GitHub Actions Example

```yaml
name: Deploy

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v2
    
    - name: Install dependencies
      run: |
        cd backend && npm ci
        cd ../frontend && npm ci
    
    - name: Build frontend
      run: cd frontend && npm run build
    
    - name: Deploy to production
      run: |
        # Deploy commands here
```

## Troubleshooting

### High Memory Usage
```bash
# Check process memory
ps aux | grep node

# Increase Node memory limit
NODE_OPTIONS=--max-old-space-size=4096 npm start
```

### Database Connection Issues
```bash
# Test MongoDB connection
mongosh "mongodb://localhost:27017"

# Check network connectivity
telnet localhost 27017
```

### CORS Errors
- Check CORS_ORIGIN matches frontend URL
- Verify credentials in requests
- Check browser console for details

## Maintenance Tasks

### Daily
- Monitor error logs
- Check database size
- Verify backups

### Weekly
- Clean old telemetry data
- Review security logs
- Update dependencies (npm audit)

### Monthly
- Database optimization
- SSL certificate check
- Performance review

## Support & Help

- Documentation: See README.md
- Issues: GitHub issues
- Email: support@excavation.com
- Phone: +1-800-EXCAVATE

---

**Last Updated**: 2024
**Version**: 1.0.0
