# AI Conversational Interface

## Overview

A full-screen conversational AI experience that renders structured responses as rich UI components instead of traditional chat bubbles.

## Architecture

### Backend (`/api/v1/ai/respond`)

**Endpoint:** `POST /api/v1/ai/respond`

**Request:**
```json
{
  "query": "show me room products",
  "context": {}  // optional
}
```

**Response Format:**
```json
{
  "intent": "product_listing",
  "title": "Room Products",
  "data": {
    "products": [...],
    "total": 25,
    "filter": "room"
  },
  "metadata": {
    "query": "show me room products",
    "timestamp": "2025-12-20"
  }
}
```

### Supported Intents

| Intent | Description | Data Structure |
|--------|-------------|----------------|
| `product_listing` | Grid view of products | `{ products: [], total: number, filter?: string }` |
| `table_data` | Tabular data display | `{ headers: [], rows: [], total: number }` |
| `faq_section` | Interactive FAQ | `{ faqs: [{question, answer}] }` |
| `article_page` | Long-form content | `{ content: string, sections?: [] }` |
| `comparison_view` | Side-by-side comparison | `{ items: [{name, features, price_range}] }` |
| `text_response` | Simple text response | `{ content: string }` |

### Frontend Components

**Location:** `src/components/ai/`

- **AIRenderer.jsx** - Central router that maps intents to components
- **ProductListing.jsx** - Grid view for products
- **ArticlePage.jsx** - Rich article/guide renderer
- **FAQSection.jsx** - Expandable FAQ list
- **TableData.jsx** - Data table with export options
- **ComparisonView.jsx** - Side-by-side comparison cards
- **TextResponse.jsx** - Simple text display

**Main Page:** `src/pages/AIConversational.jsx`

## Features

### 1. Full-Screen Experience
- No chat bubbles or conversation history
- Each response uses the entire viewport
- Clean, focused UX

### 2. Structured Responses
- Backend always returns JSON (never HTML)
- Frontend decides how to render based on intent
- Consistent, predictable format

### 3. Rich UI Components
- Product grids with hover effects
- Interactive FAQs
- Comparison tables
- Article pages with proper typography
- Data tables with export options

### 4. Smart Intent Detection
- Rule-based keyword matching
- Automatic query analysis
- Database-backed responses for products/categories
- LLM fallback for complex queries

## Usage Examples

### Query: "show me room products"
**Intent:** `product_listing`  
**Result:** Grid of room-related products with category badges

### Query: "create excel boq for 20 rooms and 1 kitchen"
**Intent:** Delegates to existing BOQ agent  
**Result:** Excel file download (uses existing hotel opening agents)

### Query: "show me product categories"
**Intent:** `table_data`  
**Result:** Table of categories with level hierarchy

### Query: "help me understand PAR levels"
**Intent:** `article_page`  
**Result:** Full-screen article explaining PAR levels

### Query: "compare budget levels"
**Intent:** `comparison_view`  
**Result:** Side-by-side comparison of budget/mid/premium options

## Integration with Existing System

### Coexistence with Chat
- Traditional chat still available at `/chat`
- AI Conversational at `/ai`
- Both use same backend authentication
- Both can access same data (products, categories, etc.)

### Database Queries
The AI endpoint intelligently queries real tables:
- `generic_products` for product listings
- `product_categories` for category data
- `hotel_areas` for area information
- Filters by category, level, etc.

### Agent Integration
- Can still trigger hotel opening BOQ agents
- Can delegate to RFQ orchestrator
- Reuses existing `LLMService` for text generation

## API Routes

```
POST /api/v1/ai/respond      # Main AI conversational endpoint
POST /api/v1/chat/message    # Traditional chat (existing)
POST /api/v1/chat/test       # Chat test endpoint (existing)
```

## Navigation

Access via:
- Top navigation bar: "AI Assistant" (Sparkles icon)
- Direct URL: `http://localhost:5173/ai`
- Quick actions from welcome screen

## Styling

- Uses Tailwind CSS
- Gradient backgrounds per intent type
- Hover effects and transitions
- Responsive grid layouts
- Mobile-friendly

## Example Queries to Try

```
"show me room products"
"list generic products in crockery category"
"show me product categories level 1"
"create excel boq for 20 rooms and 1 kitchen"
"help me understand PAR levels"
"show me frequently asked questions"
"compare budget levels"
"what are hotel areas"
```

## Development

### Adding New Intent Types

1. Add intent handler in `app/api/v1/endpoints/ai.py`:
```python
async def _handle_my_intent(query: str, db: Session) -> AIResponse:
    return AIResponse(
        intent="my_intent",
        title="My Title",
        data={"key": "value"}
    )
```

2. Create React component in `src/components/ai/MyIntent.jsx`

3. Add case to `AIRenderer.jsx`:
```jsx
case 'my_intent':
  return <MyIntent title={title} data={data} />;
```

4. Update `_detect_intent` in backend to recognize keywords

## Future Enhancements

- [ ] Voice input support
- [ ] Export responses to PDF
- [ ] Share responses via link
- [ ] Response history sidebar
- [ ] Multi-step workflows (wizard-style)
- [ ] Real-time data updates
- [ ] Collaborative features
- [ ] Mobile app version
