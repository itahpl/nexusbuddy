-- ================================================================
-- BOQ PROJECTS MANAGEMENT
-- ================================================================
-- Purpose: Store and manage user's BOQ projects with full conversation state
-- Enables: Save, Resume, Edit, Export functionality
-- ================================================================

-- Main BOQ Projects Table
CREATE TABLE boq_projects (
    project_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    
    -- Project Metadata
    project_name VARCHAR(255) NOT NULL,
    project_status VARCHAR(50) DEFAULT 'draft' CHECK (project_status IN ('draft', 'in_progress', 'review', 'completed', 'archived')),
    project_description TEXT,
    
    -- Conversation Linkage
    conversation_id UUID REFERENCES chat_conversations(conversation_id) ON DELETE SET NULL,
    conversation_state JSONB, -- Full conversation state for resume
    collected_data JSONB NOT NULL, -- All collected hotel data from conversation
    
    -- Progress Tracking
    progress_percentage DECIMAL(5,2) DEFAULT 0.0 CHECK (progress_percentage >= 0 AND progress_percentage <= 100),
    current_chapter VARCHAR(50),
    completed_chapters INTEGER DEFAULT 0,
    total_chapters INTEGER DEFAULT 6,
    
    -- Generated BOQ Data
    boq_data JSONB, -- Generated BOQ sheets and calculations
    boq_file_url TEXT, -- Path to generated Excel file
    boq_file_name VARCHAR(255),
    boq_file_size BIGINT, -- File size in bytes
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP WITH TIME ZONE,
    last_edited_at TIMESTAMP WITH TIME ZONE,
    
    -- Denormalized Search/Display Fields (for performance)
    hotel_name VARCHAR(255),
    hotel_type VARCHAR(100), -- business, resort, etc.
    accommodation_type VARCHAR(100),
    location_city VARCHAR(100),
    location_country VARCHAR(100),
    star_rating VARCHAR(20),
    brand_name VARCHAR(255),
    total_rooms INTEGER,
    total_fb_outlets INTEGER,
    budget_range VARCHAR(50),
    
    -- Metadata
    tags TEXT[], -- For categorization
    notes TEXT,
    project_metadata JSONB DEFAULT '{}'::jsonb
);

-- Indexes for performance
CREATE INDEX idx_boq_projects_user_id ON boq_projects(user_id);
CREATE INDEX idx_boq_projects_status ON boq_projects(project_status);
CREATE INDEX idx_boq_projects_created_at ON boq_projects(created_at DESC);
CREATE INDEX idx_boq_projects_hotel_name ON boq_projects(hotel_name);
CREATE INDEX idx_boq_projects_location ON boq_projects(location_city, location_country);
CREATE INDEX idx_boq_projects_star_rating ON boq_projects(star_rating);
CREATE INDEX idx_boq_projects_user_status ON boq_projects(user_id, project_status);

-- Full-text search index
CREATE INDEX idx_boq_projects_search ON boq_projects USING gin(
    to_tsvector('english', 
        COALESCE(project_name, '') || ' ' || 
        COALESCE(hotel_name, '') || ' ' ||
        COALESCE(location_city, '') || ' ' ||
        COALESCE(brand_name, '')
    )
);

-- BOQ Project Exports Table
CREATE TABLE boq_project_exports (
    export_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    project_id UUID NOT NULL REFERENCES boq_projects(project_id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    
    -- Export Details
    file_name VARCHAR(255) NOT NULL,
    file_path TEXT NOT NULL,
    file_size_bytes BIGINT,
    export_format VARCHAR(20) DEFAULT 'xlsx' CHECK (export_format IN ('xlsx', 'pdf', 'csv', 'json')),
    
    -- Tracking
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP WITH TIME ZONE, -- For automatic cleanup
    download_count INTEGER DEFAULT 0,
    last_downloaded_at TIMESTAMP WITH TIME ZONE,
    
    -- Metadata
    export_options JSONB, -- Store export preferences
    project_metadata JSONB DEFAULT '{}'::jsonb
);

CREATE INDEX idx_boq_exports_project_id ON boq_project_exports(project_id);
CREATE INDEX idx_boq_exports_user_id ON boq_project_exports(user_id);
CREATE INDEX idx_boq_exports_expires_at ON boq_project_exports(expires_at);

-- Project Activity Log (Optional - for audit trail)
CREATE TABLE boq_project_activity (
    activity_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    project_id UUID NOT NULL REFERENCES boq_projects(project_id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    
    action_type VARCHAR(50) NOT NULL, -- created, updated, resumed, exported, completed, deleted
    action_description TEXT,
    changes JSONB, -- What changed
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ip_address INET,
    user_agent TEXT
);

CREATE INDEX idx_boq_activity_project_id ON boq_project_activity(project_id);
CREATE INDEX idx_boq_activity_created_at ON boq_project_activity(created_at DESC);

-- Trigger to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_boq_projects_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    NEW.last_edited_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_boq_projects_updated_at
BEFORE UPDATE ON boq_projects
FOR EACH ROW
EXECUTE FUNCTION update_boq_projects_updated_at();

-- Trigger to log activity
CREATE OR REPLACE FUNCTION log_boq_project_activity()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO boq_project_activity (project_id, user_id, action_type, action_description)
        VALUES (NEW.project_id, NEW.user_id, 'created', 'Project created');
    ELSIF TG_OP = 'UPDATE' THEN
        IF OLD.project_status != NEW.project_status THEN
            INSERT INTO boq_project_activity (project_id, user_id, action_type, action_description)
            VALUES (NEW.project_id, NEW.user_id, 'status_changed', 
                    'Status changed from ' || OLD.project_status || ' to ' || NEW.project_status);
        END IF;
        
        IF NEW.boq_file_url IS NOT NULL AND OLD.boq_file_url IS NULL THEN
            INSERT INTO boq_project_activity (project_id, user_id, action_type, action_description)
            VALUES (NEW.project_id, NEW.user_id, 'boq_generated', 'BOQ file generated');
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_log_boq_project_activity
AFTER INSERT OR UPDATE ON boq_projects
FOR EACH ROW
EXECUTE FUNCTION log_boq_project_activity();

-- Function to cleanup expired exports
CREATE OR REPLACE FUNCTION cleanup_expired_exports()
RETURNS void AS $$
BEGIN
    DELETE FROM boq_project_exports
    WHERE expires_at < CURRENT_TIMESTAMP
    AND expires_at IS NOT NULL;
END;
$$ LANGUAGE plpgsql;

-- Comments for documentation
COMMENT ON TABLE boq_projects IS 'Stores BOQ projects with full conversation state for save/resume functionality';
COMMENT ON COLUMN boq_projects.conversation_state IS 'Complete conversation state to resume at exact point';
COMMENT ON COLUMN boq_projects.collected_data IS 'All hotel data collected during conversation';
COMMENT ON COLUMN boq_projects.boq_data IS 'Generated BOQ sheets with products and quantities';
COMMENT ON TABLE boq_project_exports IS 'Tracks exported BOQ files with expiration for cleanup';
COMMENT ON TABLE boq_project_activity IS 'Audit log of all project actions for tracking and analytics';
