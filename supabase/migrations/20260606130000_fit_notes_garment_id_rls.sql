-- Fit notes: align Postgres with the Atelier iOS client (Models/FitNote.swift + DatabaseService).
--
-- Problem: the original schema doc listed fit_notes without `garment_id`, but the app always
-- inserts/updates `garment_id`. Missing column → PostgREST 400 and notes never persist.
-- Missing or overly strict RLS → silent empty SELECT / blocked INSERT.
--
-- Run via `supabase db push` or paste into Supabase SQL Editor (production).

-- 1) Column the client requires
ALTER TABLE public.fit_notes
    ADD COLUMN IF NOT EXISTS garment_id uuid REFERENCES public.garments (id) ON DELETE CASCADE;

CREATE INDEX IF NOT EXISTS fit_notes_garment_id_idx ON public.fit_notes (garment_id);
CREATE INDEX IF NOT EXISTS fit_notes_look_id_idx ON public.fit_notes (look_id);

COMMENT ON COLUMN public.fit_notes.garment_id IS 'Garment this note belongs to; required by the iOS client.';

-- 2) Ensure RLS is on (many projects already enabled)
ALTER TABLE public.fit_notes ENABLE ROW LEVEL SECURITY;

-- 3) Replace policies scoped to collection owner (`collections.user_id = auth.uid()`).
-- Adjust if your project uses teams-only access (merge with team_members checks).

DROP POLICY IF EXISTS "fit_notes_select_own" ON public.fit_notes;
DROP POLICY IF EXISTS "fit_notes_insert_own" ON public.fit_notes;
DROP POLICY IF EXISTS "fit_notes_update_own" ON public.fit_notes;
DROP POLICY IF EXISTS "fit_notes_delete_own" ON public.fit_notes;

CREATE POLICY "fit_notes_select_own"
    ON public.fit_notes FOR SELECT TO authenticated
    USING (
        EXISTS (
            SELECT 1
            FROM public.looks l
            JOIN public.collections c ON c.id = l.collection_id
            WHERE l.id = fit_notes.look_id
              AND c.user_id = auth.uid()
        )
    );

CREATE POLICY "fit_notes_insert_own"
    ON public.fit_notes FOR INSERT TO authenticated
    WITH CHECK (
        garment_id IS NOT NULL
        AND EXISTS (
            SELECT 1
            FROM public.looks l
            JOIN public.collections c ON c.id = l.collection_id
            JOIN public.garments g ON g.look_id = l.id AND g.id = fit_notes.garment_id
            WHERE l.id = fit_notes.look_id
              AND c.user_id = auth.uid()
        )
    );

CREATE POLICY "fit_notes_update_own"
    ON public.fit_notes FOR UPDATE TO authenticated
    USING (
        EXISTS (
            SELECT 1
            FROM public.looks l
            JOIN public.collections c ON c.id = l.collection_id
            WHERE l.id = fit_notes.look_id
              AND c.user_id = auth.uid()
        )
    )
    WITH CHECK (
        EXISTS (
            SELECT 1
            FROM public.looks l
            JOIN public.collections c ON c.id = l.collection_id
            WHERE l.id = fit_notes.look_id
              AND c.user_id = auth.uid()
        )
    );

CREATE POLICY "fit_notes_delete_own"
    ON public.fit_notes FOR DELETE TO authenticated
    USING (
        EXISTS (
            SELECT 1
            FROM public.looks l
            JOIN public.collections c ON c.id = l.collection_id
            WHERE l.id = fit_notes.look_id
              AND c.user_id = auth.uid()
        )
    );
