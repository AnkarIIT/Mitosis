-- Migration: Add cost monitoring tables
-- Run: supabase migration up

-- Chat logs table (if not exists)
CREATE TABLE IF NOT EXISTS chat_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  notebook_id TEXT NOT NULL,
  question TEXT NOT NULL,
  mode TEXT NOT NULL, -- 'source' | 'applied' | 'general'
  segments_count INTEGER NOT NULL DEFAULT 0,
  chunks_count INTEGER NOT NULL DEFAULT 0,
  citations_count INTEGER NOT NULL DEFAULT 0,
  not_in_source BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Indexes for cost monitoring queries
CREATE INDEX IF NOT EXISTS idx_chat_logs_user_created ON chat_logs(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_chat_logs_notebook_created ON chat_logs(notebook_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_chat_logs_created ON chat_logs(created_at DESC);

-- RLS policies
ALTER TABLE chat_logs ENABLE ROW LEVEL SECURITY;

-- Users can only see their own logs
CREATE POLICY "Users can view own chat logs" ON chat_logs
  FOR SELECT USING (auth.uid() = user_id);

-- Service role can insert logs (from Edge Function)
CREATE POLICY "Service role can insert chat logs" ON chat_logs
  FOR INSERT WITH CHECK (true);

-- Admin view for cost monitoring (service role only)
-- No policy needed - service role bypasses RLS

-- Materialized view for cost summary (refreshed via pg_cron or manual)
-- CREATE MATERIALIZED VIEW IF NOT EXISTS chat_logs_daily_summary AS
-- SELECT
--   DATE(created_at) as date,
--   mode,
--   COUNT(*) as requests,
--   SUM(citations_count) as total_citations,
--   SUM(chunks_count) as total_chunks
-- FROM chat_logs
-- GROUP BY DATE(created_at), mode;