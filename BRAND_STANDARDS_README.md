# Brand Standards & BOQ Generation System

## Overview

The brand standards system allows you to store historical BOQ (Bill of Quantities) data for hotel brands and automatically generate new hotel opening BOQs based on outlet counts.

## Database Changes

### Migration Applied ✅

Added the following columns to `hotel_brands` table:
- `tenant_id` - UUID reference to tenants table
- `is_active` - Boolean flag (default: true)
- `updated_at` - Timestamp for tracking updates
- **`standards`** - JSONB column for storing past BOQ data

### Standards Data Structure

```json
{
  "sheets": [
    {
      "area_name": "Guest Room",
      "area_code": "GUEST_ROOM",
      "room_type": "Deluxe King",  // Optional
      "products": [
        {
          "product_name": "Bed Sheet Set",
          "model_no": "BS-K-300TC",
          "specification": "300 TC Egyptian Cotton, White, King",
          "unit": "set",
          "quantity_per_outlet": 3,
          "unit_price": 2500,
          "brand": "Welspun",
          "category": "Linen"
        }
      ]
    }
  ],
  "metadata": {
    "source_hotel": "Taj Palace Mumbai",
    "total_rooms": 300,
    "star_rating": 5,
    "last_updated": "2024-12-27"
  }
}
```

## New AI Agents

### 1. BrandStandardsBOQAgent

Generates BOQ from brand standards based on outlet counts.

**Usage in Chat:**
```
"Generate BOQ for Taj brand with 150 rooms, 2 kitchens, 1 bar"
"Create BOQ for Marriott hotel opening with 200 rooms"
"Generate budget using Taj standards"
```

**Agent Logic:**
- Fetches brand standards from database
- Multiplies `quantity_per_outlet` × outlet count
- Calculates total cost for each product
- Returns detailed BOQ with area-wise breakdown

### 2. BrandStandardsSearchAgent

Search and list brands with standards data.

**Usage in Chat:**
```
"Show all brands"
"List brands with standards"
"Search for Taj brand standards"
```

## API Endpoints

### Brand Management

```
GET  /api/v1/brands/chains
     List all hotel chains

GET  /api/v1/brands/chains/{chain_id}/brands
     List brands for a specific chain

GET  /api/v1/brands/all
     List all brands with chain info
     Query params: ?is_active=true&has_standards=true

GET  /api/v1/brands/{brand_id}
     Get detailed brand information

GET  /api/v1/brands/{brand_id}/standards
     Get complete brand standards (BOQ data)

PUT  /api/v1/brands/{brand_id}/standards
     Update/seed brand standards
```

### Example: Upload Standards

```bash
curl -X PUT http://localhost:8000/api/v1/brands/{brand_id}/standards \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "standards": {
      "sheets": [...],
      "metadata": {...}
    }
  }'
```

## Seeding Brand Standards

### Step 1: Run Migration

```bash
cd d:\AI
python add_brand_standards_column.py
```

### Step 2: Import Chains & Brands

Import your hotel chains and brands CSV data using the admin import endpoint.

### Step 3: Seed Standards Data

Use the provided script to upload BOQ data:

```bash
python seed_brand_standards.py
```

**Or manually via API:**

1. Get your JWT token by logging in
2. List brands to find brand_id: `GET /api/v1/brands/all`
3. Upload standards: `PUT /api/v1/brands/{brand_id}/standards`

### Step 4: Extract BOQ from Past Files

You mentioned you're extracting data from past BOQs. The structure to follow:

**For each area (Kitchen, Bar, Room, etc.):**
```python
{
    "area_name": "Kitchen",
    "area_code": "KITCHEN",
    "products": [
        {
            "product_name": "...",
            "model_no": "...",
            "specification": "...",
            "unit": "piece",
            "quantity_per_outlet": 5,  # How many per kitchen
            "unit_price": 18000,
            "brand": "...",
            "category": "..."
        }
    ]
}
```

## Testing the System

### 1. Via Chat Interface

Once you seed the data:

```
User: "Generate BOQ for Taj brand with 150 rooms, 2 kitchens, 1 bar"

AI Response:
- Fetches Taj brand standards
- Calculates: 150 rooms × products_per_room
- Calculates: 2 kitchens × products_per_kitchen  
- Calculates: 1 bar × products_per_bar
- Returns complete BOQ with total cost
```

### 2. Via API

```bash
# List brands
curl http://localhost:8000/api/v1/brands/all \
  -H "Authorization: Bearer TOKEN"

# Get brand standards
curl http://localhost:8000/api/v1/brands/{brand_id}/standards \
  -H "Authorization: Bearer TOKEN"
```

## Chat Intent Recognition

The chatbot now recognizes these patterns:

- "Generate BOQ for Taj/Marriott/IHG..."
- "Create BOQ from brand standards"
- "New hotel opening for 150 rooms Taj"
- "Show all brands"
- "List brands with standards"

## Agent Orchestrator Updates

New intents added:
- `generate_brand_boq` → Routes to BrandStandardsBOQAgent
- `search_brand_standards` → Routes to BrandStandardsSearchAgent
- `list_brands` → Routes to BrandStandardsSearchAgent

## Data Flow

```
1. User Query
   ↓
2. ChatbotAgent (Pattern matching)
   ↓
3. AgentOrchestrator (Routes to BrandStandardsBOQAgent)
   ↓
4. BrandStandardsBOQAgent
   - Fetches standards from DB
   - Multiplies by outlet counts
   - Calculates totals
   ↓
5. Returns structured BOQ data
   ↓
6. Frontend displays rich UI
```

## Example BOQ Output

```json
{
  "brand_name": "Taj Hotels",
  "brand_category": "luxury",
  "outlets": {
    "rooms": 150,
    "kitchens": 2,
    "bars": 1
  },
  "sheets": [
    {
      "area_name": "Guest Room - Deluxe King",
      "outlet_count": 150,
      "products": [
        {
          "product_name": "Bed Sheet Set",
          "quantity_per_outlet": 3,
          "total_quantity": 450,
          "unit_price": 2500,
          "total_price": 1125000
        }
      ],
      "subtotal": 15750000
    },
    {
      "area_name": "Kitchen",
      "outlet_count": 2,
      "products": [...],
      "subtotal": 850000
    }
  ],
  "summary": {
    "total_cost": 16600000,
    "total_items": 45,
    "total_sheets": 3,
    "currency": "INR"
  }
}
```

## Next Steps

1. ✅ Database migration completed
2. ✅ AI agents created
3. ✅ API endpoints added
4. ✅ Orchestrator updated
5. 🔄 **YOU ARE HERE** - Extract BOQ data from past files
6. ⏳ Seed standards data for each brand
7. ⏳ Test BOQ generation via chat

## Files Modified

- `app/models/hotel.py` - Added standards JSONB column
- `app/agents/brand_standards_agent.py` - NEW agent
- `app/agents/orchestrator.py` - Added brand agents
- `app/agents/chatbot_agent.py` - Added intent patterns
- `app/api/v1/endpoints/brands.py` - NEW API endpoints
- `app/api/v1/router.py` - Registered brands router
- `add_brand_standards_column.py` - Migration script
- `seed_brand_standards.py` - Sample seeding script

## Questions?

- The standards column uses JSONB for flexibility
- Each area has products with `quantity_per_outlet`
- Agent multiplies outlet count × quantity_per_outlet
- Room types can have separate sheets for different room categories
- Metadata stores source hotel info for reference

Ready to seed your brand data! 🚀
