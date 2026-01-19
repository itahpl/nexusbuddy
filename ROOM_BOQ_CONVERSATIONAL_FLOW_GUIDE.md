# Room BOQ Conversational Flow - Implementation Guide

## Overview

This guide documents the enhanced conversational flow for room BOQ generation in Nexus Buddy. The system now provides:

1. **Personalized Greetings** - Welcome users by name and introduce Nexus Buddy
2. **Step-by-Step Information Collection** - Guide users through required BOQ inputs
3. **Intelligent Intent Detection** - Use LLM-based understanding for natural language
4. **Multi-Step State Management** - Preserve conversation context across interactions

## Architecture

### Components

#### 1. RoomBOQInfoCollector (`app/agents/room_boq_info_collector.py`)

**Purpose**: Manages multi-step conversation flow for collecting all required room BOQ information.

**Key Features**:
- 8 collection stages: Hotel Type → Room Count → Room Types → Bathrooms → Bathtubs → Kitchens → Laundry → Review
- Natural language understanding for brands and tiers
- State persistence for conversation continuity
- Comprehensive validation and error handling

**Supported Hotel Types**:

**Tiers**:
- Select/Economy - Budget-friendly hotels
- Premium/Mid-scale - Mid-tier comfort hotels
- Luxury/Top Class - High-end luxury hotels
- Service Apartment - Extended stay facilities

**Brand Chains**:
- **IHG**: Holiday Inn Express, Holiday Inn, Voco, Crown Plaza
- **Marriott**: Westin, JW Marriott, Courtyard, Fairfield, Le Meridien, Four Points
- **Hyatt**: Hyatt Place, Hyatt Centric, Hyatt Regency
- **Hilton**: Spark, Hampton, Garden Inn, DoubleTree
- **Accor**: Novotel, Mercure, Grand Mercure

**Natural Language Mapping**:
```python
# Tier variations recognized:
"economy" → Select
"budget" → Select
"mid scale" / "midscale" / "mid-scale" → Premium
"upscale" → Premium
"luxury" / "high end" / "deluxe" → Luxury
"5 star" → Luxury

# Brand variations recognized:
"Holiday Inn Express" / "hi express" / "hie" → holiday inn express
"Crown Plaza" / "Crowne Plaza" / "cp" → crown plaza
"Le Meridien" / "Le Méridien" → le meridien
... (see code for full list)
```

#### 2. Enhanced Intent Detection (`app/api/v1/endpoints/ai.py`)

**Priority Order**:

0. **Greeting** - Respond to "hello", "good morning", etc. (must be standalone)
1. **Room BOQ Info Collection** - Continue multi-step flow if in progress
2. **Conversational BOQ** - Continue chapter-based BOQ if in progress
3. **Room Generic BOQ** - Direct BOQ with complete info (tier/brand + room counts)
4. **Room BOQ Info Collection (New)** - "I want to create BOQ for rooms" without complete info
5. **Brand Standards BOQ** - Brand mentioned without room counts
6. **Conversational BOQ (New)** - Generic BOQ triggers without specific info
7. **Facility Form** - Explicit form requests
8. **Other intents** - Product catalog, analytics, etc.

**Key Detection Logic**:
```python
# Greeting (Priority 0)
if "hello" or "good morning" in query and len(words) <= 3:
    return "greeting"

# Room BOQ Info Collection (Priority 1 & 4)
if state has "room_boq_collection_state" and not complete:
    return "room_boq_info_collection"

if "boq for room" or "want to create boq" in query:
    if missing brand/tier or missing room counts:
        return "room_boq_info_collection"

# Room Generic BOQ (Priority 3)
if has_boq_keywords and has_numbers and has_room_keywords and (has_brand or has_tier):
    return "room_generic_boq"
```

#### 3. New Handler Functions

**`_handle_greeting(user: User)`**
- Extracts user's first name or full name
- Returns personalized welcome message
- Lists available features and example queries

**`_handle_room_boq_info_collection(query, conversation_id, db, user)`**
- Checks for existing collection state in conversation history
- Initializes or restores `RoomBOQInfoCollector`
- Processes user input through collection stages
- When complete, constructs query and calls `_handle_room_generic_boq`
- Returns text response with next question

## Conversation Flow

### Flow Diagram

```
User: "Good morning"
  ↓
[Greeting Handler]
  ↓
Bot: "Hello {name}! I'm Nexus Buddy... How can I assist you today?"

User: "I want to create a BOQ for rooms"
  ↓
[Intent Detection: room_boq_info_collection]
  ↓
[RoomBOQInfoCollector initialized]
  ↓
Bot: "What kind of hotel? Select/Economy, Premium, Luxury, or Brand..."

User: "Premium"
  ↓
[Stage: hotel_type → room_count]
  ↓
Bot: "Got it! Premium tier. How many rooms?"

User: "150"
  ↓
[Stage: room_count → room_types]
  ↓
Bot: "Perfect! 150 rooms. Please tell me breakdown: King/Single? Queen/Double? Suites?"

User: "100 king, 50 queen"
  ↓
[Stage: room_types → bathrooms]
  ↓
Bot: "Great! ... How many bathrooms per room?"

User: "1"
  ↓
[Stage: bathrooms → bathtubs]
  ↓
Bot: "How many rooms will have bathtubs?"

User: "20"
  ↓
[Stage: bathtubs → kitchens]
  ↓
Bot: "Do you have service apartments or rooms with kitchens?"

User: "10"
  ↓
[Stage: kitchens → laundry]
  ↓
Bot: "Will you have in-house laundry? (Yes/No)"

User: "yes"
  ↓
[Stage: laundry → review]
  ↓
Bot: "✅ Information Summary:
     Hotel Type: Premium Tier
     Total Rooms: 150
     ... 
     Does this look correct?"

User: "yes"
  ↓
[Stage: review → complete]
  ↓
[Constructs query: "generate boq for Premium tier hotel, 150 rooms, 100 king beds, 50 queen beds, 10 service apartments, with laundry"]
  ↓
[Calls _handle_room_generic_boq]
  ↓
Bot: [BOQ with categorized products and calculated quantities]
```

## State Management

### State Structure

```python
class RoomBOQCollectionState(BaseModel):
    current_stage: RoomBOQInfoStage  # Current collection stage
    
    # Hotel Type
    hotel_type: Optional[str]  # "tier" or "brand"
    tier: Optional[str]  # "Select", "Premium", "Luxury"
    chain: Optional[str]  # "Marriott", "IHG", etc.
    brand: Optional[str]  # "Westin", "Holiday Inn", etc.
    
    # Room Info
    total_rooms: Optional[int]
    single_king_rooms: Optional[int]
    double_queen_rooms: Optional[int]
    suite_rooms: Optional[int]
    
    # Facility Info
    bathrooms_per_room: Optional[float]
    bathtub_count: Optional[int]
    service_apartments: Optional[int]
    has_laundry: Optional[bool]
```

### State Persistence

State is stored in `chat_messages.extra_metadata`:
```python
{
    "room_boq_collection_state": {
        "current_stage": "room_types",
        "hotel_type": "tier",
        "tier": "Premium",
        "total_rooms": 150,
        ...
    },
    "current_stage": "room_types",
    "collected_data": {...}
}
```

State restoration:
```python
# Fetch from database
metadata = last_message.extra_metadata
state_data = metadata.get("room_boq_collection_state")

# Reconstruct state
state = RoomBOQCollectionState(**state_data)
collector = RoomBOQInfoCollector(state)
```

## Testing

### Test Script

Run the comprehensive test suite:
```bash
cd d:\AI
python test_room_boq_flow.py
```

**Test Coverage**:
1. **Tier-Based Flow** - Economy hotel with full conversation
2. **Brand-Based Flow** - Marriott Westin hotel
3. **Natural Language Variations** - Various tier/brand expressions
4. **State Persistence** - Save and restore mid-conversation

### Manual Testing

**Test Case 1: Greeting Flow**
```
User: "Good morning"
Expected: Personalized greeting with user's name
```

**Test Case 2: Complete Info (Direct BOQ)**
```
User: "Generate BOQ for 150 rooms luxury hotel, 100 king, 50 queen, 20 service apartments, with laundry"
Expected: Direct to room_generic_boq, skip info collection
```

**Test Case 3: Incomplete Info (Info Collection)**
```
User: "I want to create a BOQ for rooms"
Expected: Start info collection with hotel type question
```

**Test Case 4: Brand Recognition**
```
User: "help me with boq"
Bot: "What kind of hotel..."
User: "Holiday Inn Express"
Expected: Detect IHG chain, Holiday Inn Express brand
```

**Test Case 5: Tier Synonym Recognition**
```
User: "create boq"
Bot: "What kind of hotel..."
User: "mid scale hotel"
Expected: Map to "Premium" tier
```

**Test Case 6: State Continuity**
```
Conversation 1:
User: "create boq for rooms"
Bot: "What kind of hotel..."
User: "luxury"
Bot: "How many rooms?"

[User closes chat and reopens]

Conversation 2 (same conversation_id):
User: "150 rooms"
Expected: Continue from room_count stage
```

## Database Schema

No new tables required. Uses existing:

**chat_conversations**:
- conversation_id (UUID)
- user_id (UUID)
- title (VARCHAR)
- created_at, last_message_at

**chat_messages**:
- message_id (UUID)
- conversation_id (UUID)
- user_id (UUID nullable for assistant)
- role (VARCHAR: 'user' or 'assistant')
- content (TEXT)
- extra_metadata (JSONB) ← **State stored here**
- created_at

**room_genric_products**:
- Used for final BOQ generation
- Tier columns: select_tier, premium_tier, luxury_tier, service_apartment_tier (VARCHAR 'Yes'/'No')
- Brand columns: ihg_*, marriott_*, hyatt_*, hilton_*, accor_* (VARCHAR model numbers)

## Frontend Integration

### Intent Handling

Add to `AIRenderer.jsx`:
```jsx
case "text_response":
  if (responseData.metadata?.is_greeting) {
    // Special rendering for greetings
    return <div className="greeting-message" dangerouslySetInnerHTML={{__html: responseData.response}} />
  }
  if (responseData.metadata?.room_boq_collection_state) {
    // Show progress indicator for collection
    return <RoomBOQCollectionProgress 
      stage={responseData.metadata.current_stage}
      message={responseData.response}
    />
  }
  return <div dangerouslySetInnerHTML={{__html: responseData.response}} />
```

### Optional Progress Component

```jsx
const RoomBOQCollectionProgress = ({stage, message}) => {
  const stages = [
    'hotel_type', 'room_count', 'room_types', 'bathrooms',
    'bathtubs', 'kitchens', 'laundry', 'review'
  ];
  const currentIndex = stages.indexOf(stage);
  const progress = ((currentIndex + 1) / stages.length) * 100;
  
  return (
    <div className="boq-collection">
      <div className="progress-bar">
        <div className="progress-fill" style={{width: `${progress}%`}} />
      </div>
      <p>{message}</p>
    </div>
  );
};
```

## Example Queries

### Greeting Examples
- "Good morning"
- "Hello"
- "Hi there"
- "Greetings"

### Direct BOQ (Complete Info)
- "Generate BOQ for 150 rooms economy hotel, 100 king, 50 queen, with laundry"
- "Create boq for Marriott Westin, 200 rooms, 120 king, 80 queen, 50 bathtubs, 10 service apartments"
- "boq for luxury tier, 100 rooms, 60 single, 40 double, inhouse laundry"

### Info Collection Triggers (Incomplete Info)
- "I want to create a BOQ for rooms"
- "Help me generate room BOQ"
- "Create boq" (generic, no details)
- "I need a boq"
- "Room boq generation"

## Error Handling

**Missing State Recovery**:
- If state restoration fails, restart from hotel_type stage
- User can type 'edit' or 'change' at review stage to restart

**Invalid Input Handling**:
- Unrecognized tier/brand → Re-ask with options list
- Missing numbers → Re-ask with examples
- Malformed room distribution → Re-ask with format example

**Graceful Degradation**:
- If info collection errors out, falls back to conversational_boq flow
- If BOQ generation fails after collection, shows error with collected data summary

## Customization

### Adding New Brands

Edit `RoomBOQInfoCollector.BRAND_MAPPING`:
```python
"new brand name": ["variation1", "variation2", "abbreviation"],
```

Update chain detection in `_process_hotel_type()`:
```python
if standard_brand in ["new brand name"]:
    self.state.chain = "New Chain"
```

### Adding New Tiers

Edit `RoomBOQInfoCollector.TIER_MAPPING`:
```python
"New Tier Name": ["keyword1", "keyword2", "synonym"],
```

Add corresponding column to `room_genric_products` table:
```sql
ALTER TABLE room_genric_products ADD COLUMN new_tier_tier VARCHAR(10);
```

### Modifying Collection Stages

To add a new stage (e.g., "parking spaces"):

1. Add to `RoomBOQInfoStage` enum
2. Add field to `RoomBOQCollectionState`
3. Add `_process_parking()` method to `RoomBOQInfoCollector`
4. Update flow in `process_input()`
5. Update `_build_summary()` to include new field

## Troubleshooting

**Issue**: State not persisting across messages
- **Solution**: Check that `extra_metadata` is being saved to database
- Verify conversation_id is consistent across messages

**Issue**: Brand not recognized
- **Solution**: Check BRAND_MAPPING for variations
- Add logging to see what user input is being processed

**Issue**: Collection stuck in loop
- **Solution**: Check stage transition logic in `process_input()`
- Verify regex patterns are matching user input

**Issue**: BOQ generation fails after collection
- **Solution**: Check constructed query format matches `_handle_room_generic_boq` expectations
- Verify all required fields are collected

## Performance Considerations

- Info collection adds minimal overhead (no LLM calls for stage progression)
- State stored as JSONB in PostgreSQL (efficient querying)
- Each stage validates and advances - no backtracking needed
- Single database query to restore state

## Security Considerations

- User input sanitized before regex processing
- No SQL injection risk (using parameterized queries)
- State data validated against Pydantic models
- No sensitive data stored in collection state

## Future Enhancements

1. **Voice Input Support** - Accept room counts via voice
2. **Autocomplete Suggestions** - Suggest brands based on partial input
3. **Visual Progress Indicator** - Frontend component showing stages
4. **Edit Individual Fields** - Allow editing specific fields without restart
5. **Templates** - Save common configurations (e.g., "150-room economy template")
6. **Multi-Language** - Support for non-English brand names
7. **Validation Rules** - Business rule validation (e.g., max rooms per hotel type)

## Conclusion

The enhanced conversational flow provides a user-friendly, step-by-step approach to room BOQ generation while maintaining the flexibility of direct BOQ generation for users who already have all information. The system intelligently routes queries based on available information and provides a seamless experience across multiple conversation turns.
