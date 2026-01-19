# 🚀 Getting Started with Nexus Buddy

## Complete Step-by-Step Setup Guide

This guide will walk you through setting up Nexus Buddy from scratch on your Windows laptop.

---

## ✅ Prerequisites Check

Before starting, make sure you have installed:

- [x] **Python 3.10+** - [Download](https://www.python.org/downloads/)
- [x] **Node.js 18+** - [Download](https://nodejs.org/)
- [x] **PostgreSQL 14+** - [Download](https://www.postgresql.org/download/)
- [x] **Git** (optional) - [Download](https://git-scm.com/)

### Verify installations:

```powershell
python --version    # Should show Python 3.10+
node --version      # Should show v18+
npm --version       # Comes with Node.js
psql --version      # Should show PostgreSQL 14+
```

---

## 📦 Method 1: Automated Setup (Recommended)

### Step 1: Run Setup Script

Open PowerShell in the `d:\AI` directory and run:

```powershell
# Allow script execution (run once)
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned

# Run setup
.\setup.ps1
```

This will:
- ✓ Check prerequisites
- ✓ Create Python virtual environment
- ✓ Install all Python packages
- ✓ Install all Node.js packages
- ✓ Create .env files

### Step 2: Generate Secure Keys

```powershell
.\generate-keys.ps1
```

Copy the generated keys to `backend/.env`

### Step 3: Setup Database

```powershell
.\setup-database.ps1
```

Follow the prompts to create and initialize the database.

### Step 4: Configure Environment

Edit `nexus-buddy-backend\.env`:

```env
DATABASE_URL=postgresql://postgres:YOUR_PASSWORD@localhost:5432/nexus_buddy
SECRET_KEY=<paste-from-generate-keys>
JWT_SECRET_KEY=<paste-from-generate-keys>
OPENAI_API_KEY=sk-your-key-here  # Optional
```

### Step 5: Start Application

```powershell
.\start.ps1
```

This opens two windows:
- Backend: http://localhost:8000
- Frontend: http://localhost:3000

**You're done! 🎉**

---

## 📦 Method 2: Manual Setup

### Step 1: Backend Setup

```powershell
# Navigate to backend
cd d:\AI\nexus-buddy-backend

# Create virtual environment
python -m venv venv

# Activate virtual environment
.\venv\Scripts\Activate.ps1

# Install dependencies
pip install -r requirements.txt

# Create .env file
copy .env.example .env

# Edit .env with your settings
notepad .env
```

### Step 2: Database Setup

```powershell
# Open PostgreSQL
psql -U postgres

# Create database
CREATE DATABASE nexus_buddy;
\c nexus_buddy

# Exit psql
\q

# Run schema
psql -U postgres -d nexus_buddy -f d:\AI\database_schema.sql
```

### Step 3: Frontend Setup

```powershell
# Open new terminal
cd d:\AI\nexus-buddy-frontend

# Install dependencies
npm install

# Create .env file
copy .env.example .env
```

### Step 4: Start Servers

Terminal 1 (Backend):
```powershell
cd d:\AI\nexus-buddy-backend
.\venv\Scripts\Activate.ps1
python main.py
```

Terminal 2 (Frontend):
```powershell
cd d:\AI\nexus-buddy-frontend
npm run dev
```

---

## 🔐 Configuration Guide

### Backend Configuration (`nexus-buddy-backend\.env`)

**Required Settings:**

```env
# Database (MUST CONFIGURE)
DATABASE_URL=postgresql://postgres:password@localhost:5432/nexus_buddy

# Security (MUST CONFIGURE)
SECRET_KEY=your-secret-key-min-32-chars
JWT_SECRET_KEY=your-jwt-secret-min-32-chars

# Application
APP_NAME=Nexus Buddy
ENVIRONMENT=development
DEBUG=True
```

**Optional Settings:**

```env
# OpenAI (for AI features)
OPENAI_API_KEY=sk-your-openai-key
OPENAI_MODEL=gpt-4-turbo-preview

# Or use Ollama (local LLM)
USE_OLLAMA=True
OLLAMA_BASE_URL=http://localhost:11434
OLLAMA_MODEL=llama2

# Email (for notifications)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your-email@gmail.com
SMTP_PASSWORD=your-app-password
```

### Frontend Configuration (`nexus-buddy-frontend\.env`)

```env
VITE_API_URL=http://localhost:8000/api/v1
```

---

## 🧪 Testing the Installation

### 1. Check Backend Health

Open browser: http://localhost:8000

You should see:
```json
{
  "name": "Nexus Buddy",
  "version": "1.0.0",
  "status": "healthy"
}
```

### 2. Check API Documentation

Open: http://localhost:8000/docs

You should see interactive Swagger UI with all endpoints.

### 3. Test Chat Endpoint

```powershell
curl -X POST http://localhost:8000/api/v1/chat/test `
  -H "Content-Type: application/json" `
  -d '{\"message\": \"hi\"}'
```

### 4. Access Frontend

Open: http://localhost:3000

You should see the login page.

---

## 👤 First User Registration

1. Go to http://localhost:3000
2. Click **"Sign up"**
3. Fill in details:
   - **Full Name**: Your Name
   - **Email**: your@email.com
   - **Password**: minimum 6 characters
   - **Account Type**: Hotelier or Vendor
4. Click **"Create Account"**
5. You'll be automatically logged in!

---

## 💬 Using the Chat Interface

After logging in, go to **Chat** page and try:

### Basic Commands:
```
hi                     → Welcome message
help                   → Full capabilities guide
create rfq             → Create RFQ wizard
list rfqs              → View all RFQs
list suppliers         → View supplier directory
recommend quotes       → Get AI recommendations
```

### Natural Language:
```
I want to procure towels for my hotel
What's the difference between RFQ and RFP?
Show me the best supplier for bed linens
Calculate PAR levels for 200 rooms
```

---

## 🐛 Common Issues & Solutions

### Issue: Backend won't start

**Error: `ModuleNotFoundError`**

Solution:
```powershell
cd nexus-buddy-backend
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

**Error: Database connection failed**

Solution:
1. Check PostgreSQL is running
2. Verify DATABASE_URL in .env
3. Test connection: `psql -U postgres -d nexus_buddy`

### Issue: Frontend won't start

**Error: `Cannot find module`**

Solution:
```powershell
cd nexus-buddy-frontend
Remove-Item node_modules -Recurse -Force
npm install
```

**Error: `CORS error`**

Solution:
- Check backend is running on port 8000
- Verify VITE_API_URL in frontend/.env

### Issue: LLM not responding

**Using OpenAI:**
1. Check OPENAI_API_KEY in backend/.env
2. Verify API key has credits
3. Check internet connection

**Using Ollama (local):**
1. Install Ollama: https://ollama.ai
2. Run: `ollama serve`
3. Pull model: `ollama pull llama2`
4. Set USE_OLLAMA=True in .env

### Issue: Database schema errors

Solution:
```powershell
# Drop and recreate database
psql -U postgres -c "DROP DATABASE nexus_buddy;"
psql -U postgres -c "CREATE DATABASE nexus_buddy;"
psql -U postgres -d nexus_buddy -f database_schema.sql
```

---

## 📚 Next Steps

### 1. Explore Features
- Create your first RFQ
- Add suppliers
- Test chat with different queries
- View dashboard statistics

### 2. Customize
- Add more AI agents in `backend/app/agents/`
- Customize UI in `frontend/src/`
- Add business logic in `backend/app/services/`

### 3. Production Setup
- Set `DEBUG=False` in backend/.env
- Use proper secret keys
- Set up PostgreSQL backups
- Configure nginx/Apache
- Use Gunicorn for backend
- Build frontend: `npm run build`

---

## 🎯 Quick Reference

### Start Development

```powershell
# Terminal 1: Backend
cd nexus-buddy-backend
.\venv\Scripts\Activate.ps1
python main.py

# Terminal 2: Frontend
cd nexus-buddy-frontend
npm run dev
```

### Stop Development

Press `Ctrl+C` in each terminal

### Access URLs

- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:8000
- **API Docs**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc

### Useful Commands

```powershell
# Backend
pip list                        # List installed packages
pip install <package>           # Install new package
python -m pytest                # Run tests

# Frontend
npm list                        # List installed packages
npm install <package>           # Install new package
npm run build                   # Build for production
npm test                        # Run tests

# Database
psql -U postgres -d nexus_buddy              # Connect to database
psql -U postgres -d nexus_buddy -c "SELECT * FROM users;"  # Query
```

---

## 📞 Getting Help

### Documentation
- Full README: `d:\AI\README.md`
- Architecture Guide: `d:\AI\ARCHITECTURE_VISUAL_GUIDE.md`
- Database Schema: `d:\AI\database_schema.sql`

### API Documentation
- Interactive Swagger: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

### Issues
Check console logs:
- Backend: Terminal running Python
- Frontend: Browser DevTools Console (F12)

---

## ✨ Tips for Success

1. **Always activate virtual environment** before running backend
2. **Keep both terminals open** while developing
3. **Check browser console** (F12) for frontend errors
4. **Use API docs** (http://localhost:8000/docs) for testing
5. **Read error messages carefully** - they usually tell you what's wrong

---

## 🎉 You're All Set!

You now have a fully functional AI-powered hotel management platform running locally!

**Happy coding! 🚀**

For detailed features and advanced usage, see the main `README.md`.
