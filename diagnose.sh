#!/bin/bash

# ServiceDesk AI - Diagnostic & Fix Script
# Run this if you encounter any issues

echo "╔════════════════════════════════════════════════╗"
echo "║   ServiceDesk AI - Diagnostic Tool           ║"
echo "╚════════════════════════════════════════════════╝"
echo ""

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

ERRORS=0

# Function to check command exists
check_command() {
    if command -v $1 &> /dev/null; then
        echo -e "${GREEN}✓${NC} $1 is installed"
        return 0
    else
        echo -e "${RED}✗${NC} $1 is NOT installed"
        ERRORS=$((ERRORS + 1))
        return 1
    fi
}

# Function to check port
check_port() {
    if lsof -Pi :$1 -sTCP:LISTEN -t >/dev/null 2>&1 ; then
        echo -e "${GREEN}✓${NC} Port $1 is in use (service running)"
        return 0
    else
        echo -e "${YELLOW}⚠${NC} Port $1 is not in use (service not running)"
        return 1
    fi
}

# Function to validate JSON
validate_json() {
    if python3 -m json.tool "$1" > /dev/null 2>&1; then
        echo -e "${GREEN}✓${NC} $1 is valid JSON"
        return 0
    else
        echo -e "${RED}✗${NC} $1 has JSON syntax errors"
        ERRORS=$((ERRORS + 1))
        return 1
    fi
}

echo "🔍 Checking System Prerequisites..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
check_command node
check_command npm
check_command curl
check_command python3

NODE_VERSION=$(node -v 2>/dev/null | cut -d'v' -f2 | cut -d'.' -f1)
if [ ! -z "$NODE_VERSION" ] && [ "$NODE_VERSION" -ge 18 ]; then
    echo -e "${GREEN}✓${NC} Node.js version is $NODE_VERSION (requirement: 18+)"
else
    echo -e "${RED}✗${NC} Node.js version is $NODE_VERSION (requirement: 18+)"
    ERRORS=$((ERRORS + 1))
fi

echo ""
echo "📁 Checking File Structure..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ -d "backend-server" ]; then
    echo -e "${GREEN}✓${NC} backend-server directory exists"
else
    echo -e "${RED}✗${NC} backend-server directory missing"
    ERRORS=$((ERRORS + 1))
fi

if [ -d "web-platform" ]; then
    echo -e "${GREEN}✓${NC} web-platform directory exists"
else
    echo -e "${RED}✗${NC} web-platform directory missing"
    ERRORS=$((ERRORS + 1))
fi

echo ""
echo "📋 Checking Configuration Files..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ -f "backend-server/.env" ]; then
    echo -e "${GREEN}✓${NC} backend-server/.env exists"
    
    # Check for placeholder values
    if grep -q "REPLACE_WITH_YOUR" backend-server/.env; then
        echo -e "${RED}✗${NC} .env contains placeholder values - you need to edit it!"
        ERRORS=$((ERRORS + 1))
    else
        echo -e "${GREEN}✓${NC} .env appears to be configured"
    fi
    
    # Check for required variables
    if grep -q "ANTHROPIC_API_KEY=" backend-server/.env; then
        echo -e "${GREEN}✓${NC} ANTHROPIC_API_KEY is set"
    else
        echo -e "${RED}✗${NC} ANTHROPIC_API_KEY is missing"
        ERRORS=$((ERRORS + 1))
    fi
    
    if grep -q "JIRA_BASE_URL=" backend-server/.env; then
        echo -e "${GREEN}✓${NC} JIRA_BASE_URL is set"
    else
        echo -e "${RED}✗${NC} JIRA_BASE_URL is missing"
        ERRORS=$((ERRORS + 1))
    fi
else
    echo -e "${RED}✗${NC} backend-server/.env is missing"
    echo "  → Run: cd backend-server && cp .env.example .env"
    ERRORS=$((ERRORS + 1))
fi

echo ""
echo "🔧 Validating package.json files..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

[ -f "backend-server/package.json" ] && validate_json "backend-server/package.json"
[ -f "web-platform/package.json" ] && validate_json "web-platform/package.json"
[ -f "thick-client/package.json" ] && validate_json "thick-client/package.json"

echo ""
echo "📦 Checking node_modules..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ -d "backend-server/node_modules" ]; then
    echo -e "${GREEN}✓${NC} backend-server dependencies installed"
else
    echo -e "${YELLOW}⚠${NC} backend-server dependencies NOT installed"
    echo "  → Run: cd backend-server && npm install"
fi

if [ -d "web-platform/node_modules" ]; then
    echo -e "${GREEN}✓${NC} web-platform dependencies installed"
else
    echo -e "${YELLOW}⚠${NC} web-platform dependencies NOT installed"
    echo "  → Run: cd web-platform && npm install"
fi

echo ""
echo "🌐 Checking Required Files..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ -f "web-platform/src/App.jsx" ]; then
    echo -e "${GREEN}✓${NC} web-platform/src/App.jsx exists"
else
    echo -e "${RED}✗${NC} web-platform/src/App.jsx is missing"
    ERRORS=$((ERRORS + 1))
fi

if [ -f "web-platform/src/index.js" ]; then
    echo -e "${GREEN}✓${NC} web-platform/src/index.js exists"
else
    echo -e "${YELLOW}⚠${NC} web-platform/src/index.js is missing (will be created)"
fi

if [ -f "web-platform/public/index.html" ]; then
    echo -e "${GREEN}✓${NC} web-platform/public/index.html exists"
else
    echo -e "${YELLOW}⚠${NC} web-platform/public/index.html is missing (will be created)"
fi

echo ""
echo "🔌 Checking Ports..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

check_port 3001  # Backend
check_port 3000  # Web platform

echo ""
echo "🧪 Testing API Endpoints..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if curl -s http://localhost:3001/api/health > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} Backend health endpoint is responding"
    curl -s http://localhost:3001/api/health | python3 -m json.tool 2>/dev/null || true
else
    echo -e "${YELLOW}⚠${NC} Backend health endpoint is not responding"
    echo "  → Backend may not be running"
    echo "  → Start with: cd backend-server && npm start"
fi

echo ""
echo "╔════════════════════════════════════════════════╗"
echo "║              Diagnostic Summary                ║"
echo "╚════════════════════════════════════════════════╝"
echo ""

if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}✓ All checks passed!${NC}"
    echo ""
    echo "Your system appears to be configured correctly."
    echo ""
    echo "To start the application:"
    echo "  1. cd backend-server && npm start"
    echo "  2. (In new terminal) cd web-platform && npm start"
else
    echo -e "${RED}✗ Found $ERRORS error(s)${NC}"
    echo ""
    echo "Please fix the errors above before starting the application."
fi

echo ""
echo "🔧 Quick Fixes:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Missing .env file:"
echo "  cd backend-server && cp .env.example .env && nano .env"
echo ""
echo "Missing dependencies:"
echo "  cd backend-server && npm install"
echo "  cd web-platform && npm install"
echo ""
echo "Missing index.js:"
echo "  cd web-platform"
echo "  cat > src/index.js << 'EOF'"
echo "  import React from 'react';"
echo "  import ReactDOM from 'react-dom/client';"
echo "  import App from './App';"
echo "  const root = ReactDOM.createRoot(document.getElementById('root'));"
echo "  root.render(<React.StrictMode><App /></React.StrictMode>);"
echo "  EOF"
echo ""
echo "Missing index.html:"
echo "  cd web-platform && mkdir -p public"
echo "  # Then copy the index.html content from QUICK_START.md"
echo ""
echo "Port already in use:"
echo "  lsof -ti:3001 | xargs kill -9"
echo ""
echo "Invalid package.json:"
echo "  # Copy the correct package.json from QUICK_START.md"
echo ""

exit $ERRORS
