-- Legacy fit_notes_area_check rejected iOS labels like "Fit issue:" (colon suffix).
-- App persists without the trailing colon; drop the old whitelist so saves succeed.

ALTER TABLE public.fit_notes
    DROP CONSTRAINT IF EXISTS fit_notes_area_check;

ALTER TABLE public.fit_notes
    ADD CONSTRAINT fit_notes_area_check
    CHECK (char_length(trim(area)) >= 1 AND char_length(area) <= 120);
