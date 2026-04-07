#!/bin/bash

# Excavation System - Quick Start Script
# This script sets up and starts the entire application

set -e

echo "=================================="
echo "Smart Excavation Transport Monitor"
echo "Quick Start"
echo "=================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo -e "${RED}✗ Node.js is not installed${NC}"
    echo "Please install Node.js from https://nodejs.org/"
    exit 1
fi

echo -e "${GREEN}✓ Node.js is installed$(node --version)${NC}"

# Check if MongoDB is installed or running
if command -v mongod &> /dev/null; then
    echo -e "${GREEN}✓ MongoDB is installed${NC}"
    # Try to connect to MongoDB
    if nc -z localhost 27017 2>/dev/null; then
        echo -e "${GREEN}✓ MongoDB is running on port 27017${NC}"
    else
        echo -e "${YELLOW}⚠ MongoDB is not running. Starting MongoDB...${NC}"
        # Try to start MongoDB (platform-specific)
        if [[ "$OSTYPE" == "darwin"* ]]; then
            # macOS
            brew services start mongodb-community || echo "Could not start MongoDB"
        elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
            # Linux
            sudo systemctl start mongod || echo "Could not start MongoDB"
        fi
    fi
else
    echo -e "${YELLOW}⚠ MongoDB is not installed${NC}"
    echo "MongoDB is recommended for local development"
    echo "For Docker deployment, MongoDB will be automatically started"
fi

# Backend Setup
echo ""
echo -e "${YELLOW}Setting up Backend...${NC}"
cd backend

if [ ! -d "node_modules" ]; then
    echo "Installing backend dependencies..."
    npm install
else
    echo -e "${GREEN}✓ Backend dependencies already installed${NC}"
fi

# Create .env if it doesn't exist
if [ ! -f ".env" ]; then
    echo "Creating .env file..."
    cp .env.example .env
    echo -e "${YELLOW}⚠ Please update backend/.env with your MongoDB URI if needed${NC}"
else
    echo -e "${GREEN}✓ .env file exists${NC}"
fi

# Seed Database (optional)
if [ "$1" == "--seed" ]; then
    echo "Seeding database..."
    node utils/database.js
fi

cd ..

# Frontend Setup
echo ""
echo -e "${YELLOW}Setting up Frontend...${NC}"
cd frontend

if [ ! -d "node_modules" ]; then
    echo "Installing frontend dependencies..."
    npm install
else
    echo -e "${GREEN}✓ Frontend dependencies already installed${NC}"
fi

cd ..

# Start the application
echo ""
echo -e "${GREEN}=================================="
echo "Starting Application"
echo "==================================${NC}"
echo ""
echo "Backend will start on:   http://localhost:5000"
echo "Frontend will start on:  http://localhost:5173"
echo ""
echo -e "${YELLOW}Opening 3 terminals...${NC}"
echo ""

# Create startup script for each component
# Terminal 1: Backend
if command -v gnome-terminal &> /dev/null; then
    gnome-terminal -- bash -c "cd backend && npm run dev; bash"
elif command -v xterm &> /dev/null; then
    xterm -e "cd backend && npm run dev" &
elif [[ "$OSTYPE" == "darwin"* ]]; then
    open -a Terminal backend/start-backend.sh &
fi

# Terminal 2: Frontend
if command -v gnome-terminal &> /dev/null; then
    gnome-terminal -- bash -c "cd frontend && npm run dev; bash"
elif command -v xterm &> /dev/null; then
    xterm -e "cd frontend && npm run dev" &
elif [[ "$OSTYPE" == "darwin"* ]]; then
    open -a Terminal frontend/start-frontend.sh &
fi

# Terminal 3: Data Generator (optional)
if [ "$1" == "--generate" ] || [ "$2" == "--generate" ]; then
    if command -v gnome-terminal &> /dev/null; then
        gnome-terminal -- bash -c "cd backend && node generate-data.js; bash"
    fi
fi

echo ""
echo -e "${GREEN}✓ Setup complete!${NC}"
echo ""
echo "In a few seconds, your browser should open with the application."
echo "If not, manually open: http://localhost:5173"
echo ""
echo "Demo Credentials:"
echo "  Admin:    admin@excavation.com / admin123"
echo "  Operator: operator@excavation.com / operator123"
echo "  Driver:   driver1@excavation.com / driver123"
echo ""

# Try to open browser
if command -v xdg-open &> /dev/null; then
    xdg-open http://localhost:5173
elif [[ "$OSTYPE" == "darwin"* ]]; then
    open http://localhost:5173
elif command -v start &> /dev/null; then
    start http://localhost:5173
fi

echo "Press Ctrl+C to stop the application"
