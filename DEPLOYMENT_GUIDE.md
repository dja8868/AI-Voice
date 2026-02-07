# ServiceDesk AI - Quick Start Deployment Guide

## 🚀 5-Minute Quick Start

### Prerequisites Check
```bash
node --version  # Should be 18+
npm --version   # Should be 9+
```

### 1. Clone Files
All necessary files are in the project structure:
```
servicedesk-ai/
├── web-platform/
│   ├── src/
│   │   ├── App.jsx
│   │   ├── App.css
│   │   ├── VoiceAssistant.js
│   │   └── index.js
│   ├── public/
│   ├── package.json
│   ├── Dockerfile
│   └── nginx.conf
├── backend-server/
│   ├── server.js
│   ├── package.json
│   ├── .env.example
│   └── Dockerfile
├── thick-client/
│   ├── main.js
│   ├── preload.js
│   └── package.json
├── docker-compose.yml
└── README.md
```

### 2. Backend Setup (5 minutes)

```bash
cd backend-server
npm install
cp .env.example .env

# Edit .env file with your credentials
nano .env  # or use any text editor
```

Required environment variables:
```env
ANTHROPIC_API_KEY=sk-ant-xxxxx
JIRA_BASE_URL=https://yourcompany.atlassian.net
JIRA_EMAIL=you@company.com
JIRA_API_TOKEN=your_jira_token
CONFLUENCE_BASE_URL=https://yourcompany.atlassian.net/wiki
CONFLUENCE_EMAIL=you@company.com
CONFLUENCE_API_TOKEN=your_confluence_token
JIRA_PROJECT_KEY=SD
```

Start backend:
```bash
npm start
# Server runs on http://localhost:3001
```

### 3. Web Platform Setup (3 minutes)

```bash
cd ../web-platform
npm install

# Create public/index.html
mkdir -p public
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

npm start
# Web app runs on http://localhost:3000
```

### 4. Desktop Client Setup (Optional, 5 minutes)

```bash
cd ../thick-client
npm install

# Build web platform first
cd ../web-platform
npm run build
cp -r build ../thick-client/

# Create placeholder icons
cd ../thick-client
mkdir -p assets
# Add icon.png (512x512), icon.ico, icon.icns
# For development, you can use any PNG image

npm run dev
```

## 🔑 Getting API Credentials

### Anthropic Claude API
1. Visit: https://console.anthropic.com/
2. Create account or sign in
3. Go to API Keys
4. Create new key
5. Copy to `.env` as `ANTHROPIC_API_KEY`

### Atlassian API Tokens

#### JIRA/Confluence Token:
1. Visit: https://id.atlassian.com/manage-profile/security/api-tokens
2. Click "Create API token"
3. Name: "ServiceDesk AI"
4. Copy token
5. Add to `.env` as `JIRA_API_TOKEN` and `CONFLUENCE_API_TOKEN`

#### Finding Your URLs:
- JIRA: `https://[your-domain].atlassian.net`
- Confluence: `https://[your-domain].atlassian.net/wiki`

## 🧪 Testing the Installation

### 1. Test Backend Health
```bash
curl http://localhost:3001/api/health
```

Expected response:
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

### 2. Test Web Platform
Open browser: http://localhost:3000

Try example queries:
- "Show me open incidents"
- "What changes are scheduled?"
- "How do I reset passwords?"

### 3. Test Voice Assistant
1. Click microphone icon
2. Allow microphone permissions
3. Speak: "Show me critical incidents"

## 🐳 Docker Deployment (Production)

### Single Command Deployment
```bash
# From project root
docker-compose up -d
```

This starts:
- Backend on port 3001
- Web platform on port 80

### Manual Docker Build
```bash
# Backend
cd backend-server
docker build -t servicedesk-ai-backend .
docker run -d -p 3001:3001 --env-file .env servicedesk-ai-backend

# Web
cd ../web-platform
docker build -t servicedesk-ai-web .
docker run -d -p 80:80 servicedesk-ai-web
```

## 🔧 Common Issues & Solutions

### Issue: Backend can't connect to JIRA
**Solution:**
- Verify JIRA_BASE_URL is correct (no trailing slash)
- Check API token is valid
- Ensure email matches token owner
- Test connection: `curl -u email:token https://your-domain.atlassian.net/rest/api/3/myself`

### Issue: Claude API errors
**Solution:**
- Verify API key is correct (starts with `sk-ant-`)
- Check API key has credits
- Ensure no extra spaces in .env file

### Issue: Voice not working
**Solution:**
- Use Chrome or Edge browser
- Allow microphone permissions
- Check browser console for errors
- Ensure HTTPS in production (required for microphone access)

### Issue: CORS errors
**Solution:**
- Ensure backend ALLOWED_ORIGINS includes frontend URL
- Check both servers are running
- Verify proxy configuration in web platform

## 📊 Monitoring & Logs

### Backend Logs
```bash
# Development
cd backend-server
npm run dev  # Shows all logs

# Production with PM2
pm2 logs servicedesk-ai-backend

# Docker
docker logs servicedesk-ai-backend -f
```

### Health Monitoring
```bash
# Simple check
watch -n 30 'curl -s http://localhost:3001/api/health | jq'

# Or setup monitoring (Prometheus/Grafana)
```

## 🔒 Security Checklist

Before production deployment:

- [ ] Change all default passwords
- [ ] Use environment variables (never commit .env)
- [ ] Enable HTTPS/SSL
- [ ] Configure firewall rules
- [ ] Set up authentication (add JWT/OAuth)
- [ ] Enable rate limiting
- [ ] Regular API token rotation
- [ ] Implement audit logging
- [ ] Set up backup strategy
- [ ] Configure CORS properly
- [ ] Use secrets manager (AWS Secrets, Vault)

## 🎯 Performance Optimization

### Backend Optimization
```javascript
// Add to server.js
const NodeCache = require('node-cache');
const cache = new NodeCache({ stdTTL: 300 }); // 5 min cache

// Cache JIRA responses
app.use((req, res, next) => {
  const key = req.originalUrl;
  const cached = cache.get(key);
  if (cached) {
    return res.json(cached);
  }
  next();
});
```

### Web Platform Optimization
- Enable gzip compression (already in nginx.conf)
- Use CDN for static assets
- Implement code splitting
- Lazy load components
- Optimize images

## 📈 Scaling

### Horizontal Scaling
```yaml
# docker-compose.yml
services:
  backend:
    deploy:
      replicas: 3
    # Add load balancer
```

### Database Integration (Optional)
```bash
# Add PostgreSQL for caching/analytics
docker run -d \
  -e POSTGRES_PASSWORD=yourpassword \
  -e POSTGRES_DB=servicedesk \
  -p 5432:5432 \
  postgres:15
```

## 🆘 Support Resources

- Documentation: README.md
- API Health: http://localhost:3001/api/health
- Logs Location: 
  - Backend: `backend-server/logs/`
  - PM2: `~/.pm2/logs/`
  - Docker: `docker logs <container>`

## 🎓 Training Users

### For End Users:
1. How to use search
2. Voice commands
3. Understanding frames
4. Following JIRA links

### For Admins:
1. Managing environment variables
2. Monitoring health
3. Reading logs
4. Updating credentials
5. Backup/restore procedures

## 🔄 Updates & Maintenance

### Updating Dependencies
```bash
# Check for updates
npm outdated

# Update packages
npm update

# Major version updates
npm install package@latest
```

### Updating Claude Model
Edit `backend-server/server.js`:
```javascript
model: 'claude-sonnet-4-20250514' // Update to latest
```

### Database Migrations
If you add database:
```bash
npm run migrate:up
```

---

**Need Help?** Check the main README.md for detailed documentation.
