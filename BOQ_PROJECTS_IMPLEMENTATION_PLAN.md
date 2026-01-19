# 🎯 BOQ Projects Management - Implementation Plan

## Overview
Implement a complete project management system where users can:
1. Save BOQ projects with all collected data
2. View all their projects on dashboard
3. Edit existing projects
4. Export projects to Excel
5. Track project status (draft, in-progress, completed)

---

## 📊 Phase 1: Database Schema

### New Table: `boq_projects`
```sql
CREATE TABLE boq_projects (
    project_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    
    -- Project Metadata
    project_name VARCHAR(255) NOT NULL,
    project_status VARCHAR(50) DEFAULT 'draft', -- draft, in_progress, review, completed
    
    -- Conversation State
    conversation_id UUID REFERENCES chat_conversations(conversation_id),
    conversation_state JSONB, -- Full conversation state
    collected_data JSONB NOT NULL, -- All collected hotel data
    
    -- Progress Tracking
    progress_percentage DECIMAL(5,2) DEFAULT 0.0,
    current_chapter VARCHAR(50),
    completed_chapters INTEGER DEFAULT 0,
    
    -- BOQ Data
    boq_data JSONB, -- Generated BOQ sheets
    boq_file_url TEXT, -- S3/local path to Excel file
    
    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP,
    last_edited_at TIMESTAMP,
    
    -- Search/Display Fields (denormalized for performance)
    hotel_name VARCHAR(255),
    hotel_type VARCHAR(100),
    location_city VARCHAR(100),
    location_country VARCHAR(100),
    star_rating VARCHAR(20),
    total_rooms INTEGER,
    
    -- Indexes
    CONSTRAINT boq_projects_user_id_idx INDEX (user_id),
    CONSTRAINT boq_projects_status_idx INDEX (project_status),
    CONSTRAINT boq_projects_created_at_idx INDEX (created_at DESC)
);

-- Trigger to update updated_at
CREATE TRIGGER update_boq_projects_updated_at
BEFORE UPDATE ON boq_projects
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();
```

### Table: `boq_project_exports`
```sql
CREATE TABLE boq_project_exports (
    export_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    project_id UUID NOT NULL REFERENCES boq_projects(project_id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(user_id),
    
    file_name VARCHAR(255) NOT NULL,
    file_path TEXT NOT NULL,
    file_size_bytes BIGINT,
    export_format VARCHAR(20) DEFAULT 'xlsx', -- xlsx, pdf, csv
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP, -- For cleanup
    download_count INTEGER DEFAULT 0,
    last_downloaded_at TIMESTAMP
);
```

---

## 🔧 Phase 2: Backend Implementation

### 2.1 Database Models (`app/models/boq_project.py`)
```python
from sqlalchemy import Column, String, Integer, DECIMAL, TIMESTAMP, ForeignKey, Text
from sqlalchemy.dialects.postgresql import UUID, JSONB
from sqlalchemy.orm import relationship
from app.db.base_class import Base
import uuid
from datetime import datetime

class BOQProject(Base):
    __tablename__ = "boq_projects"
    
    project_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(UUID(as_uuid=True), ForeignKey('users.user_id'), nullable=False)
    
    project_name = Column(String(255), nullable=False)
    project_status = Column(String(50), default='draft')
    
    conversation_id = Column(UUID(as_uuid=True), ForeignKey('chat_conversations.conversation_id'))
    conversation_state = Column(JSONB)
    collected_data = Column(JSONB, nullable=False)
    
    progress_percentage = Column(DECIMAL(5,2), default=0.0)
    current_chapter = Column(String(50))
    completed_chapters = Column(Integer, default=0)
    
    boq_data = Column(JSONB)
    boq_file_url = Column(Text)
    
    created_at = Column(TIMESTAMP, default=datetime.utcnow)
    updated_at = Column(TIMESTAMP, default=datetime.utcnow, onupdate=datetime.utcnow)
    completed_at = Column(TIMESTAMP)
    last_edited_at = Column(TIMESTAMP)
    
    # Denormalized fields
    hotel_name = Column(String(255))
    hotel_type = Column(String(100))
    location_city = Column(String(100))
    location_country = Column(String(100))
    star_rating = Column(String(20))
    total_rooms = Column(Integer)
    
    # Relationships
    user = relationship("User", back_populates="boq_projects")
    conversation = relationship("ChatConversation")
```

### 2.2 API Endpoints (`app/api/v1/endpoints/boq_projects.py`)

#### **POST /api/v1/boq-projects** - Create/Save Project
```python
@router.post("/", response_model=BOQProjectResponse)
async def create_boq_project(
    project: BOQProjectCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Save a new BOQ project."""
    pass
```

#### **GET /api/v1/boq-projects** - List User's Projects
```python
@router.get("/", response_model=List[BOQProjectSummary])
async def get_user_boq_projects(
    status: Optional[str] = None,
    skip: int = 0,
    limit: int = 20,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get all BOQ projects for current user."""
    pass
```

#### **GET /api/v1/boq-projects/{project_id}** - Get Project Details
```python
@router.get("/{project_id}", response_model=BOQProjectDetail)
async def get_boq_project(
    project_id: UUID,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get detailed project information."""
    pass
```

#### **PUT /api/v1/boq-projects/{project_id}** - Update Project
```python
@router.put("/{project_id}", response_model=BOQProjectResponse)
async def update_boq_project(
    project_id: UUID,
    updates: BOQProjectUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Update an existing project."""
    pass
```

#### **DELETE /api/v1/boq-projects/{project_id}** - Delete Project
```python
@router.delete("/{project_id}")
async def delete_boq_project(
    project_id: UUID,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Delete a project."""
    pass
```

#### **POST /api/v1/boq-projects/{project_id}/export** - Export to Excel
```python
@router.post("/{project_id}/export")
async def export_boq_project(
    project_id: UUID,
    format: str = "xlsx",
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Export project to Excel file."""
    pass
```

#### **POST /api/v1/boq-projects/{project_id}/resume** - Resume Conversation
```python
@router.post("/{project_id}/resume")
async def resume_boq_project(
    project_id: UUID,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Resume an incomplete project conversation."""
    pass
```

### 2.3 Service Layer (`app/services/boq_project_service.py`)
```python
class BOQProjectService:
    def create_project(self, user_id, project_data, conversation_state):
        """Create new project from conversation state."""
        pass
    
    def update_project(self, project_id, updates):
        """Update project with new data."""
        pass
    
    def get_user_projects(self, user_id, filters):
        """Get all projects for a user with filters."""
        pass
    
    def auto_save_progress(self, conversation_id, state):
        """Auto-save conversation progress."""
        pass
    
    def generate_project_name(self, collected_data):
        """Auto-generate project name from data."""
        # E.g., "Marriott Mumbai 5★ - 250 Rooms"
        pass
```

---

## 🎨 Phase 3: Frontend Implementation

### 3.1 New Pages/Components

#### **Dashboard Widget** (`src/components/dashboard/BOQProjectsWidget.jsx`)
```jsx
// Shows recent BOQ projects on main dashboard
- Project cards with: name, status, progress, last edited
- Quick actions: Resume, View, Export, Delete
- Filter by status
- "Create New BOQ" button
```

#### **Projects List Page** (`src/pages/BOQProjects.jsx`)
```jsx
// Full list of user's BOQ projects
- Table/Grid view toggle
- Search by hotel name, location
- Filter: status, date range, star rating
- Sort: date, name, progress
- Bulk actions: export, delete
- Pagination
```

#### **Project Detail/Edit Page** (`src/pages/BOQProjectDetail.jsx`)
```jsx
// View/Edit specific project
- Sections for each chapter data
- Edit mode toggle
- Progress visualization
- Export button
- Resume conversation button
- Activity timeline
```

### 3.2 State Management (`src/store/boqProjectStore.js`)
```javascript
import { create } from 'zustand';

export const useBOQProjectStore = create((set, get) => ({
  projects: [],
  currentProject: null,
  isLoading: false,
  
  // Actions
  fetchProjects: async () => {},
  createProject: async (data) => {},
  updateProject: async (id, data) => {},
  deleteProject: async (id) => {},
  exportProject: async (id) => {},
  resumeProject: async (id) => {},
  
  // Auto-save
  autoSaveInterval: null,
  startAutoSave: (conversationId) => {},
  stopAutoSave: () => {},
}));
```

### 3.3 API Service (`src/services/boqProjectService.js`)
```javascript
class BOQProjectService {
  async getProjects(filters) {}
  async getProject(projectId) {}
  async createProject(data) {}
  async updateProject(projectId, data) {}
  async deleteProject(projectId) {}
  async exportProject(projectId, format) {}
  async resumeProject(projectId) {}
  async autoSave(conversationId, state) {}
}
```

### 3.4 Update ConversationalBOQ Component
```jsx
// Add auto-save functionality
- Save button in header/footer
- Auto-save every N questions
- Save on completion
- "Save & Exit" button
- Show save status indicator
```

---

## 🔄 Phase 4: Integration Flow

### 4.1 Create New Project Flow
```
1. User: "I want to open a new hotel"
2. Bot starts conversation
3. After first question answered → Auto-create draft project
4. Every 2-3 questions → Auto-save progress
5. User can "Save & Exit" anytime
6. On completion → Status = "completed", generate BOQ
```

### 4.2 Resume Project Flow
```
1. User clicks "Resume" on dashboard
2. Load conversation_state from database
3. Restore conversation at exact point
4. Continue from last question
5. Update project on each answer
```

### 4.3 Export Flow
```
1. User clicks "Export"
2. Backend generates Excel file
3. Store in /exports folder
4. Return download URL
5. Track export in boq_project_exports table
6. Cleanup old exports (7 days)
```

---

## 📋 Phase 5: Auto-Save Strategy

### Frontend Auto-Save
```javascript
// Save triggers:
1. After each question answered (debounced 2s)
2. On "Save & Exit" button
3. On browser close/refresh (beforeunload)
4. Every 30 seconds (idle save)
5. On conversation completion

// Save payload:
{
  project_id, // null for first save
  conversation_state,
  collected_data,
  progress,
  current_chapter,
  auto_generated_name
}
```

### Backend Auto-Save Logic
```python
1. Check if project_id exists
   - Yes: UPDATE existing project
   - No: CREATE new project
2. Update conversation_state in chat_conversations
3. Update denormalized fields (hotel_name, etc.)
4. Return project_id to frontend
5. Frontend stores project_id in session
```

---

## 🎨 Phase 6: UI/UX Enhancements

### Save Indicator
```jsx
<div className="save-status">
  {saveStatus === 'saving' && <Spinner />}
  {saveStatus === 'saved' && <CheckCircle className="text-green-500" />}
  {saveStatus === 'error' && <AlertCircle className="text-red-500" />}
  <span>Last saved: 2 minutes ago</span>
</div>
```

### Dashboard Stats
```jsx
<div className="stats-grid">
  <Stat label="Total Projects" value={12} />
  <Stat label="In Progress" value={3} />
  <Stat label="Completed" value={9} />
  <Stat label="Total Rooms" value={2450} />
</div>
```

### Project Card
```jsx
<ProjectCard
  name="Marriott Mumbai"
  status="in_progress"
  progress={65}
  hotelType="5-Star Luxury"
  location="Mumbai, India"
  rooms={250}
  lastEdited="2 hours ago"
  onResume={handleResume}
  onExport={handleExport}
  onDelete={handleDelete}
/>
```

---

## 🔐 Phase 7: Security & Permissions

### Authorization
```python
# Ensure users can only access their own projects
def verify_project_ownership(project_id, user_id, db):
    project = db.query(BOQProject).filter(
        BOQProject.project_id == project_id,
        BOQProject.user_id == user_id
    ).first()
    if not project:
        raise HTTPException(404, "Project not found")
    return project
```

### Data Privacy
- Users see only their projects
- No cross-user project access
- Soft delete with retention policy
- Export files expire after 7 days

---

## 📊 Phase 8: Analytics & Tracking

### Track Metrics
```sql
-- Project creation rate
-- Average completion time
-- Most common hotel types
-- Dropout points in conversation
-- Export frequency
-- Resume rate (abandoned projects)
```

---

## 🚀 Implementation Order

### Sprint 1: Database & Backend Core (Week 1)
- [ ] Create database migration
- [ ] Create BOQProject model
- [ ] Implement CRUD endpoints
- [ ] Implement auto-save logic
- [ ] Add project ownership checks

### Sprint 2: Frontend - Save & List (Week 2)
- [ ] Create BOQProjectService
- [ ] Add save functionality to ConversationalBOQ
- [ ] Create Projects list page
- [ ] Create dashboard widget
- [ ] Implement auto-save on frontend

### Sprint 3: Edit & Resume (Week 3)
- [ ] Project detail page
- [ ] Resume conversation functionality
- [ ] Edit project data
- [ ] Update conversation state

### Sprint 4: Export & Polish (Week 4)
- [ ] Export to Excel endpoint
- [ ] Download functionality
- [ ] File cleanup cron job
- [ ] UI polish & animations
- [ ] Testing & bug fixes

---

## 🧪 Testing Checklist

### Backend Tests
- [ ] Create project
- [ ] Update project
- [ ] Get user projects
- [ ] Resume conversation from saved state
- [ ] Export BOQ
- [ ] Authorization checks
- [ ] Auto-save race conditions

### Frontend Tests
- [ ] Save project
- [ ] Load projects list
- [ ] Resume project
- [ ] Export project
- [ ] Auto-save during conversation
- [ ] Handle save errors
- [ ] Offline behavior

---

## 📝 API Response Examples

### Project List
```json
{
  "projects": [
    {
      "project_id": "uuid",
      "project_name": "Marriott Mumbai 5★",
      "status": "in_progress",
      "progress_percentage": 65.5,
      "hotel_type": "Business Hotel",
      "location": "Mumbai, India",
      "star_rating": "5-Star",
      "total_rooms": 250,
      "created_at": "2026-01-01T10:00:00Z",
      "updated_at": "2026-01-09T15:30:00Z",
      "last_edited_at": "2026-01-09T15:30:00Z"
    }
  ],
  "total": 12,
  "page": 1,
  "pages": 1
}
```

### Project Detail
```json
{
  "project_id": "uuid",
  "project_name": "Marriott Mumbai 5★",
  "status": "completed",
  "conversation_state": {...},
  "collected_data": {
    "hotel_type": "Business Hotel",
    "star_rating": "5-Star",
    // ... all collected fields
  },
  "boq_data": {
    "sheets": [...]
  },
  "progress": {
    "percentage": 100,
    "completed_chapters": 6,
    "current_chapter": "completed"
  }
}
```

---

## 🎯 Success Criteria

1. ✅ Users can save BOQ projects at any point
2. ✅ Projects auto-save every few questions
3. ✅ Users see all their projects on dashboard
4. ✅ Users can resume incomplete projects
5. ✅ Users can export completed BOQs
6. ✅ Users can edit project details
7. ✅ Data persists across sessions
8. ✅ No data loss on browser close
9. ✅ Export generates valid Excel files
10. ✅ Projects load in <1 second

---

## 🔮 Future Enhancements

- Project sharing & collaboration
- Project templates
- Duplicate/Clone project
- Version history
- Compare projects
- Bulk export
- Project folders/tags
- Advanced search
- Mobile app support
- PDF export
