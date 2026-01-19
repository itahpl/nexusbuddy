# AI Conversational System - Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                         USER INTERFACE                          │
│                     http://localhost:3000/ai                    │
└─────────────────────────────────────────────────────────────────┘
                                 │
                                 │ User Query
                                 ▼
┌─────────────────────────────────────────────────────────────────┐
│                    AIConversational.jsx                         │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │  • Search Bar (always visible)                            │ │
│  │  • Quick Action Cards (welcome screen)                    │ │
│  │  • Loading States                                         │ │
│  │  • Error Handling                                         │ │
│  └───────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
                                 │
                                 │ axios.post()
                                 ▼
┌─────────────────────────────────────────────────────────────────┐
│                    BACKEND API ENDPOINT                         │
│              POST /api/v1/ai/respond                            │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │  1. Receive { query: "...", context: {} }                │ │
│  │  2. Detect Intent (keyword matching)                     │ │
│  │  3. Route to Handler                                     │ │
│  │  4. Query Database (if needed)                           │ │
│  │  5. Format Response                                      │ │
│  │  6. Return JSON                                          │ │
│  └───────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
                                 │
                                 │ Structured JSON
                                 ▼
┌─────────────────────────────────────────────────────────────────┐
│                         AIRenderer.jsx                          │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │  switch(intent) {                                         │ │
│  │    case "product_listing":                                │ │
│  │      return <ProductListing />                            │ │
│  │    case "table_data":                                     │ │
│  │      return <TableData />                                 │ │
│  │    case "faq_section":                                    │ │
│  │      return <FAQSection />                                │ │
│  │    case "article_page":                                   │ │
│  │      return <ArticlePage />                               │ │
│  │    case "comparison_view":                                │ │
│  │      return <ComparisonView />                            │ │
│  │    case "text_response":                                  │ │
│  │      return <TextResponse />                              │ │
│  │  }                                                         │ │
│  └───────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
                                 │
                                 │ Renders Full-Screen
                                 ▼
┌─────────────────────────────────────────────────────────────────┐
│                    INTENT-SPECIFIC COMPONENTS                   │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌────────────────┐  ┌────────────────┐  ┌────────────────┐  │
│  │ ProductListing │  │   ArticlePage  │  │   FAQSection   │  │
│  │                │  │                │  │                │  │
│  │  • Grid View   │  │  • Typography  │  │  • Expandable  │  │
│  │  • Cards       │  │  • Sections    │  │  • Q&A List    │  │
│  │  • Filters     │  │  • Actions     │  │  • Icons       │  │
│  └────────────────┘  └────────────────┘  └────────────────┘  │
│                                                                 │
│  ┌────────────────┐  ┌────────────────┐  ┌────────────────┐  │
│  │   TableData    │  │ ComparisonView │  │  TextResponse  │  │
│  │                │  │                │  │                │  │
│  │  • Headers     │  │  • Side-by-Side│  │  • Simple Text │  │
│  │  • Rows        │  │  • Features    │  │  • Centered    │  │
│  │  • Export      │  │  • CTAs        │  │  • Clean       │  │
│  └────────────────┘  └────────────────┘  └────────────────┘  │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## Data Flow Example

### Example Query: "show me room products"

```
1. USER INPUT
   ├─ User types: "show me room products"
   └─ Clicks "Ask" button

2. FRONTEND (AIConversational.jsx)
   ├─ Validates input (not empty)
   ├─ Shows loading state
   └─ Sends POST request to /api/v1/ai/respond

3. BACKEND (ai.py)
   ├─ _detect_intent() analyzes query
   │  └─ Matches keywords: "show", "products", "room"
   │  └─ Returns: "product_listing"
   │
   ├─ Routes to _handle_product_listing()
   │  ├─ Extracts filter: "room"
   │  ├─ Queries database:
   │  │  SELECT gp.*, pc.category_name
   │  │  FROM generic_products gp
   │  │  LEFT JOIN product_categories pc
   │  │  WHERE LOWER(pc.category_name) LIKE '%room%'
   │  │  LIMIT 50
   │  │
   │  └─ Formats products array
   │
   └─ Returns AIResponse:
      {
        "intent": "product_listing",
        "title": "Room Products",
        "data": {
          "products": [
            {
              "id": "uuid-1",
              "name": "Pillow",
              "code": "PILL001",
              "description": "Premium pillow",
              "unit": "pcs",
              "category": "Room Linen"
            },
            ...25 more products
          ],
          "total": 25,
          "filter": "room"
        }
      }

4. FRONTEND (AIRenderer.jsx)
   ├─ Receives response
   ├─ Extracts intent: "product_listing"
   └─ Renders: <ProductListing title="Room Products" data={...} />

5. UI COMPONENT (ProductListing.jsx)
   ├─ Displays title: "Room Products"
   ├─ Shows badge: "Category: room"
   ├─ Renders 4-column grid of product cards
   ├─ Each card shows:
   │  ├─ Product image placeholder
   │  ├─ Name (clickable)
   │  ├─ Code
   │  ├─ Description
   │  ├─ Category badge
   │  └─ Unit badge
   │
   └─ Shows category breakdown at bottom

6. USER SEES
   ✅ Full-screen grid view
   ✅ 25 product cards
   ✅ Beautiful hover effects
   ✅ Category summary
   ✅ No chat bubbles!
```

---

## Intent Detection Logic

```python
# Simplified version from ai.py

async def _detect_intent(query: str, db: Session) -> str:
    query_lower = query.lower()
    
    # Product queries
    if any(word in query_lower for word in ["show", "list", "display"]):
        if "product" in query_lower:
            return "product_listing"
    
    # Table data
    if any(word in query_lower for word in ["table", "data", "export"]):
        return "table_data"
    
    # FAQ
    if any(word in query_lower for word in ["faq", "help", "questions"]):
        return "faq_section"
    
    # Comparison
    if any(word in query_lower for word in ["compare", "vs", "versus"]):
        return "comparison_view"
    
    # Articles
    if any(word in query_lower for word in ["explain", "what is", "guide"]):
        return "article_page"
    
    # Default fallback
    return "text_response"
```

---

## Component Rendering Flow

```jsx
// Simplified version from AIRenderer.jsx

const AIRenderer = ({ response }) => {
  if (!response) {
    return <WelcomeScreen />;
  }

  const { intent, title, data } = response;

  switch (intent) {
    case 'product_listing':
      return <ProductListing title={title} data={data} />;
    
    case 'table_data':
      return <TableData title={title} data={data} />;
    
    case 'faq_section':
      return <FAQSection title={title} data={data} />;
    
    case 'article_page':
      return <ArticlePage title={title} data={data} />;
    
    case 'comparison_view':
      return <ComparisonView title={title} data={data} />;
    
    case 'text_response':
      return <TextResponse title={title} data={data} />;
    
    default:
      return <ErrorState />;
  }
};
```

---

## Database Integration

```
┌──────────────────────────────────────────────────┐
│           PostgreSQL Database                    │
├──────────────────────────────────────────────────┤
│                                                  │
│  generic_products                                │
│  ├─ generic_product_id (UUID, PK)               │
│  ├─ product_name (VARCHAR)                       │
│  ├─ product_code (VARCHAR, UNIQUE)               │
│  ├─ category_id (FK → product_categories)        │
│  └─ ...                                          │
│                                                  │
│  product_categories                              │
│  ├─ category_id (UUID, PK)                       │
│  ├─ category_name (VARCHAR)                      │
│  ├─ level (INTEGER)                              │
│  └─ ...                                          │
│                                                  │
│  hotel_areas                                     │
│  vendors                                         │
│  par_levels                                      │
│  ...                                             │
└──────────────────────────────────────────────────┘
           │
           │ SQL Queries (parameterized)
           ▼
┌──────────────────────────────────────────────────┐
│        Backend Intent Handlers                   │
├──────────────────────────────────────────────────┤
│  _handle_product_listing()                       │
│  _handle_table_data()                            │
│  _handle_faq()                                   │
│  _handle_article()                               │
│  _handle_comparison()                            │
│  _handle_text_response()                         │
└──────────────────────────────────────────────────┘
```

---

## Technology Stack

```
Frontend:
├─ React 18
├─ Vite (build tool)
├─ Tailwind CSS (styling)
├─ Axios (HTTP client)
├─ React Router (routing)
└─ lucide-react (icons)

Backend:
├─ FastAPI
├─ SQLAlchemy (ORM)
├─ PostgreSQL (database)
├─ Pydantic (validation)
└─ Structlog (logging)

Integration:
├─ JWT Authentication
├─ RESTful API
└─ JSON data format
```

---

## Request/Response Cycle Timing

```
User Input
   │ (~0ms)
   ▼
Frontend Validation
   │ (~10ms)
   ▼
HTTP Request
   │ (~5ms)
   ▼
Backend Intent Detection
   │ (~2ms)
   ▼
Database Query
   │ (~50ms)
   ▼
Response Formatting
   │ (~5ms)
   ▼
HTTP Response
   │ (~5ms)
   ▼
Frontend Rendering
   │ (~20ms)
   ▼
Component Display
   │ Total: ~100ms
   ▼
User Sees Result ✅
```

---

**Architecture designed for:**
- ✅ Scalability (add new intents easily)
- ✅ Maintainability (clear separation of concerns)
- ✅ Performance (efficient queries, minimal re-renders)
- ✅ Extensibility (plugin-like intent system)
- ✅ User Experience (fast, beautiful, intuitive)

---

# Backend Agent System (2026-01-03)

## High-Level Backend Architecture

The backend is a modular, agent-based system for hotel OS&E and BOQ automation. It uses a Manager-Worker (Orchestrator-Specialist) pattern:

- **AgentOrchestrator**: Central router, receives requests and delegates to specialist agents.
- **ChatbotAgent**: Conversational interface, handles user intent and delegates to the orchestrator.
- **Specialist Agents**: Each agent handles a specific domain task (BOQ, RFQ, suppliers, catalog, recommendations, hotel data, etc.).
- **Database Layer**: SQLAlchemy ORM for all data access.
- **Excel Export**: Specialized agents for exporting data to Excel with multi-sheet support.

## Agent Diagram & Relationships

```mermaid
graph TD
    User[User/Frontend] -->|Converses| ChatbotAgent
    ChatbotAgent -->|Delegates| AgentOrchestrator
    AgentOrchestrator --> BrandStandardsBOQAgent
    AgentOrchestrator --> BrandBOQExcelExportAgent
    AgentOrchestrator --> RFQOrchestratorAgent
    AgentOrchestrator --> ListRFQsAgent
    AgentOrchestrator --> ListSuppliersAgent
    AgentOrchestrator --> RecommendationAgent
    AgentOrchestrator --> HotelProjectManagerAgent
    AgentOrchestrator --> HotelDataAgent
    AgentOrchestrator --> ProductCatalogAgent
    BrandStandardsBOQAgent -.->|Uses| DB[(PostgreSQL DB)]
    RFQOrchestratorAgent -.->|Uses| DB
    ListRFQsAgent -.->|Uses| DB
    ListSuppliersAgent -.->|Uses| DB
    RecommendationAgent -.->|Uses| DB
    HotelProjectManagerAgent -.->|Uses| DB
    HotelDataAgent -.->|Uses| DB
    ProductCatalogAgent -.->|Uses| DB
```

## Specialist Agents: Tasks & Workflows

- **BrandStandardsBOQAgent**: Generates BOQ from brand standards and past data.
- **BrandBOQExcelExportAgent**: Exports BOQ data to Excel, each area as a separate sheet.
- **RFQOrchestratorAgent**: Creates and manages RFQs (Request for Quotation).
- **ListRFQsAgent**: Lists all RFQs with status and metadata.
- **ListSuppliersAgent**: Lists all registered suppliers/vendors.
- **RecommendationAgent**: Analyzes supplier quotes and recommends the best option.
- **HotelProjectManagerAgent**: Coordinates area agents for OS&E budgeting and BOQ export.
- **HotelDataAgent**: Provides read-only access to OS&E master tables.
- **ProductCatalogAgent**: Fetches and displays products with images and categories.

## Example Workflow

1. User asks for a BOQ for a new hotel.
2. ChatbotAgent detects intent and delegates to AgentOrchestrator.
3. AgentOrchestrator routes to BrandStandardsBOQAgent to generate the BOQ.
4. Result is optionally passed to BrandBOQExcelExportAgent for Excel export.
5. User receives the Excel file or BOQ data in the chat.

---

## Agent Task & Workflow Details (2026-01-03)

### BrandStandardsBOQAgent
- **Purpose:** Generate BOQ from brand standards and past BOQ data.
- **Inputs:** Brand ID, outlet counts (rooms, kitchens, bars, etc.).
- **Workflow:**
  1. Receives brand and outlet info.
  2. Queries standards and historical data.
  3. Calculates quantities per area.
  4. Returns structured BOQ data.

### BrandBOQExcelExportAgent
- **Purpose:** Export BOQ data to Excel (multi-sheet).
- **Inputs:** BOQ data (dict with area-wise breakdown).
- **Workflow:**
  1. Receives BOQ data.
  2. Creates Excel workbook.
  3. Writes each area to a separate sheet.
  4. Returns Excel file (base64 or file path).

### RFQOrchestratorAgent
- **Purpose:** Create and manage RFQs (Request for Quotation).
- **Inputs:** RFQ details, items, suppliers.
- **Workflow:**
  1. Receives RFQ creation request.
  2. Creates RFQ record and items.
  3. Assigns suppliers.
  4. Tracks status and updates.

### ListRFQsAgent
- **Purpose:** List all RFQs with status and metadata.
- **Workflow:**
  1. Queries RFQ table.
  2. Formats and returns list with status, dates, and details.

### ListSuppliersAgent
- **Purpose:** List all registered suppliers/vendors.
- **Workflow:**
  1. Queries supplier/vendor table.
  2. Returns list with verification, ratings, and categories.

### RecommendationAgent
- **Purpose:** Analyze supplier quotes and recommend best option.
- **Workflow:**
  1. Receives RFQ or quote data.
  2. Scores suppliers on price, rating, and other factors.
  3. Returns ranked recommendations and comparison tables.

### HotelProjectManagerAgent
- **Purpose:** Coordinate area agents for OS&E budgeting and BOQ export.
- **Workflow:**
  1. Receives project details.
  2. Delegates to area agents (Room, Kitchen, Bar, etc.).
  3. Aggregates results and triggers export if needed.

### HotelDataAgent
- **Purpose:** Provide read-only access to OS&E master tables.
- **Workflow:**
  1. Receives query intent (e.g., list products, categories).
  2. Runs safe, predefined queries.
  3. Returns data for chat display.

### ProductCatalogAgent
- **Purpose:** Fetch and display products with images and categories.
- **Workflow:**
  1. Receives action (browse, show category, search).
  2. Queries product catalog and images.
  3. Returns product lists, details, and images.

---

*This section auto-generated on 2026-01-03 for agent task and workflow documentation.*

---
