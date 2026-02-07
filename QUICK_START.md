# 🚀 ServiceDesk AI - Foolproof Quick Start Guide

## ⚡ 5-Minute Setup (Recommended for First-Time Users)

### Step 1: Prerequisites Check

```bash
# Check Node.js version (must be 18+)
node --version

# Check npm version
npm --version

# If you don't have Node.js 18+, download from:
# https://nodejs.org/
```

### Step 2: Get Your API Keys Ready

Before starting, have these ready:

1. **Anthropic Claude API Key**
   - Go to: https://console.anthropic.com/
   - Sign up → Settings → API Keys → Create Key
   - Copy the key (starts with `sk-ant-`)

2. **Atlassian API Token**
   - Go to: https://id.atlassian.com/manage-profile/security/api-tokens
   - Create API Token → Name it "ServiceDesk AI"
   - Copy the token

3. **Your JIRA URL**
   - Format: `https://YOUR-COMPANY.atlassian.net`
   - No trailing slash!

### Step 3: Setup Backend

```bash
cd backend-server

# Install dependencies
npm install

# Create .env file
cat > .env << 'EOF'
PORT=3001
NODE_ENV=development
ANTHROPIC_API_KEY=REPLACE_WITH_YOUR_KEY
JIRA_BASE_URL=https://YOUR-COMPANY.atlassian.net
JIRA_EMAIL=your.email@company.com
JIRA_API_TOKEN=REPLACE_WITH_YOUR_TOKEN
JIRA_PROJECT_KEY=SD
CONFLUENCE_BASE_URL=https://YOUR-COMPANY.atlassian.net/wiki
CONFLUENCE_EMAIL=your.email@company.com
CONFLUENCE_API_TOKEN=REPLACE_WITH_YOUR_TOKEN
ALLOWED_ORIGINS=http://localhost:3000,http://localhost:3001
RATE_LIMIT_WINDOW_MS=900000
RATE_LIMIT_MAX_REQUESTS=100
LOG_LEVEL=info
EOF

# Now edit the .env file and replace the placeholder values
nano .env  # or use: vim .env, code .env, etc.

# IMPORTANT: Replace ALL the REPLACE_WITH_YOUR_ values!

# Start the backend
npm start
```

**Open a new terminal** and verify it's working:
```bash
curl http://localhost:3001/api/health
# Should show: {"status":"healthy",...}
```

### Step 4: Setup Web Platform

```bash
# In a NEW terminal window
cd web-platform

# Install dependencies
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

# Create src/index.js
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

# Start the web platform
npm start
```

**Your browser should automatically open to http://localhost:3000**

If not, manually open: http://localhost:3000

### Step 5: Test It!

1. **In the web interface:**
   - Type: "Show me open incidents"
   - Click the search button (or press Enter)
   - You should see response frames appear!

2. **Test voice (optional):**
   - Click the microphone icon 🎤
   - Allow microphone permissions
   - Say: "Show me critical incidents"

---

## ❌ Common Errors & Fixes

### Error: "Port 3001 already in use"

```bash
# Find what's using the port
lsof -ti:3001

# Kill it
lsof -ti:3001 | xargs kill -9

# Or use a different port - edit backend-server/.env:
PORT=3002
```

### Error: "Cannot find module 'react-scripts'"

```bash
cd web-platform
rm -rf node_modules package-lock.json
npm install
```

### Error: "Module not found: Can't resolve './App'"

The files are already there! Just make sure you're in the right directory:
```bash
cd web-platform
ls src/
# Should show: App.css  App.jsx  index.js  VoiceAssistant.js
```

### Error: "Failed to connect to JIRA"

```bash
# Test your JIRA credentials manually:
curl -u "YOUR_EMAIL:YOUR_API_TOKEN" \
  https://YOUR-COMPANY.atlassian.net/rest/api/3/myself

# If this fails, your credentials are wrong
# Get a new API token from:
# https://id.atlassian.com/manage-profile/security/api-tokens
```

### Error: "Claude API error 401"

Your API key is wrong. Check:
1. Does it start with `sk-ant-`?
2. Is there extra whitespace in .env?
3. Did you copy the full key?

Get a new one: https://console.anthropic.com/

### Error: "npm ERR! JSON.parse"

Your package.json is corrupted. Replace it:

```bash
# For web-platform
cd web-platform
cat > package.json << 'EOF'
{
  "name": "servicedesk-ai-web",
  "version": "1.0.0",
  "private": true,
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "lucide-react": "^0.263.1",
    "axios": "^1.6.0",
    "react-scripts": "5.0.1"
  },
  "scripts": {
    "start": "react-scripts start",
    "build": "react-scripts build",
    "test": "react-scripts test"
  }
}
EOF

npm install
```

---

## 🧪 Verification Checklist

Run these commands to verify everything:

```bash
# ✓ Backend is running
curl http://localhost:3001/api/health

# ✓ Web platform is accessible
curl http://localhost:3000

# ✓ Can query the API
curl -X POST http://localhost:3001/api/query \
  -H "Content-Type: application/json" \
  -d '{"query":"test","frames":["general"]}'
```

All three should succeed!

---

## 🎯 What to Do Next

Once everything is running:

1. **Try example queries:**
   - "Show me critical incidents in production"
   - "What changes are scheduled this week?"
   - "How do I reset a password?"
   - "Find documentation about VPN setup"

2. **Create a test ticket:**
   - The system can create JIRA tickets through the API
   - See API_DOCUMENTATION.md for details

3. **Customize the interface:**
   - Edit `web-platform/src/App.css` to change colors
   - Edit `web-platform/src/App.jsx` to modify behavior

4. **Set up for production:**
   - Follow DEPLOYMENT_GUIDE.md
   - Use Docker or PM2
   - Enable HTTPS

---

## 🆘 Still Having Issues?

### Check the logs:

**Backend logs:**
```bash
cd backend-server
npm start
# Watch the console output
```

**Browser console:**
```
1. Open http://localhost:3000
2. Press F12 (Developer Tools)
3. Click "Console" tab
4. Look for errors (red text)
```

### Test individual components:

**Test 1: Node.js works**
```bash
node -e "console.log('Node.js works!')"
```

**Test 2: npm works**
```bash
npm --version
```

**Test 3: Backend can start**
```bash
cd backend-server
node server.js
```

**Test 4: React works**
```bash
cd web-platform
npx create-react-app --version
```

---

## 📁 Directory Structure (for reference)

```
servicedesk-ai/
├── backend-server/          ← Start here first
│   ├── .env                ← Create this with your API keys
│   ├── server.js
│   └── package.json
│
├── web-platform/            ← Start this second
│   ├── public/
│   │   └── index.html      ← Create this
│   ├── src/
│   │   ├── App.jsx         ← Already exists
│   │   ├── App.css         ← Already exists
│   │   ├── index.js        ← Create this
│   │   └── VoiceAssistant.js
│   └── package.json
│
└── thick-client/            ← Optional (desktop app)
    ├── main.js
    └── package.json
```

---

## 🚀 Quick Commands Reference

```bash
# Start backend (terminal 1)
cd backend-server && npm start

# Start web (terminal 2)
cd web-platform && npm start

# Check if backend is running
curl http://localhost:3001/api/health

# View backend in browser
open http://localhost:3001/api/health

# View web platform
open http://localhost:3000

# Stop everything
# Press Ctrl+C in each terminal
```

---

## ✅ Success Indicators

You'll know it's working when:

1. ✅ Backend terminal shows: "🚀 Service Desk AI Backend running on port 3001"
2. ✅ Web terminal shows: "webpack compiled successfully"
3. ✅ Browser opens to http://localhost:3000 automatically
4. ✅ You see the ServiceDesk AI interface with search bar
5. ✅ Searching returns response frames

---

**Need more help?** Check these files:
- README.md - Full overview
- INSTALLATION_GUIDE.md - Detailed setup
- API_DOCUMENTATION.md - API reference
- TROUBLESHOOTING section in README.md

**Your platform is ready to use!** 🎉
