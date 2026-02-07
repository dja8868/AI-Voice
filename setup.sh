#!/bin/bash

# ServiceDesk AI - Automated Setup Script
# This script automates the setup process for development

set -e  # Exit on error

echo "╔════════════════════════════════════════════════╗"
echo "║      ServiceDesk AI - Automated Setup         ║"
echo "╚════════════════════════════════════════════════╝"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check prerequisites
echo "📋 Checking prerequisites..."

command -v node >/dev/null 2>&1 || {
    echo -e "${RED}❌ Node.js is not installed. Please install Node.js 18+ first.${NC}"
    exit 1
}

command -v npm >/dev/null 2>&1 || {
    echo -e "${RED}❌ npm is not installed. Please install npm first.${NC}"
    exit 1
}

NODE_VERSION=$(node -v | cut -d'v' -f2 | cut -d'.' -f1)
if [ "$NODE_VERSION" -lt 18 ]; then
    echo -e "${RED}❌ Node.js version must be 18 or higher. Current: $(node -v)${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Prerequisites check passed${NC}"
echo ""

# Get API credentials
echo "🔑 Configuration Setup"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

read -p "Enter Anthropic API Key: " ANTHROPIC_KEY
read -p "Enter JIRA Base URL (e.g., https://company.atlassian.net): " JIRA_URL
read -p "Enter JIRA Email: " JIRA_EMAIL
read -p "Enter JIRA API Token: " JIRA_TOKEN
read -p "Enter JIRA Project Key (default: SD): " JIRA_PROJECT
JIRA_PROJECT=${JIRA_PROJECT:-SD}

CONFLUENCE_URL="${JIRA_URL}/wiki"
read -p "Enter Confluence Email (default: ${JIRA_EMAIL}): " CONFLUENCE_EMAIL
CONFLUENCE_EMAIL=${CONFLUENCE_EMAIL:-$JIRA_EMAIL}
read -p "Enter Confluence API Token (default: same as JIRA): " CONFLUENCE_TOKEN
CONFLUENCE_TOKEN=${CONFLUENCE_TOKEN:-$JIRA_TOKEN}

echo ""
echo -e "${GREEN}✅ Configuration collected${NC}"
echo ""

# Setup backend
echo "🔧 Setting up Backend Server..."
cd backend-server

npm install

# Create .env file
cat > .env << EOF
# Backend Server Configuration
PORT=3001
NODE_ENV=development

# Anthropic Claude API
ANTHROPIC_API_KEY=${ANTHROPIC_KEY}

# JIRA Configuration
JIRA_BASE_URL=${JIRA_URL}
JIRA_EMAIL=${JIRA_EMAIL}
JIRA_API_TOKEN=${JIRA_TOKEN}
JIRA_PROJECT_KEY=${JIRA_PROJECT}

# Confluence Configuration
CONFLUENCE_BASE_URL=${CONFLUENCE_URL}
CONFLUENCE_EMAIL=${CONFLUENCE_EMAIL}
CONFLUENCE_API_TOKEN=${CONFLUENCE_TOKEN}

# CORS Settings
ALLOWED_ORIGINS=http://localhost:3000,http://localhost:3001

# Rate Limiting
RATE_LIMIT_WINDOW_MS=900000
RATE_LIMIT_MAX_REQUESTS=100

# Logging
LOG_LEVEL=info
EOF

echo -e "${GREEN}✅ Backend setup complete${NC}"
cd ..
echo ""

# Setup web platform
echo "🌐 Setting up Web Platform..."
cd web-platform

npm install

# Create public directory and index.html
mkdir -p public
cat > public/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <meta name="theme-color" content="#0a0e27" />
    <meta name="description" content="AI-Powered Service Desk Platform" />
    <title>ServiceDesk AI</title>
  </head>
  <body>
    <noscript>You need to enable JavaScript to run this app.</noscript>
    <div id="root"></div>
  </body>
</html>
EOF

# Create index.js
cat > src/index.js << 'EOF'
import React from 'react';
import ReactDOM from 'react-dom/client';
import App from './App';

const root = ReactDOM.createRoot(document.getElementById('root'));
root.render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
EOF

echo -e "${GREEN}✅ Web platform setup complete${NC}"
cd ..
echo ""

# Setup desktop client (optional)
read -p "Setup Desktop Client? (y/n): " SETUP_DESKTOP
if [[ $SETUP_DESKTOP == "y" || $SETUP_DESKTOP == "Y" ]]; then
    echo "🖥️  Setting up Desktop Client..."
    cd thick-client
    npm install
    mkdir -p assets
    echo "⚠️  Note: You need to add icon files to thick-client/assets/"
    echo -e "${GREEN}✅ Desktop client setup complete${NC}"
    cd ..
    echo ""
fi

# Create start scripts
echo "📝 Creating start scripts..."

# Start all script
cat > start-all.sh << 'EOF'
#!/bin/bash
echo "Starting ServiceDesk AI..."

# Start backend
cd backend-server
npm start &
BACKEND_PID=$!

# Wait for backend to start
sleep 3

# Start web platform
cd ../web-platform
npm start &
WEB_PID=$!

echo "Backend PID: $BACKEND_PID"
echo "Web PID: $WEB_PID"
echo ""
echo "Services started!"
echo "Backend: http://localhost:3001"
echo "Web Platform: http://localhost:3000"
echo ""
echo "Press Ctrl+C to stop all services"

wait
EOF

chmod +x start-all.sh

# Stop all script
cat > stop-all.sh << 'EOF'
#!/bin/bash
echo "Stopping ServiceDesk AI..."
pkill -f "node.*server.js"
pkill -f "react-scripts start"
echo "All services stopped."
EOF

chmod +x stop-all.sh

echo -e "${GREEN}✅ Start scripts created${NC}"
echo ""

# Test backend connection
echo "🧪 Testing backend configuration..."
cd backend-server
node -e "
const axios = require('axios');
console.log('Testing JIRA connection...');
axios.get('${JIRA_URL}/rest/api/3/myself', {
    headers: {
        'Authorization': 'Basic ' + Buffer.from('${JIRA_EMAIL}:${JIRA_TOKEN}').toString('base64'),
        'Accept': 'application/json'
    }
}).then(res => {
    console.log('✅ JIRA connection successful!');
    console.log('Logged in as:', res.data.displayName);
}).catch(err => {
    console.log('❌ JIRA connection failed:', err.message);
});
" 2>/dev/null || echo "⚠️  Skipping connection test (axios not yet installed)"

cd ..
echo ""

# Print summary
echo "╔════════════════════════════════════════════════╗"
echo "║          🎉 Setup Complete! 🎉                ║"
echo "╚════════════════════════════════════════════════╝"
echo ""
echo "📦 What's been set up:"
echo "  ✅ Backend server (Node.js + Express)"
echo "  ✅ Web platform (React)"
if [[ $SETUP_DESKTOP == "y" || $SETUP_DESKTOP == "Y" ]]; then
    echo "  ✅ Desktop client (Electron)"
fi
echo ""
echo "🚀 To start the application:"
echo "  ./start-all.sh"
echo ""
echo "  Or start services individually:"
echo "  Backend:      cd backend-server && npm start"
echo "  Web Platform: cd web-platform && npm start"
if [[ $SETUP_DESKTOP == "y" || $SETUP_DESKTOP == "Y" ]]; then
    echo "  Desktop:      cd thick-client && npm run dev"
fi
echo ""
echo "🌐 URLs:"
echo "  Backend:      http://localhost:3001"
echo "  Web Platform: http://localhost:3000"
echo "  API Docs:     http://localhost:3001/api/health"
echo ""
echo "📚 Documentation:"
echo "  README.md               - Complete overview"
echo "  DEPLOYMENT_GUIDE.md     - Deployment instructions"
echo "  API_DOCUMENTATION.md    - API reference"
echo "  PROJECT_SUMMARY.md      - Quick reference"
echo ""
echo "🆘 Need help? Check the documentation or run:"
echo "  cd backend-server && npm test"
echo ""
echo -e "${GREEN}Happy coding! 🚀${NC}"
