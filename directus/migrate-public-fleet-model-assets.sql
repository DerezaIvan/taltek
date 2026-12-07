-- Публикует только изображения моделей вагонов, не открывая всю файловую библиотеку.
-- Новые файлы менеджера автоматически попадают в выделенную публичную папку.

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM directus_policies
    WHERE id = 'abf8a154-5b1c-4a46-ac9c-7300570f4f17'
  ) THEN
    RAISE EXCEPTION 'Public policy Directus не найдена';
  END IF;
END
$$;

INSERT INTO directus_folders (id, name, parent)
VALUES (
  'b1b8c2c0-25cc-4cd4-9c79-774fca57df8b',
  'Изображения моделей вагонов',
  NULL
)
ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name;

UPDATE directus_fields
SET options = (
  COALESCE(options, '{}'::json)::jsonb
  || '{"folder":"b1b8c2c0-25cc-4cd4-9c79-774fca57df8b"}'::jsonb
)::json
WHERE collection = 'fleet_models'
  AND field = 'image';

UPDATE directus_files
SET folder = 'b1b8c2c0-25cc-4cd4-9c79-774fca57df8b'
WHERE id IN (
  SELECT image
  FROM fleet_models
  WHERE image IS NOT NULL
)
AND folder IS DISTINCT FROM 'b1b8c2c0-25cc-4cd4-9c79-774fca57df8b';

UPDATE directus_permissions
SET
  presets = '{"folder":"b1b8c2c0-25cc-4cd4-9c79-774fca57df8b"}'::json,
  validation = '{"folder":{"_eq":"b1b8c2c0-25cc-4cd4-9c79-774fca57df8b"}}'::json
WHERE policy = 'ca770c7e-6865-483c-a99d-0c1de299ecbb'
  AND collection = 'directus_files'
  AND action = 'create';

INSERT INTO directus_permissions (
  policy,
  collection,
  action,
  permissions,
  validation,
  fields
)
SELECT
  'abf8a154-5b1c-4a46-ac9c-7300570f4f17',
  'directus_files',
  'read',
  '{"folder":{"_eq":"b1b8c2c0-25cc-4cd4-9c79-774fca57df8b"}}'::json,
  '{}'::json,
  '*'
WHERE NOT EXISTS (
  SELECT 1
  FROM directus_permissions
  WHERE policy = 'abf8a154-5b1c-4a46-ac9c-7300570f4f17'
    AND collection = 'directus_files'
    AND action = 'read'
);
