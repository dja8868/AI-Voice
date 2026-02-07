# ServiceDesk AI - Autonomous Voice-Assisted Service Desk Platform

A complete AI-powered service desk solution with web platform and desktop thick client, integrated with Atlassian JIRA and Confluence.

## 🚀 Features

### Core Capabilities
- **7-Frame Response System**: Intelligent query analysis delivering responses across:
  - Incident Management
  - Change Management
  - Problem Management
  - Service Management
  - Project Management
  - Knowledge Management
  - General Responses

- **AI-Powered Intelligence**: Claude 4.5 Sonnet integration for natural language understanding
- **Voice Assistant**: Autonomous voice-activated service desk support
- **Atlassian Integration**: Real-time JIRA and Confluence connectivity
- **Multi-Platform**: Web application and desktop thick client

### Platform Components

1. **Web Platform**: React-based dashboard with search and voice capabilities
2. **Desktop Client**: Electron-based thick client with system tray integration
3. **Backend Server**: Node.js API with Claude and Atlassian integrations

## 📋 Prerequisites

- Node.js 18+ and npm
- Anthropic API key
- Atlassian account with JIRA and Confluence access
- API tokens for JIRA and Confluence

## 🛠️ Installation

### 1. Clone and Setup

```bash
# Create project structure
mkdir servicedesk-ai && cd servicedesk-ai

# The project has three main components:
# - web-platform/
# - backend-server/
# - thick-client/
```

### 2. Backend Server Setup

```bash
cd backend-server

# Install dependencies
npm install

# Configure environment
cp .env.example .env

# Edit .env with your credentials:
# - ANTHROPIC_API_KEY
# - JIRA_BASE_URL, JIRA_EMAIL, JIRA_API_TOKEN
# - CONFLUENCE_BASE_URL, CONFLUENCE_EMAIL, CONFLUENCE_API_TOKEN

# Start the server
npm run dev
```

The backend server will run on http://localhost:3001

### 3. Web Platform Setup

```bash
cd ../web-platform

# Install dependencies
npm install

# Create index.html entry point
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

# Start the development server
npm start
```

The web platform will run on http://localhost:3000

### 4. Desktop Client Setup

```bash
cd ../thick-client

# Install dependencies
npm install

# Create assets directory and placeholder icons
mkdir -p assets
# Add your icon files: icon.png, icon.ico, icon.icns, tray-icon.png, tray-icon-active.png

# For development (make sure web platform is built first)
cd ../web-platform
npm run build
cp -r build ../thick-client/

# Back to thick client
cd ../thick-client
npm run dev
```

## 🔧 Configuration

### Getting Atlassian Credentials

#### JIRA API Token
1. Go to https://id.atlassian.com/manage-profile/security/api-tokens
2. Click "Create API token"
3. Name it "ServiceDesk AI"
4. Copy the token to your .env file

#### Confluence API Token
1. Use the same process as JIRA (tokens work across Atlassian products)
2. Ensure your account has appropriate permissions

### Issue Types Setup in JIRA

Create the following issue types in your JIRA project:
- Incident
- Change
- Problem
- Service Request

Or modify the backend code to match your existing issue types.

## 🚀 Deployment

### Backend Server

#### Using PM2 (Recommended)
```bash
npm install -g pm2

cd backend-server
pm2 start server.js --name servicedesk-ai-backend
pm2 save
pm2 startup
```

#### Using Docker
```bash
cd backend-server
docker build -t servicedesk-ai-backend .
docker run -d -p 3001:3001 --env-file .env servicedesk-ai-backend
```

### Web Platform

#### Build for Production
```bash
cd web-platform
npm run build

# Deploy the build/ directory to your web server
# Or use services like Vercel, Netlify, or AWS S3
```

#### Using Nginx
```nginx
server {
    listen 80;
    server_name your-domain.com;
    
    root /path/to/web-platform/build;
    index index.html;
    
    location / {
        try_files $uri $uri/ /index.html;
    }
    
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

### Desktop Client

#### Build Installers
```bash
cd thick-client

# Windows
npm run build:win

# macOS
npm run build:mac

# Linux
npm run build:linux

# All platforms
npm run build
```

Installers will be in the `dist/` directory.

## 📖 Usage

### Web Platform

1. **Search Query**: Type your question in the search bar
2. **Voice Input**: Click the microphone icon to activate voice input
3. **View Results**: See responses organized by category in up to 7 frames
4. **Access Links**: Click on JIRA or Confluence links for detailed information

### Desktop Client

#### Keyboard Shortcuts
- `Ctrl/Cmd + Shift + S`: Show quick search
- `Ctrl/Cmd + Shift + V`: Toggle voice assistant

#### System Tray
- Right-click the tray icon for quick actions
- Voice assistant runs in background
- Minimize to tray for unobtrusive operation

## 🔍 Example Queries

```
"Show me critical incidents in production"
"What changes are scheduled for this week?"
"How do I reset a user password?"
"List all problems related to database performance"
"Show me the sprint backlog for Project X"
"Find documentation about API integration"
```

## 🏗️ Architecture

```
┌─────────────────┐
│   Web Platform  │ ← React + Voice API
└────────┬────────┘
         │
         │ HTTP/WebSocket
         │
┌────────▼────────┐
│ Backend Server  │ ← Express + Node.js
└────────┬────────┘
         │
    ┌────┴────┐
    │         │
┌───▼──┐  ┌──▼─────────┐
│Claude│  │ Atlassian  │
│ API  │  │ JIRA/Conf  │
└──────┘  └────────────┘

┌──────────────────┐
│ Desktop Client   │ ← Electron
└────────┬─────────┘
         │
         └──→ Backend Server
```

## 🔐 Security Considerations

1. **API Keys**: Never commit .env files. Use environment variables in production
2. **CORS**: Configure allowed origins appropriately
3. **Rate Limiting**: Implement rate limiting for API endpoints
4. **Authentication**: Add user authentication for production deployments
5. **HTTPS**: Use SSL/TLS certificates in production
6. **Atlassian Tokens**: Rotate API tokens regularly

## 🧪 Testing

```bash
# Backend tests
cd backend-server
npm test

# Web platform tests
cd web-platform
npm test

# Integration tests
npm run test:integration
```

## 🐛 Troubleshooting

### Voice Recognition Not Working
- Ensure browser has microphone permissions
- Chrome/Edge recommended for best Web Speech API support
- Check browser console for errors

### Backend Connection Issues
- Verify backend server is running on port 3001
- Check CORS configuration
- Ensure firewall allows connections

### Atlassian Integration Failures
- Verify API tokens are valid
- Check account permissions
- Ensure correct base URLs

## 📊 Monitoring

### Health Check Endpoint
```bash
curl http://localhost:3001/api/health
```

Response:
```json
{
  "status": "healthy",
  "timestamp": "2026-02-07T...",
  "services": {
    "jira": true,
    "confluence": true,
    "claude": true
  }
}
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## 📄 License

MIT License - see LICENSE file for details

## 🆘 Support

For issues and questions:
- GitHub Issues: [your-repo/issues]
- Email: support@your-domain.com
- Documentation: [your-docs-url]

## 🗺️ Roadmap

- [ ] Multi-language support
- [ ] Advanced analytics dashboard
- [ ] Slack integration
- [ ] Teams integration
- [ ] Mobile applications (iOS/Android)
- [ ] Custom workflow automation
- [ ] Machine learning for ticket categorization
- [ ] Advanced reporting and insights

## 🙏 Acknowledgments

- Anthropic for Claude API
- Atlassian for JIRA and Confluence
- React and Electron communities
