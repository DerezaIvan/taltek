INSERT INTO fleet_park_cards (id, value, label, badge, sort, status)
VALUES ('grain', '250', 'Зерновозы', 'Модель 19-9567', 3, 'published')
ON CONFLICT (id) DO UPDATE
SET
  value = EXCLUDED.value,
  label = EXCLUDED.label,
  badge = EXCLUDED.badge,
  sort = EXCLUDED.sort,
  status = EXCLUDED.status;

UPDATE fleet_park_cards
SET sort = 4
WHERE id = 'total';
