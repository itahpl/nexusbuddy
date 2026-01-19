-- Migration: Add conversation_state column to chat_messages
-- This stores the complete conversation state as JSONB

ALTER TABLE chat_messages 
ADD COLUMN IF NOT EXISTS conversation_state JSONB DEFAULT '{}'::jsonb;

-- Add index for faster state lookups
CREATE INDEX IF NOT EXISTS idx_chat_messages_conversation_state 
ON chat_messages USING gin (conversation_state);

-- Add index for conversation_id + role for state retrieval
CREATE INDEX IF NOT EXISTS idx_chat_messages_conv_role 
ON chat_messages (conversation_id, role, created_at DESC);

COMMENT ON COLUMN chat_messages.conversation_state IS 'Stores multi-turn conversation state for BOQ generation including current chapter, step, collected data, and progress';
