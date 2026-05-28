-- Replace partial unique INDEX with a table UNIQUE CONSTRAINT.
-- Partial indexes (WHERE garment_id IS NOT NULL) are NOT usable by PostgREST upsert ON CONFLICT.
-- A plain constraint on (garment_id, area) is sufficient — client always sends garment_id.

DROP INDEX IF EXISTS public.fit_notes_garment_area_unique;

ALTER TABLE public.fit_notes
    DROP CONSTRAINT IF EXISTS fit_notes_garment_area_unique;

ALTER TABLE public.fit_notes
    ADD CONSTRAINT fit_notes_garment_area_unique UNIQUE (garment_id, area);
