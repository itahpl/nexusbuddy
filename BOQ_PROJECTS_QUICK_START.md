# BOQ Projects - Quick Start Guide

## 🚀 Getting Started (5 Minutes)

### 1. Run Database Migration
```bash
cd d:\AI\nexus-buddy-backend
python run_boq_migration.py
```
**Expected output:** ✅ Migration completed! with 3 tables created

### 2. Verify Tables Created
```bash
# Use your PostgreSQL client or psql
psql -d nexus_buddy -c "SELECT COUNT(*) FROM boq_projects;"
```

### 3. Start Backend
```bash
cd d:\AI\nexus-buddy-backend
python main.py
```
**Check:** Server running on http://localhost:8000

### 4. Start Frontend
```bash
cd d:\AI\nexus-buddy-frontend
npm run dev
```
**Check:** Frontend running on http://localhost:5173

### 5. Test It!
1. Login to the app
2. Navigate to BOQ section
3. Start answering questions
4. Watch for auto-save indicator (top right of progress bar)
5. Close browser after 3-4 questions
6. Reopen and check dashboard - project should be there!

---

## 📝 Key Features Explained

### Auto-Save System
**Triggers:**
- ✅ Every 3 questions answered
- ✅ When progress > 20%
- ✅ Every 30 seconds (background timer)
- ✅ Manual save button click

**Visual Feedback:**
```
⏰ Saving...       → Blue spinning clock
✅ Saved          → Green checkmark (2s)
❌ Save failed    → Red alert (3s)
🕐 Last saved     → Gray timestamp when idle
```

**Code Location:**
- Frontend: `ConversationalBOQ.jsx` lines 170-220
- Store: `boqProjectStore.js` - `autoSaveProject()` method
- API: `/api/v1/boq-projects/auto-save` endpoint

### Smart Project Naming
Projects are auto-named based on collected data:

**Formula:**
```
[Brand/Chain] + [City] + [Rating]★ + [Rooms] Rooms

Examples:
✅ "Marriott Mumbai 5★ - 250 Rooms"
✅ "Holiday Inn London - 150 Rooms"  
✅ "Luxury Resort Dubai 5★"
✅ "Hotel Project" (fallback)
```

**Code Location:**
- Backend: `boq_project_service.py` - `_generate_project_name()` method

### Project Status Workflow
```
draft → in_progress → review → completed → archived
```

| Status | When | Color |
|--------|------|-------|
| draft | Project created, no answers yet | Gray |
| in_progress | First answer submitted | Blue |
| review | All questions answered (100%) | Yellow |
| completed | User confirmed final BOQ | Green |
| archived | User archived/deleted | Light gray |

---

## 🎯 Common Tasks

### Add New Auto-Save Trigger Point
**File:** `ConversationalBOQ.jsx`

```javascript
// After specific action (e.g., outlet configuration):
if (field_id === 'outlets_configuration') {
    await handleAutoSave();
}
```

### Modify Auto-Save Frequency
**File:** `boqProjectStore.js`

```javascript
// Change from 30s to 60s:
startAutoSave: (conversationId, getStateCallback) => {
    const interval = setInterval(async () => {
        // ... existing code ...
    }, 60000); // Changed from 30000 to 60000
}
```

### Add Custom Field to Search
**Step 1:** Add to database denormalized fields  
**File:** `migration_boq_projects.sql`
```sql
ALTER TABLE boq_projects ADD COLUMN property_type VARCHAR(100);
```

**Step 2:** Extract in service  
**File:** `boq_project_service.py`
```python
def _extract_denormalized_fields(self, collected_data: dict) -> dict:
    return {
        # ... existing fields ...
        "property_type": collected_data.get("property_type"),
    }
```

**Step 3:** Add to schema  
**File:** `boq_project.py` (schemas)
```python
class BOQProjectSummary(BaseModel):
    # ... existing fields ...
    property_type: Optional[str] = None
```

### Add Filter to Frontend
**File:** `BOQProjectsList.jsx`

```javascript
// Add filter button:
<button
    onClick={() => setFilters({ property_type: 'resort' })}
    className={/* ... */}
>
    Resorts Only
</button>
```

---

## 🔍 Debugging Guide

### Auto-Save Not Working?
**Check 1:** Console logs
```javascript
// In ConversationalBOQ.jsx, add:
console.log('Auto-save triggered:', {
    conversationState: conversation_state,
    collectedData: collected_summary,
    progress: progress
});
```

**Check 2:** Network tab
- Look for POST to `/api/v1/boq-projects/auto-save`
- Status should be 200 or 201
- Response should include `project_id`

**Check 3:** Store state
```javascript
// In browser console:
window.useBOQProjectStore.getState()
// Check: saveStatus, lastSaved, currentProject
```

### Projects Not Showing in List?
**Check 1:** User authentication
```javascript
// Verify token in localStorage:
localStorage.getItem('nexus-auth-storage')
```

**Check 2:** Database query
```sql
-- Check if projects exist for user:
SELECT project_id, project_name, status, user_id 
FROM boq_projects 
WHERE user_id = 'YOUR_USER_ID';
```

**Check 3:** API response
```bash
# Test endpoint directly:
curl http://localhost:8000/api/v1/boq-projects \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### Save Status Stuck on "Saving..."?
**Cause:** Network error or API timeout

**Fix 1:** Check backend logs
```bash
# In backend terminal, look for errors in:
[POST] /api/v1/boq-projects/auto-save
```

**Fix 2:** Reset save status
```javascript
// In browser console:
window.useBOQProjectStore.getState().clearError()
```

**Fix 3:** Check database connection
```python
# In backend, test DB:
from app.core.database import engine
with engine.connect() as conn:
    result = conn.execute("SELECT 1")
    print(result.fetchone())  # Should print: (1,)
```

---

## 📊 Database Queries

### Get All Projects for User
```sql
SELECT 
    project_id,
    project_name,
    status,
    progress_percentage,
    questions_answered,
    hotel_name,
    location,
    created_at,
    updated_at
FROM boq_projects
WHERE user_id = 'USER_UUID'
ORDER BY updated_at DESC;
```

### Find Projects by Search Term
```sql
SELECT 
    project_id,
    project_name,
    hotel_name,
    location
FROM boq_projects
WHERE 
    to_tsvector('english', project_name || ' ' || COALESCE(hotel_name, '') || ' ' || COALESCE(location, ''))
    @@ plainto_tsquery('english', 'mumbai marriott')
ORDER BY updated_at DESC;
```

### Get Project Statistics
```sql
SELECT 
    COUNT(*) as total_projects,
    COUNT(*) FILTER (WHERE status = 'draft') as draft,
    COUNT(*) FILTER (WHERE status = 'in_progress') as in_progress,
    COUNT(*) FILTER (WHERE status = 'completed') as completed,
    SUM(total_rooms) as total_rooms,
    AVG(progress_percentage) as avg_progress
FROM boq_projects
WHERE user_id = 'USER_UUID';
```

### Activity Log for Project
```sql
SELECT 
    action,
    changes,
    created_at
FROM boq_project_activity
WHERE project_id = 'PROJECT_UUID'
ORDER BY created_at DESC;
```

---

## 🧪 Testing Scenarios

### Scenario 1: Complete Auto-Save Flow
1. Login as test user
2. Start new BOQ conversation
3. Answer 3 questions
4. **Verify:** Save status shows "✅ Saved"
5. Check database: `SELECT * FROM boq_projects WHERE user_id = 'TEST_USER';`
6. **Expected:** 1 row with `status = 'in_progress'`

### Scenario 2: Resume Interrupted Project
1. Start BOQ, answer 5 questions (auto-saves)
2. Close browser completely
3. Reopen, login
4. Go to dashboard or projects list
5. **Verify:** Project appears with progress bar at ~40%
6. Click "Resume" or open project
7. **Expected:** Conversation continues from question 6

### Scenario 3: Multiple Projects
1. Create 3 projects with different statuses:
   - Project A: Answer 2 questions (draft/in_progress)
   - Project B: Answer 10 questions (in_progress)
   - Project C: Complete fully (completed)
2. Go to Projects List page
3. **Verify:** All 3 appear
4. Filter by status "in_progress"
5. **Expected:** Only A and B show

### Scenario 4: Search Functionality
1. Create projects with distinct names:
   - "Marriott Mumbai 5★ - 200 Rooms"
   - "Holiday Inn Delhi - 150 Rooms"
   - "Taj Palace Bangalore 5★ - 300 Rooms"
2. Search "Mumbai"
3. **Expected:** Only Marriott project shows
4. Search "5★"
5. **Expected:** Marriott and Taj show

---

## 🎨 UI Customization

### Change Save Status Colors
**File:** `ConversationalBOQ.jsx`

```javascript
// Line ~345:
{saveStatus === 'saving' && (
    <Clock className="w-3 h-3 text-purple-500 animate-spin" />  // Changed from blue
)}
```

### Modify Auto-Save Interval Display
**File:** `ConversationalBOQ.jsx`

```javascript
// Add interval info:
<span className="text-gray-500">
    Last saved: {new Date(lastSaved).toLocaleTimeString()}
    • Auto-saves every 30s
</span>
```

### Change Progress Bar Style
**File:** `ConversationalBOQ.jsx`

```javascript
// Line ~375:
<div className="h-full bg-gradient-to-r from-blue-500 to-purple-500 rounded-full">
    {/* Gradient progress bar instead of solid color */}
</div>
```

---

## 🔗 API Endpoints Reference

### POST /api/v1/boq-projects/auto-save
**Purpose:** Auto-save conversation progress

**Request:**
```json
{
  "conversation_id": "uuid",
  "conversation_state": {
    "current_question": "hotel_name",
    "last_answer": "Grand Marriott"
  },
  "collected_data": {
    "hotel_name": "Grand Marriott",
    "location": "Mumbai"
  },
  "progress": 35
}
```

**Response (201 Created or 200 OK):**
```json
{
  "project_id": "uuid",
  "project_name": "Grand Marriott Mumbai",
  "status": "in_progress",
  "progress_percentage": 35,
  ...
}
```

### GET /api/v1/boq-projects
**Purpose:** List projects with filters

**Query Params:**
- `status`: draft | in_progress | review | completed
- `search`: Text search
- `sort_by`: created_at | updated_at | project_name
- `sort_order`: asc | desc
- `page`: Page number (default: 1)
- `limit`: Results per page (default: 20)

**Response:**
```json
{
  "projects": [...],
  "page": 1,
  "pages": 5,
  "total": 87,
  "has_next": true,
  "has_prev": false
}
```

### GET /api/v1/boq-projects/stats
**Purpose:** Get user statistics

**Response:**
```json
{
  "total_projects": 12,
  "draft": 3,
  "in_progress": 5,
  "completed": 4,
  "total_rooms": 2400,
  "total_outlets": 36,
  "avg_completion_time_minutes": 14.5
}
```

---

## 🚨 Common Errors & Solutions

### Error: "conversation_id already exists"
**Cause:** Trying to create with existing conversation_id

**Solution:** Use auto-save endpoint instead of create:
```javascript
// ❌ Wrong:
await boqProjectService.createProject({ conversation_id: existingId });

// ✅ Correct:
await boqProjectService.autoSave(existingId, state, data, progress);
```

### Error: "Project not found"
**Cause:** Project deleted or user doesn't own it

**Solution:** Check ownership in database:
```sql
SELECT user_id FROM boq_projects WHERE project_id = 'UUID';
```

### Error: "Cannot read property 'full_name' of null"
**Cause:** User not logged in or auth store empty

**Solution:** Check auth state:
```javascript
const { user } = useAuthStore();
if (!user) {
    // Redirect to login
    navigate('/login');
}
```

---

## 📚 Code Examples

### Manual Save Button
```javascript
// Add to your component:
const handleManualSave = async () => {
    const { autoSaveProject } = useBOQProjectStore.getState();
    await autoSaveProject(
        conversationId,
        conversationState,
        collectedData,
        progress
    );
};

// In JSX:
<button onClick={handleManualSave}>
    <Save className="w-4 h-4" />
    Save Now
</button>
```

### Resume Project on Load
```javascript
useEffect(() => {
    const loadProject = async () => {
        const { resumeProject } = useBOQProjectStore.getState();
        const result = await resumeProject(projectId);
        if (result?.conversation_id) {
            // Navigate to BOQ with conversation ID
            navigate(`/boq?resume=${result.conversation_id}`);
        }
    };
    
    if (projectId) {
        loadProject();
    }
}, [projectId]);
```

### Custom Save Notification
```javascript
// Watch save status:
useEffect(() => {
    if (saveStatus === 'saved') {
        toast.success('✅ Progress saved!');
    } else if (saveStatus === 'error') {
        toast.error('❌ Save failed. Retrying...');
    }
}, [saveStatus]);
```

---

## 🎓 Best Practices

### 1. Always Use Auto-Save Endpoint
```javascript
// ✅ Do this:
await boqProjectService.autoSave(conversationId, state, data, progress);
// It handles create vs update automatically

// ❌ Don't do this:
if (projectExists) {
    await boqProjectService.updateProject(id, updates);
} else {
    await boqProjectService.createProject(data);
}
```

### 2. Handle Network Errors Gracefully
```javascript
try {
    await autoSaveProject(...);
} catch (error) {
    console.error('Save failed:', error);
    // Don't block user - save will retry on timer
    // Show non-blocking notification
}
```

### 3. Debounce Manual Saves
```javascript
const debouncedSave = useCallback(
    debounce(async () => {
        await handleAutoSave();
    }, 1000),  // Wait 1s after last call
    []
);
```

### 4. Clean Up Timers
```javascript
useEffect(() => {
    startAutoSave(conversationId, getState);
    
    return () => {
        stopAutoSave();  // ⚠️ Important! Prevents memory leaks
    };
}, [conversationId]);
```

---

## 🎯 Quick Wins

### Add "Save & Exit" Button
```javascript
const handleSaveAndExit = async () => {
    await handleAutoSave();
    navigate('/dashboard');
};

<button onClick={handleSaveAndExit}>
    💾 Save & Exit
</button>
```

### Show Unsaved Changes Warning
```javascript
useEffect(() => {
    const handleBeforeUnload = (e) => {
        if (saveStatus === 'saving') {
            e.preventDefault();
            e.returnValue = 'Save in progress...';
        }
    };
    
    window.addEventListener('beforeunload', handleBeforeUnload);
    return () => window.removeEventListener('beforeunload', handleBeforeUnload);
}, [saveStatus]);
```

### Add Project Duplicate Feature
```javascript
const duplicateProject = async (projectId) => {
    const original = await boqProjectService.getProject(projectId);
    const copy = await boqProjectService.createProject({
        conversation_state: original.conversation_state,
        collected_data: original.collected_data,
        // Will auto-generate new conversation_id
    });
    return copy;
};
```

---

## 📞 Need Help?

**Documentation:**
- Full implementation: `BOQ_PROJECTS_IMPLEMENTATION_COMPLETE.md`
- Original plan: `BOQ_PROJECTS_IMPLEMENTATION_PLAN.md`

**Key Files:**
- Backend API: `nexus-buddy-backend/app/api/v1/endpoints/boq_projects.py`
- Service Logic: `nexus-buddy-backend/app/services/boq_project_service.py`
- Frontend Store: `nexus-buddy-frontend/src/store/boqProjectStore.js`
- Auto-Save UI: `nexus-buddy-frontend/src/components/ai/ConversationalBOQ.jsx`

**Database Schema:** `migration_boq_projects.sql`

---

**Last Updated:** [Current Date]  
**Version:** 1.0.0  
**Status:** ✅ Production Ready
