# 🎯 Nexus Buddy Architecture - Visual Guide

## Manager-Worker Pattern Visualization

```
╔════════════════════════════════════════════════════════════════╗
║                         USER INTERFACE                          ║
║                     (Chat Window - Nexus Buddy)                 ║
╚════════════════════════════════════════════════════════════════╝
                              │
                              │ User Message
                              ▼
┌────────────────────────────────────────────────────────────────┐
│                     ORCHESTRATOR LAYER                          │
│                  (Traffic Controller / HR Manager)              │
│                                                                 │
│  1. Receives user request                                      │
│  2. Routes to ChatbotAgent (Manager)                           │
│  3. Coordinates specialist agents                              │
│  4. Combines results                                           │
└────────────────────────────────────────────────────────────────┘
                              │
                              ▼
╔════════════════════════════════════════════════════════════════╗
║                      CHATBOT AGENT (MANAGER)                    ║
║                  🤖 Front-desk Manager + AI Brain               ║
╠════════════════════════════════════════════════════════════════╣
║                                                                 ║
║  DECISION LOGIC:                                               ║
║                                                                 ║
║  ┌─────────────────────────────────────────────────┐          ║
║  │ 1. PATTERN MATCHING (Rule-Based)                │          ║
║  │    • Greetings: "hi", "hello"                   │          ║
║  │    • Help: "help", "capabilities"               │          ║
║  │    • RFQ: "create rfq", "list rfqs"             │          ║
║  │    • Suppliers: "show suppliers"                │          ║
║  │    ➜ Fast, Predictable, No AI cost             │          ║
║  └─────────────────────────────────────────────────┘          ║
║                      │                                          ║
║                      │ Match Found?                             ║
║         ┌────────────┴────────────┐                            ║
║         │ YES                │ NO                              ║
║         ▼                    ▼                                 ║
║  ┌─────────────┐      ┌─────────────────────┐                ║
║  │ Can handle  │      │ 2. LLM FALLBACK     │                ║
║  │ directly?   │      │    (Own AI Brain)   │                ║
║  └─────────────┘      │                     │                ║
║         │             │ • Complex queries   │                ║
║    ┌────┴────┐       │ • Unknown patterns  │                ║
║    │ YES │ NO│       │ • Context-aware     │                ║
║    ▼     ▼   │       │ • Creative answers  │                ║
║  Direct Delegate      │ ➜ Uses GPT/Ollama  │                ║
║  Reply  to Agent      └─────────────────────┘                ║
║                                                                 ║
╚════════════════════════════════════════════════════════════════╝
           │                      │
           │                      │
           ▼                      ▼
┌──────────────────┐    ┌──────────────────────┐
│ DIRECT RESPONSES │    │ SPECIALIST AGENTS     │
│                  │    │   (Worker Pool)       │
│ • Greetings      │    └──────────────────────┘
│ • Help guide     │              │
│ • Wizards        │              │
│ • Instructions   │              ▼
└──────────────────┘    ╔═══════════════════════════════════╗
                        ║  AGENT REGISTRY                   ║
                        ╠═══════════════════════════════════╣
                        ║                                   ║
                        ║ 📋 RFQOrchestratorAgent          ║
                        ║    • Creates RFQs                ║
                        ║    • Manages items               ║
                        ║    • Database operations         ║
                        ║                                   ║
                        ║ 📊 RecommendationAgent            ║
                        ║    • Analyzes quotes             ║
                        ║    • Scores suppliers            ║
                        ║    • Recommends best option      ║
                        ║                                   ║
                        ║ 🏢 SupplierProfilingAgent         ║
                        ║    • Fetches supplier info       ║
                        ║    • Calculates reliability      ║
                        ║    • Performance metrics         ║
                        ║                                   ║
                        ║ 📂 ListRFQsAgent                  ║
                        ║    • Queries database            ║
                        ║    • Formats table               ║
                        ║    • Shows status                ║
                        ║                                   ║
                        ║ 🏪 ListSuppliersAgent             ║
                        ║    • Supplier directory          ║
                        ║    • Active status               ║
                        ║    • Quick profiles              ║
                        ║                                   ║
                        ║ 📁 ListProjectsAgent              ║
                        ║    • Project overview            ║
                        ║    • Item counts                 ║
                        ║    • Quick stats                 ║
                        ║                                   ║
                        ║ 📊 PARCalculatorAgent             ║
                        ║    • Inventory calculations      ║
                        ║    • PAR levels                  ║
                        ║    • Safety stock                ║
                        ║                                   ║
                        ║ 🔍 CatalogAgent                   ║
                        ║    • Product search              ║
                        ║    • SKU mapping                 ║
                        ║    • Category filtering          ║
                        ║                                   ║
                        ║ 🧹 NormalizerAgent                ║
                        ║    • Data cleaning               ║
                        ║    • Deduplication               ║
                        ║    • Standardization             ║
                        ║                                   ║
                        ╚═══════════════════════════════════╝
```

---

## Decision Flow Diagram

```
                    USER INPUT
                        │
                        ▼
        ┌───────────────────────────────┐
        │   ChatbotAgent Receives       │
        │   Intent: User's message      │
        └───────────────┬───────────────┘
                        │
                        ▼
        ┌───────────────────────────────┐
        │   Pattern Match Check         │
        │   • Regex patterns            │
        │   • Keyword detection         │
        │   • Intent classification     │
        └───────────────┬───────────────┘
                        │
            ┌───────────┴───────────┐
            │                       │
       Pattern                   Pattern
       Matched                   Failed
            │                       │
            ▼                       ▼
    ┌──────────────┐        ┌──────────────┐
    │ Known Intent │        │ Unknown Query│
    │              │        │              │
    │ Examples:    │        │ Examples:    │
    │ • "hi"       │        │ • "What is  │
    │ • "create"   │        │    RFQ?"     │
    │ • "list"     │        │ • "How to..." │
    │ • "show"     │        │ • "Why..."   │
    └──────┬───────┘        └──────┬───────┘
           │                       │
           ▼                       ▼
    ┌──────────────┐        ┌──────────────┐
    │ Can Handle?  │        │ LLM Fallback │
    └──────┬───────┘        │              │
           │                │ ChatbotAgent │
    ┌──────┴──────┐        │ uses own AI  │
    │ YES    │ NO │        │ brain to     │
    ▼        ▼    │        │ understand   │
 Direct   Needs   │        │ and respond  │
 Reply    Specialist       └──────┬───────┘
    │        │    │               │
    │        ▼    │               ▼
    │   ┌────────────────┐   Smart Answer
    │   │ Set routed=True│   • Context-aware
    │   │ intent="task"  │   • Natural language
    │   └────────┬───────┘   • Creative
    │            │           • Helpful
    │            ▼
    │   ┌────────────────┐
    │   │ Orchestrator   │
    │   │ finds matching │
    │   │ specialist     │
    │   └────────┬───────┘
    │            │
    │            ▼
    │   ┌────────────────────────────┐
    │   │ Specialist Agent Executes  │
    │   │                            │
    │   │ • Database queries         │
    │   │ • Business logic           │
    │   │ • Calculations             │
    │   │ • Data formatting          │
    │   └────────┬───────────────────┘
    │            │
    └────────────┴────────────┐
                              │
                              ▼
                    ┌─────────────────┐
                    │ Format Response │
                    │                 │
                    │ • Markdown      │
                    │ • Tables        │
                    │ • Lists         │
                    │ • Emojis        │
                    └────────┬────────┘
                             │
                             ▼
                    ┌─────────────────┐
                    │  RESPONSE TO    │
                    │      USER       │
                    └─────────────────┘
```

---

## Example Conversations Flow

### Example 1: Simple Greeting

```
User: "hi"
   │
   ▼
ChatbotAgent:
   ├─ Pattern match: "hi" ✓
   ├─ Can handle directly: YES
   └─ Returns: Welcome message + capabilities
   
Result: Direct reply, no delegation
```

### Example 2: RFQ Creation

```
User: "create rfq"
   │
   ▼
ChatbotAgent:
   ├─ Pattern match: "create rfq" ✓
   ├─ Shows wizard
   └─ Waits for details
   
User: "use defaults"
   │
   ▼
ChatbotAgent:
   ├─ Pattern match: "use defaults" ✓
   ├─ Sets routed=True
   ├─ Sets intent="create_rfq"
   └─ Delegates to orchestrator
   
Orchestrator:
   ├─ Maps intent → "rfq_build"
   ├─ Finds RFQOrchestratorAgent
   └─ Executes agent
   
RFQOrchestratorAgent:
   ├─ Fetches OSE items
   ├─ Fetches suppliers
   ├─ Creates RFQ in database
   └─ Returns formatted success message
   
Result: Delegation to specialist, database updated
```

### Example 3: Complex Question

```
User: "What's the difference between RFQ and RFP?"
   │
   ▼
ChatbotAgent:
   ├─ Pattern match: FAILED
   ├─ Sets requires_llm=True
   └─ Returns to orchestrator
   
Orchestrator:
   ├─ Sees requires_llm flag
   └─ Returns to main.py
   
Main.py (Chat Endpoint):
   ├─ Calls llm_reply()
   ├─ LLM receives:
   │   • System prompt: "You are Nexus Buddy..."
   │   • User query: "What's the difference..."
   │   • Context: Previous conversation
   └─ LLM generates intelligent answer
   
Result: AI-powered response using ChatbotAgent's "own mind"
```

### Example 4: Multi-Agent Workflow

```
User: "I want to procure towels"
   │
   ▼
ChatbotAgent (Manager):
   ├─ Understands: procurement workflow needed
   ├─ Asks: "Which project?"
   └─ Waits for input
   
User: "pilot-1"
   │
   ▼
ChatbotAgent:
   ├─ Delegates to ListProjectsAgent
   └─ Verifies project exists
   
ListProjectsAgent:
   └─ Returns: Project details confirmed
   
ChatbotAgent:
   ├─ Next step: Create RFQ
   └─ Delegates to RFQOrchestratorAgent
   
RFQOrchestratorAgent:
   └─ Creates RFQ with towel items
   
ChatbotAgent:
   ├─ Next step: Show suppliers
   └─ Delegates to ListSuppliersAgent
   
ListSuppliersAgent:
   └─ Returns: Available suppliers
   
Result: Multi-agent coordination, complete workflow
```

---

## Intelligence Layers

```
╔═══════════════════════════════════════════════════════════╗
║                    INTELLIGENCE STACK                      ║
╠═══════════════════════════════════════════════════════════╣
║                                                            ║
║  LAYER 1: Rule-Based (Fastest)                           ║
║  ┌────────────────────────────────────────────────────┐  ║
║  │ Pattern Matching                                    │  ║
║  │ • Regex patterns                                    │  ║
║  │ • Keyword detection                                 │  ║
║  │ • Predefined responses                             │  ║
║  │ Response Time: <10ms                               │  ║
║  └────────────────────────────────────────────────────┘  ║
║                           ↓ No match                      ║
║                                                            ║
║  LAYER 2: Specialist Agents (Fast)                       ║
║  ┌────────────────────────────────────────────────────┐  ║
║  │ Task-Specific Logic                                 │  ║
║  │ • Database queries                                  │  ║
║  │ • Business rules                                    │  ║
║  │ • Calculations                                      │  ║
║  │ Response Time: ~100ms                              │  ║
║  └────────────────────────────────────────────────────┘  ║
║                           ↓ Complex query                 ║
║                                                            ║
║  LAYER 3: LLM Brain (Smart but Slower)                   ║
║  ┌────────────────────────────────────────────────────┐  ║
║  │ AI-Powered Understanding                            │  ║
║  │ • Natural language processing                       │  ║
║  │ • Context-aware responses                          │  ║
║  │ • Creative problem solving                         │  ║
║  │ Response Time: ~2-5s                               │  ║
║  └────────────────────────────────────────────────────┘  ║
║                                                            ║
╚═══════════════════════════════════════════════════════════╝
```

---

## Manager's Decision Matrix

| User Input Type | ChatbotAgent Action | Agent Called | Response Type |
|----------------|-------------------|--------------|---------------|
| Greeting ("hi") | Direct reply | None | Welcome message |
| Help ("help") | Direct reply | None | Capabilities guide |
| Create RFQ | Show wizard → Delegate | RFQOrchestratorAgent | Database operation |
| List RFQs | Delegate | ListRFQsAgent | Formatted table |
| Recommend quotes | Delegate | RecommendationAgent | Analysis + winner |
| Show suppliers | Delegate | ListSuppliersAgent | Directory list |
| Complex question | Use LLM brain | None (LLM) | AI-generated answer |
| Unknown command | Use LLM brain | None (LLM) | AI interpretation |

---

## Benefits of Manager Pattern

### ✅ Separation of Concerns
- ChatbotAgent handles conversation
- Specialist agents handle domain logic
- Each agent has single responsibility

### ✅ Scalability
- Easy to add new specialist agents
- No need to modify ChatbotAgent
- Just update INTENT_TO_TASK mapping

### ✅ Maintainability
- Bug in one agent doesn't affect others
- Easy to test individual agents
- Clear code organization

### ✅ Intelligence Layering
- Fast responses for common queries (pattern match)
- Specialized logic for domain tasks (agents)
- AI fallback for unknown queries (LLM)

### ✅ User Experience
- Quick answers when possible
- Smart delegation when needed
- Conversational and helpful

---

## कैसे Use करें - Quick Start

### 1. सीधे सवाल पूछें
```
"hi"                    → Greeting + help
"what can you do"       → Capabilities
"explain procurement"   → LLM answer
```

### 2. Specific Tasks
```
"create rfq"            → RFQ wizard
"list rfqs"             → All RFQs
"show suppliers"        → Supplier directory
```

### 3. Complex Workflows
```
"I need towels for my hotel"
→ ChatbotAgent understands
→ Asks for project
→ Creates RFQ
→ Shows suppliers
→ Guides through process
```

### 4. Natural Conversation
```
User: "create rfq"
Bot: [Shows wizard]
User: "what if I don't know deadline?"
Bot: [Explains + suggests default]
User: "okay use default"
Bot: [Creates RFQ]
```

---

**🎯 Key Takeaway:**

ChatbotAgent = **Intelligent Manager**
- Uses **own brain (LLM)** for complex queries
- **Delegates tasks** to specialist agents
- **Combines results** for best user experience
- **Learns context** from conversation
- **Guides users** step-by-step

**Test it now!** Open chat and type: `"hi"` 🚀
