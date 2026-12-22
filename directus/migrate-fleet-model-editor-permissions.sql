-- Даёт менеджеру возможность самостоятельно управлять карточками моделей вагонов
-- и загружать изображения для файловых полей. Миграция идемпотентна.

WITH desired_permissions(collection, action, fields) AS (
  VALUES
    ('fleet_models', 'read', '*'),
    (
      'fleet_models',
      'create',
      'id,variant,badge,title,description,image,image_alt,specs,sort,status'
    ),
    (
      'fleet_models',
      'update',
      'variant,badge,title,description,image,image_alt,specs,sort,status'
    ),
    ('fleet_models', 'delete', '*'),
    ('directus_files', 'read', '*'),
    ('directus_files', 'create', '*'),
    ('directus_files', 'update', 'title,description,folder'),
    ('directus_folders', 'read', '*')
),
manager_policy AS (
  SELECT id
  FROM directus_policies
  WHERE id = 'ca770c7e-6865-483c-a99d-0c1de299ecbb'
)
UPDATE directus_permissions existing
SET
  fields = desired.fields,
  permissions = '{}'::json,
  validation = '{}'::json
FROM desired_permissions desired, manager_policy
WHERE existing.policy = manager_policy.id
  AND existing.collection = desired.collection
  AND existing.action = desired.action;

WITH desired_permissions(collection, action, fields) AS (
  VALUES
    ('fleet_models', 'read', '*'),
    (
      'fleet_models',
      'create',
      'id,variant,badge,title,description,image,image_alt,specs,sort,status'
    ),
    (
      'fleet_models',
      'update',
      'variant,badge,title,description,image,image_alt,specs,sort,status'
    ),
    ('fleet_models', 'delete', '*'),
    ('directus_files', 'read', '*'),
    ('directus_files', 'create', '*'),
    ('directus_files', 'update', 'title,description,folder'),
    ('directus_folders', 'read', '*')
),
manager_policy AS (
  SELECT id
  FROM directus_policies
  WHERE id = 'ca770c7e-6865-483c-a99d-0c1de299ecbb'
)
INSERT INTO directus_permissions (policy, collection, action, permissions, validation, fields)
SELECT
  manager_policy.id,
  desired.collection,
  desired.action,
  '{}'::json,
  '{}'::json,
  desired.fields
FROM desired_permissions desired
CROSS JOIN manager_policy
WHERE NOT EXISTS (
  SELECT 1
  FROM directus_permissions existing
  WHERE existing.policy = manager_policy.id
    AND existing.collection = desired.collection
    AND existing.action = desired.action
);
