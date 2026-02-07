# 🚀 ServiceDesk AI - Complete Installation Guide

## Overview

This package contains a **complete, deployable** AI-powered service desk solution with:
- ✅ Web Platform (React)
- ✅ Desktop Client (Electron)
- ✅ Backend Server (Node.js)
- ✅ Claude AI Integration
- ✅ JIRA & Confluence Integration
- ✅ Voice Assistant
- ✅ 7-Frame Response System

---

## 📋 Table of Contents

1. [Quick Start (5 minutes)](#quick-start)
2. [Manual Installation](#manual-installation)
3. [Docker Deployment](#docker-deployment)
4. [Production Deployment](#production-deployment)
5. [Troubleshooting](#troubleshooting)

---

## Quick Start

### Prerequisites
- Node.js 18+ ([Download](https://nodejs.org))
- npm 9+
- API Keys (see below)

### Automated Setup

```bash
# Run the automated setup script
chmod +x setup.sh
./setup.sh

# Follow the prompts to enter your API credentials
# Script will install everything automatically
```

### Get API Keys

**Anthropic Claude:**
1. Visit https://console.anthropic.com/
2. Sign up / Sign in
3. Go to "API Keys"
4. Create new key → Copy it

**Atlassian (JIRA/Confluence):**
1. Visit https://id.atlassian.com/manage-profile/security/api-tokens
2. Click "Create API token"
3. Name: "ServiceDesk AI"
4. Copy the token

**Your JIRA URL:**
- Format: `https://[your-company].atlassian.net`
- Find it in your JIRA browser address bar

---

## Manual Installation

### Step 1: Backend Server

```bash
cd backend-server

# Install dependencies
npm install

# Configure environment
cp .env.example .env

# Edit .env with your credentials
nano .env  # or use your favorite editor
```

**Required `.env` values:**
```env
ANTHROPIC_API_KEY=sk-ant-xxxxx
JIRA_BASE_URL=https://yourcompany.atlassian.net
JIRA_EMAIL=you@company.com
JIRA_API_TOKEN=your_token_here
JIRA_PROJECT_KEY=SD
CONFLUENCE_BASE_URL=https://yourcompany.atlassian.net/wiki
CONFLUENCE_EMAIL=you@company.com
CONFLUENCE_API_TOKEN=your_token_here
```

**Start the backend:**
```bash
npm start
# Runs on http://localhost:3001
```

**Verify it's working:**
```bash
curl http://localhost:3001/api/health
# Should return: {"status":"healthy",...}
```

### Step 2: Web Platform

```bash
cd ../web-platform

# Install dependencies
npm install

# Create required files
mkdir -p public

# Create public/index.html
cat > public/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>ServiceDesk AI</title>
  </head>
  <body>
    <div id="root"></div>
  </body>
</html>
EOF

# Create src/index.js
cat > src/index.js << 'EOF'
import React from 'react';
import ReactDOM from 'react-dom/client';
import App from './App';

const root = ReactDOM.createRoot(document.getElementById('root'));
root.render(<React.StrictMode><App /></React.StrictMode>);
EOF

# Start the web platform
npm start
# Runs on http://localhost:3000
```

**Open browser:**
Navigate to http://localhost:3000

### Step 3: Desktop Client (Optional)

```bash
cd ../thick-client

# Install dependencies
npm install

# Build web platform first
cd ../web-platform
npm run build

# Copy build to thick client
cp -r build ../thick-client/

# Create assets folder
cd ../thick-client
mkdir -p assets

# Add icon files (you'll need to provide these)
# - icon.png (512x512)
# - icon.ico (Windows)
# - icon.icns (macOS)
# - tray-icon.png (16x16 or 32x32)
# - tray-icon-active.png (16x16 or 32x32)

# For development, you can use placeholder images
# Just download any PNG and rename it

# Start desktop app
npm run dev
```

---

## Docker Deployment

### Quick Deploy (All Services)

```bash
# Make sure you've configured backend-server/.env first
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down
```

### Individual Container Deploy

**Backend:**
```bash
cd backend-server
docker build -t servicedesk-ai-backend .
docker run -d \
  -p 3001:3001 \
  --env-file .env \
  --name servicedesk-backend \
  servicedesk-ai-backend
```

**Web Platform:**
```bash
cd web-platform
docker build -t servicedesk-ai-web .
docker run -d \
  -p 80:80 \
  --name servicedesk-web \
  servicedesk-ai-web
```

---

## Production Deployment

### Option 1: PM2 Process Manager

```bash
# Install PM2 globally
npm install -g pm2

# From project root
pm2 start ecosystem.config.js --env production

# Save PM2 configuration
pm2 save

# Setup auto-start on reboot
pm2 startup
# Follow the command it gives you

# Monitor
pm2 monit

# View logs
pm2 logs

# Restart
pm2 restart servicedesk-ai-backend
```

### Option 2: Systemd Service

Create `/etc/systemd/system/servicedesk-ai.service`:
```ini
[Unit]
Description=ServiceDesk AI Backend
After=network.target

[Service]
Type=simple
User=www-data
WorkingDirectory=/var/www/servicedesk-ai/backend-server
ExecStart=/usr/bin/npm start
Restart=on-failure
Environment=NODE_ENV=production

[Install]
WantedBy=multi-user.target
```

Enable and start:
```bash
sudo systemctl enable servicedesk-ai
sudo systemctl start servicedesk-ai
sudo systemctl status servicedesk-ai
```

### Option 3: Nginx Reverse Proxy

Create `/etc/nginx/sites-available/servicedesk-ai`:
```nginx
server {
    listen 80;
    server_name servicedesk.yourcompany.com;

    # Redirect to HTTPS
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name servicedesk.yourcompany.com;

    ssl_certificate /path/to/cert.pem;
    ssl_certificate_key /path/to/key.pem;

    # Web platform
    location / {
        root /var/www/servicedesk-ai/web-platform/build;
        try_files $uri /index.html;
    }

    # Backend API
    location /api {
        proxy_pass http://localhost:3001;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}
```

Enable site:
```bash
sudo ln -s /etc/nginx/sites-available/servicedesk-ai /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

---

## Testing Your Installation

### 1. Backend Health Check
```bash
curl http://localhost:3001/api/health
```

**Expected Response:**
```json
{
  "status": "healthy",
  "services": {
    "jira": true,
    "confluence": true,
    "claude": true
  }
}
```

### 2. Test Query
```bash
curl -X POST http://localhost:3001/api/query \
  -H "Content-Type: application/json" \
  -d '{
    "query": "Show me open incidents",
    "frames": ["incident"]
  }'
```

### 3. Web Platform
1. Open http://localhost:3000
2. Type: "Show me critical incidents"
3. Click search or press Enter
4. You should see response frames appear

### 4. Voice Assistant
1. Click the microphone icon
2. Allow microphone permissions
3. Say: "Show me open incidents"
4. Voice should be transcribed and processed

---

## Troubleshooting

### Backend won't start

**Error: Port 3001 already in use**
```bash
# Find and kill the process
lsof -ti:3001 | xargs kill -9

# Or change the port in .env
PORT=3002
```

**Error: Cannot connect to JIRA**
```bash
# Test JIRA credentials manually
curl -u "your@email.com:your_api_token" \
  https://yourcompany.atlassian.net/rest/api/3/myself

# Should return your user info
```

**Error: Claude API key invalid**
```bash
# Verify your API key
# Should start with: sk-ant-
# Check for extra spaces in .env
```

### Web platform won't start

**Error: Cannot find module**
```bash
cd web-platform
rm -rf node_modules package-lock.json
npm install
```

**Error: src/index.js not found**
```bash
# Create the file (see Step 2 above)
cat > src/index.js << 'EOF'
import React from 'react';
import ReactDOM from 'react-dom/client';
import App from './App';
const root = ReactDOM.createRoot(document.getElementById('root'));
root.render(<React.StrictMode><App /></React.StrictMode>);
EOF
```

### Voice not working

**Issue: Microphone not accessible**
- **Solution**: Use Chrome or Edge browser
- Grant microphone permissions when prompted
- Production requires HTTPS for mic access

**Issue: No speech recognized**
- Check browser console for errors
- Ensure microphone is working (test in other apps)
- Speak clearly near microphone

### Docker issues

**Error: Cannot connect to Docker daemon**
```bash
# Start Docker
sudo systemctl start docker

# Or on macOS
open -a Docker
```

**Error: Port already allocated**
```bash
# Stop conflicting containers
docker ps
docker stop <container_id>
```

---

## File Structure Reference

```
servicedesk-ai/
├── backend-server/
│   ├── server.js              # Main backend server
│   ├── server.test.js         # Test suite
│   ├── package.json
│   ├── .env                   # Your configuration
│   ├── .env.example           # Template
│   └── Dockerfile
│
├── web-platform/
│   ├── src/
│   │   ├── App.jsx            # Main React component
│   │   ├── App.css            # Styles
│   │   ├── VoiceAssistant.js  # Voice module
│   │   └── index.js           # Entry point
│   ├── public/
│   │   └── index.html
│   ├── package.json
│   ├── Dockerfile
│   └── nginx.conf
│
├── thick-client/
│   ├── main.js                # Electron main process
│   ├── preload.js             # IPC bridge
│   ├── package.json
│   └── assets/                # Icons
│
├── setup.sh                   # Automated setup
├── docker-compose.yml         # Multi-container setup
├── ecosystem.config.js        # PM2 configuration
│
└── Documentation/
    ├── README.md              # Overview
    ├── DEPLOYMENT_GUIDE.md    # This file
    ├── API_DOCUMENTATION.md   # API reference
    ├── PROJECT_SUMMARY.md     # Quick reference
    └── ARCHITECTURE.mermaid   # System diagram
```

---

## Next Steps

After installation:

1. **Test the system** with example queries
2. **Configure JIRA issue types** to match your setup
3. **Customize the UI** (colors, branding) in `web-platform/src/App.css`
4. **Set up monitoring** using the health endpoint
5. **Configure backups** for conversation history
6. **Add authentication** for production use
7. **Set up SSL certificates** for HTTPS

---

## Getting Help

- 📖 **Documentation**: Check the other MD files
- 🐛 **Issues**: GitHub Issues
- 💬 **Community**: Slack/Discord
- 📧 **Email**: support@yourcompany.com

---

## Quick Command Reference

```bash
# Start everything (development)
./start-all.sh

# Stop everything
./stop-all.sh

# Run tests
cd backend-server && npm test

# View logs (PM2)
pm2 logs

# View logs (Docker)
docker-compose logs -f

# Rebuild everything
cd backend-server && npm install
cd ../web-platform && npm install && npm run build
cd ../thick-client && npm install

# Health check
curl http://localhost:3001/api/health
```

---

**Installation complete!** 🎉

Your ServiceDesk AI platform is ready to use.

Visit http://localhost:3000 to get started.
