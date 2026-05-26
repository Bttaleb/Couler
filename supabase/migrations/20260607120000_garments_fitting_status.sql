-- Per-garment fitting approval status (Fitting Room → Final Approval grid + sheet).

ALTER TABLE public.garments
    ADD COLUMN IF NOT EXISTS fitting_status text NOT NULL DEFAULT 'pending';

ALTER TABLE public.garments
    DROP CONSTRAINT IF EXISTS garments_fitting_status_check;

ALTER TABLE public.garments
    ADD CONSTRAINT garments_fitting_status_check
    CHECK (fitting_status IN ('pending', 'needs_work', 'approved'));

COMMENT ON COLUMN public.garments.fitting_status IS 'Fitting Room status per garment; synced to Final Approval.';

-- One predefined note row per garment + area (Fit issue:, Proportion:, Fabric Behavior:).
CREATE UNIQUE INDEX IF NOT EXISTS fit_notes_garment_area_unique
    ON public.fit_notes (garment_id, area)
    WHERE garment_id IS NOT NULL;
