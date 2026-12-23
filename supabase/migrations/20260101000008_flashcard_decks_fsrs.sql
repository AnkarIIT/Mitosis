-- Upgrade flashcards for named decks and the FSRS scheduler.
-- Local-first app versions do not currently sync flashcards to Supabase, but
-- these columns keep the protected cloud schema forward-compatible.
ALTER TABLE public.flashcards
  ADD COLUMN IF NOT EXISTS deck_id TEXT NOT NULL DEFAULT '',
  ADD COLUMN IF NOT EXISTS deck_name TEXT NOT NULL DEFAULT '',
  ADD COLUMN IF NOT EXISTS card_type TEXT NOT NULL DEFAULT 'definition',
  ADD COLUMN IF NOT EXISTS importance INTEGER NOT NULL DEFAULT 3,
  ADD COLUMN IF NOT EXISTS failed_reviews INTEGER NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS fsrs_state TEXT,
  ADD COLUMN IF NOT EXISTS introduced_at TIMESTAMPTZ;

ALTER TABLE public.flashcards
  DROP CONSTRAINT IF EXISTS flashcards_importance_range;
ALTER TABLE public.flashcards
  ADD CONSTRAINT flashcards_importance_range
  CHECK (importance BETWEEN 1 AND 5);
