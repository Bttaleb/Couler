-- Optional solid swatch override on fabric cards (#AARRGGBB). Required by FabricSwatchColorPickerSheet / Codable `swatch_color_hex`.

ALTER TABLE public.fabrics
    ADD COLUMN IF NOT EXISTS swatch_color_hex text;

COMMENT ON COLUMN public.fabrics.swatch_color_hex IS 'ARGB hex swatch override for library cards; null uses image_url / defaults';
