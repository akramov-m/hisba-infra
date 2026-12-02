-- Dev-only test data for the photo check with the Ishonch "Ramazon" ad
-- (Avalon RF 308 fridge 5 730 000 -> 5 160 000 so'm, Shivaki 3618 oven 490 000 so'm as a gift).
--
-- Scenario: an HONEST promotion. The fridge sold at 5 730 000 every day for 40 days, then the
-- promotion started on 2026-11-27 at 5 160 000 (about 9.95% off). Expected verdict: compliant.
-- The oven has a flat 490 000 price and no promotion.
--
-- Only inserts. Re-running is safe (ON CONFLICT DO NOTHING). Every row is marked:
--   sites.code = 'ishonch', products.external_id LIKE 'seed-ishonch-%',
--   products.attributes->>'seed' = 'photo-test-ishonch'.
-- Remove with seed/photo-test-ishonch-delete.sql.
--
-- Run against the compose hisba-main DB:
--   docker compose exec -T hisbamain-db psql -U postgres -d hisbamain-db < seed/photo-test-ishonch.sql

BEGIN;

INSERT INTO sites (id, created_at, updated_at, code, name, url)
VALUES (gen_random_uuid(), now(), now(), 'ishonch', 'Ishonch Kredit-Savdo', 'https://ishonch.uz/')
ON CONFLICT (code) DO NOTHING;

INSERT INTO brands (id, created_at, updated_at, name, normalized_name)
VALUES (gen_random_uuid(), now(), now(), 'Avalon', 'avalon'),
       (gen_random_uuid(), now(), now(), 'Shivaki', 'shivaki')
ON CONFLICT (normalized_name) DO NOTHING;

INSERT INTO products (id, created_at, updated_at, site_id, brand_id, external_id, name, model, category,
                      url, normalized_url, image_url, attributes, first_scraped_at, last_scraped_at)
SELECT gen_random_uuid(), now(), now(), s.id, b.id, v.external_id, v.name, v.model, v.category,
       'https://ishonch.uz/product/' || v.external_id, 'ishonch.uz/product/' || v.external_id, NULL,
       '{"seed": "photo-test-ishonch"}'::jsonb,
       timestamptz '2026-10-18 03:00:00+00', timestamptz '2026-12-02 03:00:00+00'
FROM (VALUES ('seed-ishonch-avalon-rf308', 'Avalon RF 308 sovutgich (muzlatgich)', 'RF 308', 'muzlatgich', 'avalon'),
             ('seed-ishonch-shivaki-3618', 'Shivaki 3618 elektr duxovka', '3618', 'elektr duxovka', 'shivaki'))
         AS v(external_id, name, model, category, brand)
JOIN sites s ON s.code = 'ishonch'
JOIN brands b ON b.normalized_name = v.brand
ON CONFLICT (site_id, external_id) DO NOTHING;

-- One observation per day at 03:00 UTC (08:00 Tashkent), 2026-10-18 .. 2026-12-02 (46 days).
INSERT INTO products_price_history (id, created_at, updated_at, product_id, scraped_at, amount, old_amount,
                                    discount_percent, currency, availability)
SELECT gen_random_uuid(), now(), now(), p.id, d,
       CASE WHEN promo THEN 5160000 ELSE 5730000 END,
       CASE WHEN promo THEN 5730000 END,
       CASE WHEN promo THEN 9.95 END,
       'UZS', 'IN_STOCK'
FROM products p
CROSS JOIN generate_series(timestamptz '2026-10-18 03:00:00+00', timestamptz '2026-12-02 03:00:00+00', interval '1 day') AS d
CROSS JOIN LATERAL (SELECT d >= timestamptz '2026-11-27 00:00:00+00' AS promo) x
WHERE p.external_id = 'seed-ishonch-avalon-rf308'
ON CONFLICT (product_id, scraped_at) DO NOTHING;

INSERT INTO products_price_history (id, created_at, updated_at, product_id, scraped_at, amount, old_amount,
                                    discount_percent, currency, availability)
SELECT gen_random_uuid(), now(), now(), p.id, d, 490000, NULL, NULL, 'UZS', 'IN_STOCK'
FROM products p
CROSS JOIN generate_series(timestamptz '2026-10-18 03:00:00+00', timestamptz '2026-12-02 03:00:00+00', interval '1 day') AS d
WHERE p.external_id = 'seed-ishonch-shivaki-3618'
ON CONFLICT (product_id, scraped_at) DO NOTHING;

COMMIT;
