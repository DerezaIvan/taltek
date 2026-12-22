import { env as publicEnv } from '$env/dynamic/public';
import { DEFAULT_SEO } from '$shared/constants/seo';

const SITE_ORIGIN = new URL(DEFAULT_SEO.url).origin;

export function getAssetUrl(fileId: string | undefined): string | undefined {
  if (!fileId) return undefined;
  const baseUrl = publicEnv.PUBLIC_DIRECTUS_URL?.trim();
  if (!baseUrl) return undefined;

  if (!/^https:\/\//i.test(baseUrl) && !/localhost|127\.0\.0\.1/i.test(baseUrl)) {
    return `${SITE_ORIGIN}/directus/assets/${encodeURIComponent(fileId)}`;
  }

  return `${baseUrl.replace(/\/$/, '')}/assets/${fileId}`;
}
