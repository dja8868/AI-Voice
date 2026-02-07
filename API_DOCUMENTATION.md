# ServiceDesk AI - API Documentation

## Base URL
```
Development: http://localhost:3001/api
Production: https://your-domain.com/api
```

## Authentication
Currently uses Atlassian API tokens. Future versions will include JWT authentication.

---

## Endpoints

### Health Check

#### GET `/health`
Check system health and service availability.

**Response:**
```json
{
  "status": "healthy",
  "timestamp": "2026-02-07T10:30:00.000Z",
  "services": {
    "jira": true,
    "confluence": true,
    "claude": true
  }
}
```

**Status Codes:**
- `200 OK`: All services healthy
- `503 Service Unavailable`: One or more services unavailable

---

### Query Processing

#### POST `/query`
Process user query and return frame-specific responses.

**Request Body:**
```json
{
  "query": "Show me critical incidents in production",
  "frames": ["incident", "knowledge"],
  "conversationHistory": [
    {
      "role": "user",
      "content": "Previous query",
      "timestamp": "2026-02-07T10:00:00.000Z"
    }
  ]
}
```

**Parameters:**
- `query` (string, required): User's natural language query
- `frames` (array, required): List of frame types to activate
- `conversationHistory` (array, optional): Previous conversation context

**Frame Types:**
- `incident`: Incident management
- `change`: Change management
- `problem`: Problem management
- `service`: Service management
- `project`: Project management
- `knowledge`: Knowledge base
- `general`: General queries

**Response:**
```json
{
  "success": true,
  "summary": "Query processed successfully",
  "responses": {
    "incident": {
      "content": "Found 3 critical incidents in production...",
      "status": "success",
      "jiraLinks": [
        {
          "key": "INC-123",
          "summary": "Database connection timeout",
          "url": "https://your-domain.atlassian.net/browse/INC-123"
        }
      ],
      "confluenceLinks": [
        {
          "title": "Incident Response Playbook",
          "url": "https://your-domain.atlassian.net/wiki/spaces/IT/pages/123"
        }
      ]
    }
  }
}
```

**Status Codes:**
- `200 OK`: Query processed successfully
- `400 Bad Request`: Invalid request parameters
- `500 Internal Server Error`: Processing error

**Example cURL:**
```bash
curl -X POST http://localhost:3001/api/query \
  -H "Content-Type: application/json" \
  -d '{
    "query": "Show me critical incidents",
    "frames": ["incident"]
  }'
```

---

### Ticket Creation

#### POST `/tickets/create`
Create a new JIRA ticket.

**Request Body:**
```json
{
  "issueType": "Incident",
  "summary": "Database connection timeout in production",
  "description": "Users reporting connection errors to primary database",
  "priority": "High"
}
```

**Parameters:**
- `issueType` (string, required): Type of ticket (Incident, Change, Problem, Service Request)
- `summary` (string, required): Brief description
- `description` (string, required): Detailed description
- `priority` (string, optional): Priority level (Low, Medium, High, Critical) - default: Medium

**Response:**
```json
{
  "success": true,
  "ticket": {
    "key": "INC-456",
    "url": "https://your-domain.atlassian.net/browse/INC-456"
  }
}
```

**Status Codes:**
- `200 OK`: Ticket created successfully
- `400 Bad Request`: Invalid parameters
- `500 Internal Server Error`: Creation failed

**Example cURL:**
```bash
curl -X POST http://localhost:3001/api/tickets/create \
  -H "Content-Type: application/json" \
  -d '{
    "issueType": "Incident",
    "summary": "Database timeout",
    "description": "Connection errors in production",
    "priority": "High"
  }'
```

---

## WebSocket API (Future)

### Connect to Real-time Updates
```javascript
const ws = new WebSocket('ws://localhost:3001/ws');

ws.onmessage = (event) => {
  const data = JSON.parse(event.data);
  console.log('Update received:', data);
};
```

**Message Types:**
- `ticket_created`: New ticket created
- `ticket_updated`: Ticket status changed
- `incident_alert`: New critical incident
- `system_notification`: System-wide notification

---

## Rate Limiting

**Limits:**
- 100 requests per 15 minutes per IP
- 1000 requests per hour per IP

**Headers:**
```
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 95
X-RateLimit-Reset: 1706958000
```

**Response when limited:**
```json
{
  "error": "Rate limit exceeded",
  "retryAfter": 300
}
```

---

## Error Responses

### Standard Error Format
```json
{
  "success": false,
  "error": "Error type",
  "message": "Detailed error message",
  "code": "ERROR_CODE"
}
```

### Common Error Codes

| Code | Description |
|------|-------------|
| `INVALID_QUERY` | Query parameter missing or invalid |
| `JIRA_CONNECTION_ERROR` | Cannot connect to JIRA |
| `CONFLUENCE_ERROR` | Cannot connect to Confluence |
| `CLAUDE_API_ERROR` | Claude API error |
| `AUTH_ERROR` | Authentication failed |
| `RATE_LIMIT_EXCEEDED` | Too many requests |

---

## Data Models

### Query Request
```typescript
interface QueryRequest {
  query: string;
  frames: FrameType[];
  conversationHistory?: ConversationMessage[];
}

type FrameType = 'incident' | 'change' | 'problem' | 'service' | 'project' | 'knowledge' | 'general';
```

### Conversation Message
```typescript
interface ConversationMessage {
  role: 'user' | 'assistant';
  content: string;
  timestamp: string; // ISO 8601
  frames?: FrameResponse;
}
```

### Frame Response
```typescript
interface FrameResponse {
  content: string;
  status: 'success' | 'error' | 'loading';
  jiraLinks?: JiraLink[];
  confluenceLinks?: ConfluenceLink[];
}
```

### JIRA Link
```typescript
interface JiraLink {
  key: string;
  summary: string;
  url: string;
  status?: string;
  priority?: string;
}
```

### Confluence Link
```typescript
interface ConfluenceLink {
  title: string;
  url: string;
  excerpt?: string;
  space?: string;
}
```

---

## Integration Examples

### JavaScript/React
```javascript
const queryServiceDesk = async (userQuery) => {
  const response = await fetch('http://localhost:3001/api/query', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      query: userQuery,
      frames: ['incident', 'knowledge']
    })
  });
  
  const data = await response.json();
  return data;
};

// Usage
const results = await queryServiceDesk('Show critical incidents');
console.log(results.responses.incident.content);
```

### Python
```python
import requests

def query_service_desk(query, frames):
    response = requests.post(
        'http://localhost:3001/api/query',
        json={
            'query': query,
            'frames': frames
        }
    )
    return response.json()

# Usage
results = query_service_desk('Show critical incidents', ['incident'])
print(results['responses']['incident']['content'])
```

### Node.js
```javascript
const axios = require('axios');

async function queryServiceDesk(query, frames) {
  const { data } = await axios.post('http://localhost:3001/api/query', {
    query,
    frames
  });
  return data;
}

// Usage
const results = await queryServiceDesk('Show critical incidents', ['incident']);
console.log(results.responses.incident.content);
```

---

## Webhook Configuration (Future)

### Register Webhook
```bash
POST /webhooks/register
{
  "url": "https://your-server.com/webhook",
  "events": ["ticket_created", "incident_alert"],
  "secret": "your_webhook_secret"
}
```

### Webhook Payload
```json
{
  "event": "ticket_created",
  "timestamp": "2026-02-07T10:30:00.000Z",
  "data": {
    "key": "INC-789",
    "summary": "New incident",
    "priority": "High"
  },
  "signature": "sha256_hmac_signature"
}
```

---

## Best Practices

### 1. Query Optimization
- Keep queries concise and specific
- Include relevant context in conversationHistory
- Use appropriate frame types

### 2. Error Handling
```javascript
try {
  const result = await queryServiceDesk(query);
  if (!result.success) {
    // Handle error
    console.error(result.error);
  }
} catch (error) {
  // Handle network errors
  console.error('Network error:', error);
}
```

### 3. Caching
- Cache frequent queries client-side
- Use conversationHistory to maintain context
- Implement stale-while-revalidate pattern

### 4. Rate Limiting
- Implement exponential backoff
- Queue requests when approaching limits
- Use WebSocket for real-time updates instead of polling

---

## Testing

### Health Check Test
```bash
curl http://localhost:3001/api/health
```

### Query Test
```bash
curl -X POST http://localhost:3001/api/query \
  -H "Content-Type: application/json" \
  -d '{"query":"test","frames":["general"]}'
```

### Load Testing
```bash
# Using Apache Bench
ab -n 100 -c 10 -T application/json \
  -p query.json \
  http://localhost:3001/api/query
```

---

## Versioning

Current API Version: `v1`

Future versions will be accessible via:
```
/api/v2/query
```

Version changes will be announced with 30 days notice.

---

## Support

For API issues or questions:
- GitHub Issues: [repository-url]/issues
- Email: api-support@your-domain.com
- Slack: #servicedesk-ai-api

---

## Changelog

### Version 1.0.0 (2026-02-07)
- Initial release
- Query processing endpoint
- Ticket creation endpoint
- Health check endpoint
- JIRA and Confluence integration
- Claude AI integration
