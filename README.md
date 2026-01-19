# 🎯 Nexus Buddy - AI-Powered Hotel OS&E Management Platform

## 📋 Overview

**Nexus Buddy** is an enterprise-grade AI-powered procurement and OS&E (Operating Supplies & Equipment) management platform for the hospitality industry. Built with a sophisticated **Manager-Worker Agent Pattern**, it provides intelligent automation for hotel procurement workflows.

### 🌟 Key Features

- **🤖 AI-Powered Chatbot** - Conversational interface with multi-agent orchestration
- **📋 RFQ Management** - Automated Request for Quotation workflows
- **🏪 Supplier Management** - Vendor directory with ratings and profiles
- **📊 Quote Analysis** - AI-driven supplier recommendations
- **📦 Inventory Tracking** - Real-time inventory and PAR level management
- **🏨 Multi-Hotel Support** - Chain and brand management
- **🔐 Enterprise Security** - JWT authentication, RBAC, multi-tenancy

---

## 🏗️ Architecture

### Manager-Worker Pattern

```
User → ChatbotAgent (Manager) → Orchestrator → Specialist Agents
                                                  ├─ RFQOrchestratorAgent
                                                  ├─ ListRFQsAgent
                                                  ├─ ListSuppliersAgent
                                                  └─ RecommendationAgent
```

### Tech Stack

#### Backend
- **Framework**: FastAPI (Python)
- **Database**: PostgreSQL with SQLAlchemy ORM
- **AI/LLM**: OpenAI GPT-4 / Ollama (local)
- **Caching**: Redis
- **Task Queue**: Celery

#### Frontend
- **Framework**: React 18 with Vite
- **Routing**: React Router v6
- **State**: Zustand
- **Styling**: TailwindCSS
- **API**: Axios with interceptors

---

## 🚀 Quick Start

### Prerequisites

- Python 3.10+
- Node.js 18+
- PostgreSQL 14+
- Redis (optional, for caching)

### 1. Clone Repository

```bash
cd d:\AI
# Files are already in place
```

### 2. Backend Setup

```bash
cd nexus-buddy-backend

# Create virtual environment
python -m venv venv
.\venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Copy environment file
copy .env.example .env

# Edit .env and configure:
# - DATABASE_URL
# - SECRET_KEY
# - JWT_SECRET_KEY
# - OPENAI_API_KEY (if using OpenAI)

# Initialize database
python -c "from app.core.database import init_db; init_db()"

# Run database migrations (optional)
# alembic upgrade head

# Start server
python main.py
```

Backend will run on: **http://localhost:8000**

API Documentation: **http://localhost:8000/docs**

### 3. Frontend Setup

```bash
cd ..\nexus-buddy-frontend

# Install dependencies
npm install

# Copy environment file
copy .env.example .env

# Start development server
npm run dev
```

Frontend will run on: **http://localhost:3000**

### 4. Database Setup

```bash
# Open PostgreSQL and create database
psql -U postgres

CREATE DATABASE nexus_buddy;
\c nexus_buddy

# Run the schema file
\i d:/AI/database_schema.sql
```

---

## 📁 Project Structure

### Backend Structure

```
nexus-buddy-backend/
├── app/
│   ├── agents/               # AI Agent System
│   │   ├── base_agent.py    # Base agent class
│   │   ├── chatbot_agent.py # Manager agent
│   │   ├── orchestrator.py  # Agent coordinator
│   │   ├── rfq_agent.py     # RFQ specialist
│   │   ├── list_rfqs_agent.py
│   │   ├── list_suppliers_agent.py
│   │   └── recommendation_agent.py
│   ├── api/
│   │   └── v1/
│   │       ├── endpoints/   # API routes
│   │       │   ├── auth.py
│   │       │   ├── chat.py
│   │       │   └── users.py
│   │       └── router.py
│   ├── core/                # Core utilities
│   │   ├── config.py
│   │   ├── database.py
│   │   └── security.py
│   ├── models/              # SQLAlchemy models
│   │   ├── user.py
│   │   ├── vendor.py
│   │   └── hotel.py
│   ├── middleware/          # Custom middleware
│   │   ├── logging.py
│   │   └── rate_limit.py
│   └── services/            # Business logic
│       └── llm_service.py
├── main.py                  # Application entry
├── requirements.txt
└── .env
```

### Frontend Structure

```
nexus-buddy-frontend/
├── src/
│   ├── components/          # React components
│   │   ├── Layout.jsx
│   │   ├── ChatMessage.jsx
│   │   └── ChatInput.jsx
│   ├── pages/              # Page components
│   │   ├── Login.jsx
│   │   ├── Register.jsx
│   │   ├── Dashboard.jsx
│   │   └── Chat.jsx
│   ├── services/           # API services
│   │   └── api.js
│   ├── store/              # State management
│   │   └── authStore.js
│   ├── App.jsx
│   ├── main.jsx
│   └── index.css
├── package.json
├── vite.config.js
└── tailwind.config.js
```

---

## 🎯 Usage Guide

### 1. Register & Login

1. Navigate to **http://localhost:3000**
2. Click **"Sign up"**
3. Fill in details and select account type (Hotelier/Vendor)
4. Login with credentials

### 2. Chat with AI

Go to **Chat** page and try:

```
"hi"                    → Welcome message & capabilities
"create rfq"            → Start RFQ creation wizard
"list rfqs"             → View all RFQs
"list suppliers"        → View supplier directory
"recommend quotes"      → Get AI recommendations
"help"                  → Detailed help guide
```

### 3. Natural Language

Ask anything naturally:

```
"I want to procure towels for my hotel"
"What's the difference between RFQ and RFP?"
"Show me the best supplier for linen"
"Calculate PAR levels for bed sheets"
```

---

## 🔧 Configuration

### Environment Variables

#### Backend (.env)

```env
# Database
DATABASE_URL=postgresql://user:pass@localhost:5432/nexus_buddy

# Security
SECRET_KEY=your-secret-key-here
JWT_SECRET_KEY=your-jwt-secret-here

# OpenAI (optional)
OPENAI_API_KEY=sk-your-api-key
OPENAI_MODEL=gpt-4-turbo-preview

# Or use Ollama (local)
USE_OLLAMA=True
OLLAMA_BASE_URL=http://localhost:11434
OLLAMA_MODEL=llama2
```

#### Frontend (.env)

```env
VITE_API_URL=http://localhost:8000/api/v1
```

---

## 🧪 Testing

### Backend Tests

```bash
cd nexus-buddy-backend
pytest
```

### Frontend Tests

```bash
cd nexus-buddy-frontend
npm test
```

### API Testing

Use the interactive docs at **http://localhost:8000/docs**

Or test with curl:

```bash
# Test chat endpoint
curl -X POST http://localhost:8000/api/v1/chat/test \
  -H "Content-Type: application/json" \
  -d '{"message": "hi"}'
```

---

## 📊 Database Schema

The platform uses a comprehensive PostgreSQL schema with:

- **Multi-tenancy** - Tenant isolation
- **User Management** - Authentication & RBAC
- **Vendor/Supplier** - Complete vendor profiles
- **Hotel Management** - Chains, brands, properties
- **Product Catalog** - Generic products & vendor products
- **Procurement** - RFQs, BOQs, quotations, POs
- **Inventory** - Stock tracking & PAR levels
- **AI System** - Conversations, agents, prompts

See `database_schema.sql` for complete schema.

---

## 🤖 AI Agent System

### Agent Types

1. **ChatbotAgent (Manager)**
   - Pattern matching
   - Intent detection
   - LLM fallback
   - Delegation to specialists

2. **RFQOrchestratorAgent**
   - Creates RFQs
   - Manages items
   - Supplier assignment

3. **ListRFQsAgent**
   - Queries RFQ database
   - Formats tables

4. **ListSuppliersAgent**
   - Supplier directory
   - Rating display

5. **RecommendationAgent**
   - Quote analysis
   - Scoring algorithm
   - Best supplier selection

### Adding New Agents

1. Create agent class in `app/agents/`:

```python
from app.agents.base_agent import BaseAgent, AgentContext, AgentResponse

class MyAgent(BaseAgent):
    def __init__(self, db):
        super().__init__(
            name="MyAgent",
            description="What this agent does"
        )
        self.db = db
    
    async def execute(self, context: AgentContext, **kwargs) -> AgentResponse:
        # Your logic here
        return self.format_response("Success!", data={})
```

2. Register in `orchestrator.py`:

```python
self.agents["my_agent"] = MyAgent(db)
self.intent_to_agent["my_intent"] = "my_agent"
```

3. Add pattern in `chatbot_agent.py`:

```python
self.patterns["my_intent"] = [r"\bmypattern\b"]
```

---

## 🔐 Security

- **JWT Authentication** - Secure token-based auth
- **Password Hashing** - bcrypt for password security
- **CORS Protection** - Configured origins
- **Rate Limiting** - Request throttling
- **Input Validation** - Pydantic schemas
- **SQL Injection Prevention** - SQLAlchemy ORM

---

## 🚢 Deployment

### Backend (FastAPI)

```bash
# Using Gunicorn with Uvicorn workers
gunicorn main:app -w 4 -k uvicorn.workers.UvicornWorker -b 0.0.0.0:8000
```

### Frontend (React)

```bash
npm run build
# Serve the dist/ folder with nginx or any static server
```

### Docker (Coming Soon)

```bash
docker-compose up -d
```

---

## 📚 API Documentation

Full API documentation available at:
- **Swagger UI**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc

### Key Endpoints

```
POST   /api/v1/auth/register     - Register new user
POST   /api/v1/auth/login        - Login user
GET    /api/v1/users/me          - Get current user
POST   /api/v1/chat/message      - Send chat message
POST   /api/v1/chat/test         - Test chat (no auth)
```

---

## 🐛 Troubleshooting

### Backend won't start
- Check DATABASE_URL is correct
- Ensure PostgreSQL is running
- Verify Python version (3.10+)
- Install all requirements: `pip install -r requirements.txt`

### Frontend errors
- Clear node_modules: `rm -rf node_modules && npm install`
- Check API URL in .env
- Ensure backend is running

### Database connection issues
- Verify PostgreSQL service is running
- Check credentials in .env
- Test connection: `psql -U postgres -d nexus_buddy`

### LLM not working
- Check OPENAI_API_KEY in .env
- Or enable Ollama: `USE_OLLAMA=True`
- Verify API quota/limits

---

## 🤝 Contributing

1. Fork the repository
2. Create feature branch: `git checkout -b feature/amazing-feature`
3. Commit changes: `git commit -m 'Add amazing feature'`
4. Push to branch: `git push origin feature/amazing-feature`
5. Open Pull Request

---

## 📝 License

This project is proprietary software for hotel procurement management.

---

## 👥 Support

For support, email: support@nexusbuddy.com

---

## 🎉 Credits

Built with ❤️ using:
- FastAPI
- React
- PostgreSQL
- OpenAI
- TailwindCSS

**Version**: 1.0.0  
**Last Updated**: December 2025
