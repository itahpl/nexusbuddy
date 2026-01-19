# Database Schema Integration for All Agents

## Overview
All agents in the Nexus Buddy platform now have comprehensive database schema knowledge, enabling them to intelligently query and provide accurate data-driven responses.

## Architecture

### 1. DatabaseSchemaService (Centralized Schema Knowledge)
**Location**: `app/services/database_schema_service.py`

**Responsibilities**:
- Provides complete database schema descriptions
- Gathers real-time statistics (table counts, categories, areas)
- Returns sample data for context
- Generates query patterns and examples
- Supports focused context for specific query types

**Key Methods**:
```python
# Get complete schema context
await get_comprehensive_schema_context(
    include_stats=True,
    include_samples=True,
    tables=None  # or list of specific tables
)

# Get context for specific query type
await get_context_for_query_type("products")  # or "hotels", "rfqs", "inventory", etc.

# Get table relationships
await get_table_relationships()
```

### 2. LLMService Updates
**Location**: `app/services/llm_service.py`

**New Method**: `generate_database_aware_response()`
- Accepts complete database context
- Builds intelligent system prompt with schema knowledge
- Ensures LLM understands database structure
- Provides accurate, data-driven responses

**Usage**:
```python
llm_service = LLMService()
response = await llm_service.generate_database_aware_response(
    user_message="How many products do we have?",
    database_context=db_context,
    additional_instructions="Keep responses concise"
)
```

### 3. BaseAgent Updates
**Location**: `app/agents/base_agent.py`

**New Method**: `get_database_context()`
- Available to ALL agents via inheritance
- Automatically uses DatabaseSchemaService
- Supports query type filtering
- Handles errors gracefully

**New AgentContext Field**: `db` (Database Session)
- All agents now receive db session in context
- Enables on-demand database queries
- Supports real-time data access

**Usage in Any Agent**:
```python
class MyCustomAgent(BaseAgent):
    async def execute(self, context: AgentContext, **kwargs):
        # Get database context
        db_context = await self.get_database_context(context, query_type="products")
        
        # Use with LLM
        llm_service = LLMService()
        response = await llm_service.generate_database_aware_response(
            user_message=user_query,
            database_context=db_context
        )
```

## Database Schema Coverage

### Core Tables Included
1. **User Management**: users, vendors, hotel chains, hotel brands
2. **Products**: products, generic_products, product_categories
3. **Hotel Structure**: hotels, hotel_areas, room_types
4. **Standards**: brand_standards, brand_standard_products
5. **Inventory**: hotel_inventory, par_levels, hotel_room_inventory
6. **Procurement**: rfqs, rfq_items, quotations

### Real-time Statistics Provided
- Total record counts for all tables
- Unique categories in products
- Unique areas/departments
- Active RFQs count
- Verified vendors count
- Sample data from key tables

### Query Patterns Included
The service provides common SQL query patterns for:
- Products by category/area
- Brand standards lookup
- Room inventory queries
- PAR level calculations
- Active RFQ searches
- Vendor product filtering

## Agent-Specific Implementations

### 1. ChatbotAgent
**File**: `app/agents/chatbot_agent.py`

**Method**: `use_llm_brain()`
- Gets comprehensive database context
- Uses database-aware LLM responses
- Provides accurate counts and statistics
- Supports complex multi-table queries

### 2. VoiceAIAgent
**File**: `app/agents/voice_agent.py`

**Method**: `_get_database_context_for_voice()`
- Voice-optimized database context
- Concise responses suitable for speech
- Focuses on products query type
- Additional voice-specific instructions

### 3. ProductCatalogAgent
**File**: `app/agents/product_catalog_agent.py`
- Already has direct database access via `self.db`
- Can augment with schema context when needed
- Supports complex product queries

### 4. Other Agents
All specialist agents inherit from BaseAgent and can use:
```python
db_context = await self.get_database_context(context, query_type="...")
```

## API Endpoint Updates

### AgentContext Creation
All endpoints now pass `db` session to AgentContext:

**Before**:
```python
context = AgentContext(
    user_id=str(current_user.user_id),
    conversation_id=conversation_id
)
```

**After**:
```python
context = AgentContext(
    user_id=str(current_user.user_id),
    conversation_id=conversation_id,
    db=db  # ✅ Database session included
)
```

**Updated Endpoints**:
- `app/api/v1/endpoints/voice.py` (all 3 methods)
- `app/api/v1/endpoints/chat.py` (regular + test endpoints)
- All other endpoints should follow this pattern

## Query Type Categories

The schema service supports focused context for:

| Query Type | Tables Included |
|-----------|----------------|
| `products` | products, generic_products, product_categories, vendors |
| `hotels` | hotels, hotel_chains, hotel_brands, hotel_areas, room_types |
| `rfqs` | rfqs, rfq_items, quotations, hotels, vendors |
| `inventory` | hotel_inventory, par_levels, generic_products, products |
| `brands` | brand_standards, brand_standard_products, hotel_chains, hotel_brands |
| `vendors` | vendors, products, vendor_contacts, vendor_addresses |

## Benefits

### For Users
✅ **Accurate Answers**: LLM has real-time database knowledge
✅ **Data-Driven**: Responses include actual counts and statistics
✅ **Intelligent Queries**: Understands relationships between tables
✅ **Context-Aware**: Knows what data is available

### For Developers
✅ **Centralized**: Single source of truth for database schema
✅ **Reusable**: All agents inherit database awareness
✅ **Maintainable**: Update schema in one place
✅ **Extensible**: Easy to add new tables or query types

### For Voice AI
✅ **Natural Responses**: "We have 150 products across 12 categories"
✅ **Specific Data**: Can reference actual database contents
✅ **Intelligent**: Understands product relationships and hierarchies

## Example Use Cases

### 1. User Asks: "How many products do you have?"
**Without Schema**: "We have various products available"
**With Schema**: "We have 150 products across 12 categories including Linen, Furniture, Electronics, and Amenities"

### 2. User Asks: "What categories are available?"
**Without Schema**: "We have many categories"
**With Schema**: "We have categories like Guest Room Linen, Bathroom Amenities, Kitchen Equipment, Furniture, Electronics, and more. In total, 12 categories with products ranging from towels to TVs"

### 3. User Asks: "Show me bathroom products"
**Without Schema**: Routes to product catalog agent
**With Schema**: "I can show you products in the Bathroom category. We have 23 items including towels, soap dispensers, amenities, and fixtures. Would you like to browse them?"

### 4. User Asks: "What hotel areas do you support?"
**Without Schema**: Generic response
**With Schema**: "We support 15 hotel areas including Guest Rooms, Suites, Kitchen, Restaurant, Bar, SPA, Gym, Pool, Lobby, and more. Each area has specific product requirements"

## Testing

### Test Database Context Retrieval
```python
from app.services.database_schema_service import DatabaseSchemaService
from app.core.database import get_db

db = next(get_db())
schema_service = DatabaseSchemaService(db)
context = await schema_service.get_comprehensive_schema_context()
print(context)
```

### Test Agent Database Awareness
```python
from app.agents.chatbot_agent import ChatbotAgent
from app.agents.base_agent import AgentContext

chatbot = ChatbotAgent(db)
context = AgentContext(user_id="test", db=db)

response = await chatbot.use_llm_brain(
    "How many products do we have?",
    context
)
print(response)
```

## Future Enhancements

1. **Caching**: Cache schema context for performance
2. **Semantic Search**: Add vector search across products
3. **Query Generation**: Auto-generate SQL from natural language
4. **Dynamic Updates**: Reflect schema changes automatically
5. **Custom Views**: Create agent-specific schema views

## Migration Guide

### For Existing Agents
1. Ensure agent receives `db` in `__init__`
2. Use `await self.get_database_context(context)` when needed
3. Pass context with `db` session included
4. Use `llm_service.generate_database_aware_response()` for LLM calls

### For New Agents
```python
class NewAgent(BaseAgent):
    def __init__(self, db: Session):
        super().__init__(
            name="NewAgent",
            description="My new agent",
            db=db  # Optional: if direct queries needed
        )
        self.db = db
    
    async def execute(self, context: AgentContext, **kwargs):
        # Get database context
        db_context = await self.get_database_context(context)
        
        # Use with LLM
        llm_service = LLMService()
        response = await llm_service.generate_database_aware_response(
            user_message=kwargs.get("message"),
            database_context=db_context,
            additional_instructions="Agent-specific instructions here"
        )
        
        return self.format_response(response)
```

## Troubleshooting

### Issue: "Database context unavailable"
**Solution**: Ensure `db` is passed in AgentContext when creating context

### Issue: "No database session available"
**Solution**: Check that agent receives `db` in `__init__` or context has `db` attribute

### Issue: Statistics showing 0
**Solution**: Verify database tables are populated with data

### Issue: LLM responses not using database data
**Solution**: Check that `generate_database_aware_response()` is being used, not `generate_response()`

## Summary

All agents now have **complete database schema knowledge** through:
1. **DatabaseSchemaService** - Centralized schema provider
2. **BaseAgent.get_database_context()** - Universal access method
3. **LLMService.generate_database_aware_response()** - Intelligent LLM integration
4. **AgentContext.db** - Database session availability

This ensures all agents can provide **accurate, data-driven, intelligent responses** based on real-time database contents.
