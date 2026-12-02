-- Removes only the rows added by seed/photo-test-ishonch.sql.
--   docker compose exec -T hisbamain-db psql -U postgres -d hisbamain-db < seed/photo-test-ishonch-delete.sql
BEGIN;
DELETE FROM products_price_history
WHERE product_id IN (SELECT id FROM products WHERE attributes->>'seed' = 'photo-test-ishonch');
DELETE FROM products WHERE attributes->>'seed' = 'photo-test-ishonch';
DELETE FROM brands b WHERE b.normalized_name IN ('avalon', 'shivaki')
  AND NOT EXISTS (SELECT 1 FROM products p WHERE p.brand_id = b.id);
DELETE FROM sites s WHERE s.code = 'ishonch'
  AND NOT EXISTS (SELECT 1 FROM products p WHERE p.site_id = s.id);
COMMIT;
