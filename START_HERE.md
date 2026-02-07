# 🤖 ServiceDesk AI - Complete AI-Powered Service Desk Platform

> **Production-ready AI service desk with web platform, desktop client, and full Atlassian integration**

[![Node.js](https://img.shields.io/badge/Node.js-18+-green.svg)](https://nodejs.org/)
[![React](https://img.shields.io/badge/React-18-blue.svg)](https://reactjs.org/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## 📦 What's Included

This is a **complete, deployable solution** ready for production use:

### ✅ **Three Applications**
1. **Web Platform** - React-based dashboard with voice capabilities
2. **Desktop Client** - Electron thick client for Windows/Mac/Linux  
3. **Backend Server** - Node.js API with AI and Atlassian integration

### ✅ **7-Frame Intelligent Response System**
- 🚨 Incident Management
- 🔄 Change Management
- 🔍 Problem Management
- 🎯 Service Management
- 📊 Project Management
- 📚 Knowledge Management
- 💬 General Queries

### ✅ **AI & Integrations**
- Claude 4.5 Sonnet for natural language understanding
- JIRA integration (incidents, changes, problems, service requests)
- Confluence knowledge base integration
- Voice assistant with wake word detection

### ✅ **Production Ready**
- Docker deployment
- PM2 process management
- Comprehensive test suite
- Health monitoring
- Error handling
- API documentation

---

## 🚀 Quick Start (Choose One)

### Option 1: Automated Setup (Recommended)

```bash
chmod +x setup.sh
./setup.sh
```

The script will guide you through entering API credentials and install everything automatically.

### Option 2: Manual Setup (5 minutes)

**See [QUICK_START.md](QUICK_START.md) for detailed step-by-step instructions.**

Quick version:

```bash
# 1. Setup Backend
cd backend-server
npm install
cp .env.example .env
# Edit .env with your API keys
npm start  # Runs on :3001

# 2. Setup Web Platform (new terminal)
cd web-platform
npm install
# Create required files (see QUICK_START.md)
npm start  # Runs on :3000
```

### Option 3: Docker (Production)

```bash
# Configure backend-server/.env first
docker-compose up -d
```

---

## 📚 Documentation Files

| File | Purpose |
|------|---------|
| **[QUICK_START.md](QUICK_START.md)** | ⭐ Start here! Step-by-step setup guide |
| **[INSTALLATION_GUIDE.md](INSTALLATION_GUIDE.md)** | Detailed installation instructions |
| **[API_DOCUMENTATION.md](API_DOCUMENTATION.md)** | Complete API reference |
| **[DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md)** | Production deployment guide |
| **[PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)** | Quick reference & overview |
| **[ARCHITECTURE.mermaid](ARCHITECTURE.mermaid)** | System architecture diagram |

---

## 🔑 Required API Keys

You'll need these before starting:

### 1. Anthropic Claude API
- **Get it:** https://console.anthropic.com/
- **Format:** `sk-ant-xxxxx`
- **Free tier:** Available for testing

### 2. Atlassian API Token
- **Get it:** https://id.atlassian.com/manage-profile/security/api-tokens
- **Works for:** Both JIRA and Confluence
- **Free tier:** Available with Atlassian account

### 3. Your JIRA URL
- **Format:** `https://your-company.atlassian.net`
- **Find it:** In your JIRA browser address bar

---

## 🧪 Verify Installation

After setup, run these tests:

```bash
# Test 1: Backend is running
curl http://localhost:3001/api/health
# Should return: {"status":"healthy"...}

# Test 2: Can query the API
curl -X POST http://localhost:3001/api/query \
  -H "Content-Type: application/json" \
  -d '{"query":"test","frames":["general"]}'

# Test 3: Web platform is accessible
# Open browser to: http://localhost:3000
```

---

## 🐛 Troubleshooting

### Run the Diagnostic Tool

```bash
chmod +x diagnose.sh
./diagnose.sh
```

This will check your setup and identify any issues.

### Common Issues

**❌ "Port 3001 already in use"**
```bash
lsof -ti:3001 | xargs kill -9
```

**❌ "Cannot find module 'react-scripts'"**
```bash
cd web-platform && npm install
```

**❌ "JIRA connection failed"**
- Verify your API token at: https://id.atlassian.com/manage-profile/security/api-tokens
- Check JIRA_BASE_URL has no trailing slash
- Ensure email matches token owner

**❌ "Claude API error 401"**
- Verify API key starts with `sk-ant-`
- Check for extra whitespace in .env
- Get new key: https://console.anthropic.com/

**❌ "npm ERR! JSON.parse"**
- See QUICK_START.md for corrected package.json files

**See [QUICK_START.md](QUICK_START.md) for more solutions**

---

## 💡 Usage Examples

### Web Platform Queries

```
"Show me critical incidents in production"
"What changes are scheduled this week?"
"How do I reset a user password?"
"List problems related to database performance"
"Show sprint backlog for Project Phoenix"
"Find API integration documentation"
```

### Voice Commands

```
"Hey ServiceDesk, show open incidents"
"Create a high-priority incident ticket"  
"What's the status of INC-123?"
"Find documentation about VPN setup"
"Stop listening" (deactivates voice)
```

### Desktop Shortcuts

- `Ctrl/Cmd + Shift + S` - Quick search
- `Ctrl/Cmd + Shift + V` - Toggle voice
- Right-click tray icon - Quick actions

---

## 📁 Project Structure

```
servicedesk-ai/
├── 📄 Documentation
│   ├── QUICK_START.md          ← Start here!
│   ├── INSTALLATION_GUIDE.md
│   ├── API_DOCUMENTATION.md
│   ├── DEPLOYMENT_GUIDE.md
│   └── PROJECT_SUMMARY.md
│
├── 🔧 Setup Tools
│   ├── setup.sh                ← Automated setup
│   ├── diagnose.sh             ← Diagnostic tool
│   ├── docker-compose.yml
│   └── ecosystem.config.js     ← PM2 config
│
├── 🖥️ Backend Server
│   ├── server.js
│   ├── server.test.js
│   ├── package.json
│   └── .env.example
│
├── 🌐 Web Platform
│   ├── src/
│   │   ├── App.jsx
│   │   ├── App.css
│   │   ├── VoiceAssistant.js
│   │   └── index.js
│   ├── package.json
│   └── Dockerfile
│
└── 💻 Desktop Client
    ├── main.js
    ├── preload.js
    └── package.json
```

---

## 🔐 Security Notes

**Before production deployment:**

- ✅ Never commit `.env` files
- ✅ Enable HTTPS/TLS
- ✅ Configure firewall rules
- ✅ Implement authentication
- ✅ Enable rate limiting
- ✅ Regular API key rotation
- ✅ Use secrets manager
- ✅ Configure CORS properly

**See [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) for details**

---

## 📊 Performance

**Expected Performance:**
- Query processing: < 3 seconds
- Health check: < 50ms
- Concurrent requests: 100+ req/s
- Memory usage: < 500MB per instance
- CPU usage: < 30% average

---

## 🎯 Technology Stack

**Frontend:**
- React 18
- Lucide React (icons)
- Web Speech API (voice)
- Custom CSS animations

**Backend:**
- Node.js 18+
- Express
- Axios
- WebSocket

**Desktop:**
- Electron
- Secure IPC

**AI & Integration:**
- Claude 4.5 Sonnet
- JIRA REST API
- Confluence REST API

**DevOps:**
- Docker
- PM2
- Nginx

---

## 🗺️ Roadmap

### ✅ Phase 1 (Complete)
- Web platform with voice
- Backend with Claude integration
- Desktop thick client
- JIRA/Confluence integration
- 7-frame response system

### 🎯 Phase 2 (Planned)
- Mobile apps (iOS/Android)
- Advanced analytics dashboard
- Slack/Teams integration
- Custom workflow automation
- Multi-language support

### 🚀 Phase 3 (Future)
- ML-based ticket categorization
- Predictive incident detection
- Advanced reporting
- SSO/SAML authentication
- Kubernetes deployment

---

## 🤝 Contributing

Contributions welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

---

## 📄 License

MIT License - See LICENSE file for details

---

## 🆘 Support

Need help?

- 📖 **Documentation:** Check the docs above
- 🐛 **Issues:** GitHub Issues
- 💬 **Discussions:** GitHub Discussions
- 📧 **Email:** support@your-domain.com

---

## 🙏 Acknowledgments

- **Anthropic** for Claude API
- **Atlassian** for JIRA and Confluence
- **Open source community**
- **All contributors**

---

## ⚡ Quick Commands

```bash
# Automated setup
./setup.sh

# Diagnose issues
./diagnose.sh

# Start backend
cd backend-server && npm start

# Start web platform
cd web-platform && npm start

# Run tests
cd backend-server && npm test

# Docker deployment
docker-compose up -d

# PM2 deployment
pm2 start ecosystem.config.js --env production

# Health check
curl http://localhost:3001/api/health
```

---

<div align="center">

**Built with ❤️ using Claude AI**

[Documentation](QUICK_START.md) • [API Reference](API_DOCUMENTATION.md) • [Report Bug](issues) • [Request Feature](issues)

</div>
