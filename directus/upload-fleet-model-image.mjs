#!/usr/bin/env node

import fs from 'node:fs';

const DIRECTUS_URL = 'http://127.0.0.1:8055';
const MODEL_ID = '19-9567';
const IMAGE_PATH = '/tmp/wagon-fleet-19-9567.webp';
const IMAGE_NAME = 'wagon-fleet-19-9567.webp';
const ADMIN_EMAIL = process.env.ADMIN_EMAIL;
const ADMIN_PASSWORD = process.env.ADMIN_PASSWORD;

if (!ADMIN_EMAIL || !ADMIN_PASSWORD) {
  throw new Error('Не заданы данные администратора Directus');
}

async function request(path, options = {}) {
  const response = await fetch(`${DIRECTUS_URL}${path}`, options);
  const body = await response.json().catch(() => null);

  if (!response.ok) {
    throw new Error(`Directus API error ${response.status}: ${JSON.stringify(body)}`);
  }

  return body;
}

async function login() {
  for (let attempt = 1; attempt <= 15; attempt += 1) {
    try {
      const result = await request('/auth/login', {
        method: 'POST',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify({ email: ADMIN_EMAIL, password: ADMIN_PASSWORD }),
      });
      return result.data.access_token;
    } catch (error) {
      if (attempt === 15) throw error;
      await new Promise(resolve => setTimeout(resolve, 2000));
    }
  }
}

async function main() {
  const token = await login();
  const authorization = { Authorization: `Bearer ${token}` };
  const model = await request(`/items/fleet_models/${MODEL_ID}?fields=id,image`, {
    headers: authorization,
  });

  let imageId = model.data.image;

  if (!imageId) {
    const formData = new FormData();
    formData.append(
      'file',
      new Blob([fs.readFileSync(IMAGE_PATH)], { type: 'image/webp' }),
      IMAGE_NAME
    );
    formData.append('title', 'Зерновоз модель 19-9567');

    const uploaded = await request('/files', {
      method: 'POST',
      headers: authorization,
      body: formData,
    });
    imageId = uploaded.data.id;
  }

  await request(`/items/fleet_models/${MODEL_ID}`, {
    method: 'PATCH',
    headers: {
      ...authorization,
      'content-type': 'application/json',
    },
    body: JSON.stringify({
      variant: 'default',
      badge: 'Зерновоз',
      title: 'Модель 19-9567',
      description: 'Безопасная и эффективная транспортировка зерна на всем маршруте следования.',
      image: imageId,
      image_alt: 'Вагон-зерновоз модель 19-9567',
      specs: [
        { label: 'Грузоподъёмность', value: '71,5 т' },
        { label: 'Объём кузова', value: '118 м³' },
        { label: 'Год выпуска', value: '2026' },
      ],
      sort: 4,
      status: 'published',
    }),
  });

  console.log(`Модель ${MODEL_ID} опубликована, изображение привязано`);
}

main().catch(error => {
  console.error(error.message);
  process.exit(1);
});
