-- Broaden fit_notes RLS to match collections linked by user_id OR owner_id (whichever exists).

ALTER TABLE public.fit_notes ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "fit_notes_select_own" ON public.fit_notes;
DROP POLICY IF EXISTS "fit_notes_insert_own" ON public.fit_notes;
DROP POLICY IF EXISTS "fit_notes_update_own" ON public.fit_notes;
DROP POLICY IF EXISTS "fit_notes_delete_own" ON public.fit_notes;

DO $body$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'collections' AND column_name = 'owner_id'
    ) THEN
        EXECUTE $sql$
            CREATE POLICY "fit_notes_select_own"
                ON public.fit_notes FOR SELECT TO authenticated
                USING (
                    EXISTS (
                        SELECT 1
                        FROM public.looks l
                        JOIN public.collections c ON c.id = l.collection_id
                        WHERE l.id = fit_notes.look_id
                          AND (c.user_id = auth.uid() OR c.owner_id = auth.uid())
                    )
                )
        $sql$;

        EXECUTE $sql$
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
                          AND (c.user_id = auth.uid() OR c.owner_id = auth.uid())
                    )
                )
        $sql$;

        EXECUTE $sql$
            CREATE POLICY "fit_notes_update_own"
                ON public.fit_notes FOR UPDATE TO authenticated
                USING (
                    EXISTS (
                        SELECT 1
                        FROM public.looks l
                        JOIN public.collections c ON c.id = l.collection_id
                        WHERE l.id = fit_notes.look_id
                          AND (c.user_id = auth.uid() OR c.owner_id = auth.uid())
                    )
                )
                WITH CHECK (
                    EXISTS (
                        SELECT 1
                        FROM public.looks l
                        JOIN public.collections c ON c.id = l.collection_id
                        WHERE l.id = fit_notes.look_id
                          AND (c.user_id = auth.uid() OR c.owner_id = auth.uid())
                    )
                )
        $sql$;

        EXECUTE $sql$
            CREATE POLICY "fit_notes_delete_own"
                ON public.fit_notes FOR DELETE TO authenticated
                USING (
                    EXISTS (
                        SELECT 1
                        FROM public.looks l
                        JOIN public.collections c ON c.id = l.collection_id
                        WHERE l.id = fit_notes.look_id
                          AND (c.user_id = auth.uid() OR c.owner_id = auth.uid())
                    )
                )
        $sql$;
    ELSE
        EXECUTE $sql$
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
                )
        $sql$;

        EXECUTE $sql$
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
                )
        $sql$;

        EXECUTE $sql$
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
                )
        $sql$;

        EXECUTE $sql$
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
                )
        $sql$;
    END IF;
END
$body$;
