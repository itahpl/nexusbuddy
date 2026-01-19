# Conversational BOQ - Component Architecture

## Visual Component Tree

```
┌─────────────────────────────────────────────────────────────┐
│                        Chat Interface                        │
│                     (Parent Component)                       │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ├─ User sends: "create boq for new hotel"
                         │
                         ↓
┌─────────────────────────────────────────────────────────────┐
│                        AIRenderer                            │
│             (Intent Router & Component Selector)             │
│                                                              │
│  Switch (intent):                                            │
│    case 'conversational_boq':                                │
│      → <ConversationalBOQ />                                 │
│    case 'brand_boq':                                         │
│      → <BOQSheetsDisplay />                                  │
│    case 'hotel_facility_form':                               │
│      → <HotelFacilityForm />                                 │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ↓
┌─────────────────────────────────────────────────────────────┐
│                   ConversationalBOQ                          │
│                  (Main Orchestrator)                         │
│                                                              │
│  Props: { data, onSendMessage }                              │
│                                                              │
│  Renders based on ui_type:                                  │
│    - "welcome" → Welcome Screen                              │
│    - "question_card" → Question Flow                         │
│    - "summary_card" → Review Screen                          │
│    - "final_boq" → BOQ Presentation                          │
└────────────────────────┬────────────────────────────────────┘
                         │
         ┌───────────────┴───────────────┬─────────────────────┐
         │                               │                     │
         ↓                               ↓                     ↓
┌──────────────────┐          ┌──────────────────┐  ┌──────────────────┐
│   ProgressBar    │          │   QuestionCard   │  │CollectedDataSide │
│                  │          │                  │  │      bar         │
│ Shows 6 chapters │          │ Dynamic question │  │                  │
│ with completion  │          │ display based on │  │ Real-time data   │
│ status           │          │ question_type    │  │ summary sidebar  │
└──────────────────┘          └────────┬─────────┘  └──────────────────┘
                                       │
               ┌───────────────────────┼───────────────────────┐
               │                       │                       │
               ↓                       ↓                       ↓
     ┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
     │ OptionsButtons  │    │   TextInput     │    │SearchableSelect │
     │                 │    │                 │    │                 │
     │ single_choice   │    │ text / number   │    │ Brand selection │
     │ multiple_choice │    │ with ranges     │    │ with search     │
     └─────────────────┘    └─────────────────┘    └─────────────────┘


┌─────────────────────────────────────────────────────────────┐
│                    ReviewSummary                             │
│              (Final Confirmation Screen)                     │
│                                                              │
│  Shows all collected data in 4 sections:                    │
│    1. Hotel DNA (emerald border)                             │
│    2. Scale & Capacity (blue border)                         │
│    3. F&B Story (orange border)                              │
│    4. Budget & Positioning (purple border)                   │
│                                                              │
│  Actions: [Edit Details] [Generate BOQ]                     │
└─────────────────────────────────────────────────────────────┘


┌─────────────────────────────────────────────────────────────┐
│                 FinalBOQPresentation                         │
│                 (Success & Download)                         │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │ Success Header: "Your BOQ is Ready! 🎉"            │    │
│  └────────────────────────────────────────────────────┘    │
│                                                              │
│  ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐                       │
│  │ 150  │ │ 2500 │ │ $500K│ │  12  │                       │
│  │ Prod │ │ Qty  │ │Budget│ │ Cat  │                       │
│  └──────┘ └──────┘ └──────┘ └──────┘                       │
│                                                              │
│  [Download Excel BOQ] [Revise Details]                      │
│                                                              │
│  ┌─────────────────────────────────────────────────────┐   │
│  │ ▼ Crockery & Glassware (25 products)               │   │
│  │ ┌─────────────────────────────────────────────────┐ │   │
│  │ │ Product │ PAR │ Qty │ Explanation              │ │   │
│  │ ├─────────┼─────┼─────┼──────────────────────────┤ │   │
│  │ │ Plates  │ 3.5 │ 350 │ 3.5x PAR for 100 covers │ │   │
│  │ └─────────┴─────┴─────┴──────────────────────────┘ │   │
│  └─────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

---

## Data Flow Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Backend (FastAPI)                        │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │         ConversationalBOQAgent                     │    │
│  │                                                    │    │
│  │  1. Load conversation_state from DB               │    │
│  │  2. Process user response                         │    │
│  │  3. Extract entities                              │    │
│  │  4. Validate & store data                         │    │
│  │  5. Get next question from flow                   │    │
│  │  6. Save state to DB                              │    │
│  │  7. Return structured JSON                        │    │
│  └────────────────────────────────────────────────────┘    │
│                            │                                 │
│                            ↓                                 │
│  ┌────────────────────────────────────────────────────┐    │
│  │     POST /api/v1/ai/respond                        │    │
│  │     {                                              │    │
│  │       "intent": "conversational_boq",              │    │
│  │       "data": {                                    │    │
│  │         "conversation_state": {...},               │    │
│  │         "question": "...",                          │    │
│  │         "question_type": "single_choice",          │    │
│  │         "options": [...],                           │    │
│  │         "progress": {...},                          │    │
│  │         "collected_summary": {...},                │    │
│  │         "ui_type": "question_card"                 │    │
│  │       }                                            │    │
│  │     }                                              │    │
│  └────────────────────────────────────────────────────┘    │
└─────────────────────────┬───────────────────────────────────┘
                          │ HTTP Response
                          │
                          ↓
┌─────────────────────────────────────────────────────────────┐
│                   Frontend (React)                           │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │         Chat Component                             │    │
│  │                                                    │    │
│  │  1. Receives API response                         │    │
│  │  2. Passes to AIRenderer                          │    │
│  └───────────────────────┬────────────────────────────┘    │
│                          │                                   │
│                          ↓                                   │
│  ┌────────────────────────────────────────────────────┐    │
│  │         AIRenderer                                 │    │
│  │                                                    │    │
│  │  Routes based on intent:                          │    │
│  │  - conversational_boq → ConversationalBOQ         │    │
│  │  - brand_boq → BOQSheetsDisplay                   │    │
│  │  - etc.                                           │    │
│  └───────────────────────┬────────────────────────────┘    │
│                          │                                   │
│                          ↓                                   │
│  ┌────────────────────────────────────────────────────┐    │
│  │     ConversationalBOQ Component                    │    │
│  │                                                    │    │
│  │  State:                                           │    │
│  │  - userInput                                      │    │
│  │  - isSubmitting                                   │    │
│  │                                                    │    │
│  │  Functions:                                       │    │
│  │  - handleSubmit(response)                         │    │
│  │  - handleBack()                                   │    │
│  │  - handleSkip()                                   │    │
│  └───────────────────────┬────────────────────────────┘    │
│                          │                                   │
│          ┌───────────────┴───────────────┐                 │
│          │                               │                 │
│          ↓                               ↓                 │
│  ┌────────────────┐            ┌────────────────┐          │
│  │ QuestionCard   │            │CollectedData   │          │
│  │                │            │   Sidebar      │          │
│  │ - Renders UI   │            │                │          │
│  │ - Handles      │            │ - Shows data   │          │
│  │   selection    │            │ - Updates live │          │
│  │ - Calls        │            │                │          │
│  │   onSubmit()   │            │                │          │
│  └────────────────┘            └────────────────┘          │
│          │                                                   │
│          │ User clicks option: "Resort"                     │
│          │                                                   │
│          ↓                                                   │
│  onSendMessage("Resort")                                    │
│          │                                                   │
└──────────┼───────────────────────────────────────────────────┘
           │
           ↓
    POST /api/v1/ai/respond
    { "query": "Resort", "conversation_id": "uuid" }
           │
           │ (Loop continues)
           ↓
```

---

## State Management Flow

```
┌─────────────────────────────────────────────────────────────┐
│              Database (PostgreSQL)                           │
│                                                              │
│  chat_messages table:                                        │
│  ┌────────────────────────────────────────────────────┐    │
│  │ id              │ UUID                             │    │
│  │ conversation_id │ UUID                             │    │
│  │ role            │ 'user' | 'assistant'            │    │
│  │ content         │ TEXT                             │    │
│  │ conversation_state │ JSONB ← New column!          │    │
│  │   {                                               │    │
│  │     "current_chapter": "hotel_dna",               │    │
│  │     "current_step": "q2_star_rating",             │    │
│  │     "collected_data": {                           │    │
│  │       "hotel_type": "Resort",                     │    │
│  │       "star_rating": 5,                           │    │
│  │       "brand_id": "uuid",                         │    │
│  │       "brand_name": "Taj Hotels",                 │    │
│  │       ...30+ fields                               │    │
│  │     },                                            │    │
│  │     "progress": {                                 │    │
│  │       "total_chapters": 6,                        │    │
│  │       "completed_chapters": 0,                    │    │
│  │       "percentage": 10                            │    │
│  │     }                                             │    │
│  │   }                                               │    │
│  └────────────────────────────────────────────────────┘    │
│                                                              │
│  Indexes:                                                    │
│  - idx_chat_messages_conversation_state (GIN on JSONB)      │
│  - idx_chat_messages_conv_role (conversation_id, role)      │
└─────────────────────────────────────────────────────────────┘
          ↑                                    ↓
          │                                    │
    Load State                           Save State
          │                                    │
┌─────────┴────────────────────────────────────┴─────────────┐
│              ConversationalBOQAgent                          │
│                                                              │
│  get_conversation_state(conversation_id):                   │
│    1. Query chat_messages WHERE conversation_id            │
│    2. ORDER BY created_at DESC LIMIT 1                     │
│    3. Parse conversation_state JSONB                       │
│    4. Return ConversationState object                      │
│                                                              │
│  save_conversation_state(conversation_id, state):           │
│    1. Serialize ConversationState to JSONB                 │
│    2. INSERT chat_messages with conversation_state         │
│    3. Commit transaction                                   │
└─────────────────────────────────────────────────────────────┘
```

---

## Question Type Routing

```
┌─────────────────────────────────────────────────────────────┐
│                    QuestionCard Component                    │
│                                                              │
│  Props: { questionType, options, onSubmit }                 │
│                                                              │
│  Switch (questionType):                                      │
└─────────────────────────────────────────────────────────────┘
          │
          ├─ questionType === "single_choice"
          │     ↓
          │  ┌────────────────────────────────────────┐
          │  │     <OptionsButtons                    │
          │  │       multiSelect={false}              │
          │  │       onSelect={(value) => {           │
          │  │         onSubmit(value)  // Auto-submit│
          │  │       }}                               │
          │  │     />                                 │
          │  └────────────────────────────────────────┘
          │
          ├─ questionType === "multiple_choice"
          │     ↓
          │  ┌────────────────────────────────────────┐
          │  │     <OptionsButtons                    │
          │  │       multiSelect={true}               │
          │  │       selectedOptions={[...]}          │
          │  │       onSelect={toggleSelection}       │
          │  │     />                                 │
          │  │     <button onClick={submitMultiple}>  │
          │  │       Continue (3 selected)            │
          │  │     </button>                          │
          │  └────────────────────────────────────────┘
          │
          ├─ questionType === "number"
          │     ↓
          │  ┌────────────────────────────────────────┐
          │  │     <TextInput                         │
          │  │       type="number"                    │
          │  │       value={userInput}                │
          │  │       onChange={setUserInput}          │
          │  │       placeholder="Enter number..."    │
          │  │     />                                 │
          │  │     <button type="submit">Continue</button>│
          │  │     Helper: "You can enter range 100-150"│
          │  └────────────────────────────────────────┘
          │
          ├─ questionType === "text"
          │     ↓
          │  ┌────────────────────────────────────────┐
          │  │     <TextInput                         │
          │  │       type="text"                      │
          │  │       value={userInput}                │
          │  │       placeholder="Type answer..."     │
          │  │     />                                 │
          │  │     <button type="submit">Continue</button>│
          │  └────────────────────────────────────────┘
          │
          └─ questionType === "searchable_select"
                ↓
             ┌────────────────────────────────────────┐
             │     <SearchableSelect                  │
             │       options={brands}                 │
             │       onSelect={onSubmit}              │
             │       placeholder="Search brands..."   │
             │     />                                 │
             │     - Real-time search filtering       │
             │     - Dropdown with scroll             │
             │     - Auto-submit on select            │
             └────────────────────────────────────────┘
```

---

## Progress Tracking Logic

```
┌─────────────────────────────────────────────────────────────┐
│                      Backend Logic                           │
│              (app/models/conversation_state.py)              │
│                                                              │
│  ConversationProgress class:                                 │
│                                                              │
│  @property                                                   │
│  def percentage(self) -> int:                                │
│      if self.total_chapters == 0:                            │
│          return 0                                            │
│                                                              │
│      # Calculate based on completed chapters                 │
│      base = (self.completed_chapters / self.total_chapters)  │
│            * 100                                             │
│                                                              │
│      # Add progress within current chapter                   │
│      if current_step:                                        │
│          steps_in_chapter = len(chapter.questions)           │
│          current_step_index = ...                            │
│          chapter_progress = (current_step_index /            │
│                             steps_in_chapter)                │
│          base += (chapter_progress / total_chapters) * 100   │
│                                                              │
│      return int(base)                                        │
└─────────────────────────────────────────────────────────────┘
          │
          │ Sent to frontend in every response
          │
          ↓
┌─────────────────────────────────────────────────────────────┐
│                    Frontend Display                          │
│               (ProgressBar component)                        │
│                                                              │
│  <div className="h-2 bg-gray-200 rounded-full">             │
│    <div                                                      │
│      className="h-full bg-gradient-to-r from-emerald-500..."│
│      style={{ width: `${percentage}%` }}                    │
│    />                                                        │
│  </div>                                                      │
│                                                              │
│  Transition: smooth width animation over 500ms              │
└─────────────────────────────────────────────────────────────┘
```

---

## Component Responsibilities Matrix

| Component | Purpose | State | API Calls | Sub-Components |
|-----------|---------|-------|-----------|----------------|
| **ConversationalBOQ** | Orchestrator | userInput, isSubmitting | ✓ (via onSendMessage) | All below |
| **ProgressBar** | Progress display | None (stateless) | ✗ | None |
| **QuestionCard** | Question renderer | selectedOptions | ✗ | OptionsButtons, TextInput, SearchableSelect |
| **OptionsButtons** | Option grid | None | ✗ | None |
| **TextInput** | Input field | None (controlled) | ✗ | None |
| **SearchableSelect** | Dropdown | searchTerm, isOpen | ✗ | None |
| **CollectedDataSidebar** | Data summary | None (stateless) | ✗ | None |
| **ReviewSummary** | Confirmation | None | ✗ | None |
| **FinalBOQPresentation** | BOQ display | expandedCategories | ✗ | None |

---

## Styling Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                   TailwindCSS Utilities                      │
│                                                              │
│  Color Palette:                                              │
│  - emerald-50 → emerald-900 (primary)                        │
│  - teal-50 → teal-900 (primary accent)                       │
│  - blue-50 → blue-900 (info)                                 │
│  - gray-50 → gray-900 (neutral)                              │
│  - green-500 (success)                                       │
│  - yellow-500 (warning)                                      │
│                                                              │
│  Layout:                                                     │
│  - Container: max-w-7xl mx-auto                              │
│  - Grid: grid-cols-1 lg:grid-cols-3                          │
│  - Flex: flex items-center justify-between                   │
│                                                              │
│  Spacing:                                                    │
│  - Padding: p-4, p-6, p-8                                    │
│  - Margin: mb-4, mb-6, mb-8                                  │
│  - Gap: gap-3, gap-4, gap-6                                  │
│                                                              │
│  Typography:                                                 │
│  - text-xs, text-sm, text-base, text-lg, text-xl, text-2xl  │
│  - font-normal, font-medium, font-semibold, font-bold        │
│                                                              │
│  Effects:                                                    │
│  - shadow-sm, shadow-md, shadow-lg, shadow-xl, shadow-2xl   │
│  - rounded-lg, rounded-xl, rounded-2xl                       │
│  - transition-all duration-200                               │
│  - hover:scale-105, hover:shadow-xl                          │
└─────────────────────────────────────────────────────────────┘
```

---

## Error Handling Strategy

```
┌─────────────────────────────────────────────────────────────┐
│                     Error Scenarios                          │
└─────────────────────────────────────────────────────────────┘

1. Network Error (500, timeout):
   ┌────────────────────────────────────────────────────┐
   │  try {                                             │
   │    await onSendMessage(response);                  │
   │  } catch (error) {                                 │
   │    console.error('Error submitting:', error);      │
   │    // Show error toast/message                     │
   │    // Keep current state (don't advance)           │
   │  } finally {                                       │
   │    setIsSubmitting(false);                         │
   │  }                                                 │
   └────────────────────────────────────────────────────┘

2. Invalid Response (malformed JSON):
   ┌────────────────────────────────────────────────────┐
   │  if (!response || !response.intent) {              │
   │    return <ErrorFallback />;                       │
   │  }                                                 │
   └────────────────────────────────────────────────────┘

3. Missing Required Data:
   ┌────────────────────────────────────────────────────┐
   │  const {                                           │
   │    question = "Loading...",                        │
   │    options = [],                                   │
   │    progress = null                                 │
   │  } = data;                                         │
   └────────────────────────────────────────────────────┘

4. User Abandonment (timeout):
   ┌────────────────────────────────────────────────────┐
   │  Backend detects no activity for 30 minutes        │
   │  Marks conversation as "abandoned"                 │
   │  Next message: restart from welcome                │
   └────────────────────────────────────────────────────┘
```

---

This architecture ensures:
- ✅ Clear separation of concerns
- ✅ Unidirectional data flow
- ✅ Stateless UI components
- ✅ Centralized state management (backend)
- ✅ Responsive and accessible design
- ✅ Easy to test and maintain
