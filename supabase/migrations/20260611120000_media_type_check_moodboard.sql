-- App inserts media.type = 'moodboard' for Story mood boards; legacy check omitted it.

ALTER TABLE public.media
    DROP CONSTRAINT IF EXISTS media_type_check;

ALTER TABLE public.media
    ADD CONSTRAINT media_type_check
    CHECK (type IN ('photo', 'sketch', 'moodboard', 'video'));
