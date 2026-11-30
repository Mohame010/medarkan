export type ServiceAccount = {
  projectId: string;
  clientEmail: string;
  privateKey: string;
  tokenUri: string;
};

const TOKEN_URI = 'https://oauth2.googleapis.com/token';
const SCOPE = 'https://www.googleapis.com/auth/firebase.messaging';
const NETWORK_TIMEOUT_MS = 8_000;

function base64Url(bytes: Uint8Array): string {
  let binary = '';
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary).replaceAll('+', '-').replaceAll('/', '_').replaceAll('=', '');
}

function encodeJson(value: unknown): string {
  return base64Url(new TextEncoder().encode(JSON.stringify(value)));
}

function decodePem(value: string): Uint8Array {
  const encoded = value.replace('-----BEGIN PRIVATE KEY-----', '')
    .replace('-----END PRIVATE KEY-----', '').replaceAll(/\s/g, '');
  const binary = atob(encoded);
  return Uint8Array.from(binary, (character) => character.charCodeAt(0));
}

export function parseServiceAccount(raw: string | undefined): ServiceAccount {
  if (!raw) throw new Error('missing_firebase_config');
  let value: unknown;
  try { value = JSON.parse(raw); } catch { throw new Error('invalid_firebase_config'); }
  if (typeof value !== 'object' || value === null || Array.isArray(value)) {
    throw new Error('invalid_firebase_config');
  }
  const object = value as Record<string, unknown>;
  const tokenUri = object.token_uri ?? TOKEN_URI;
  if (typeof object.project_id !== 'string' || !/^[a-z0-9][a-z0-9-]{4,60}$/.test(object.project_id) ||
    typeof object.client_email !== 'string' || !object.client_email.endsWith('.gserviceaccount.com') ||
    typeof object.private_key !== 'string' || !object.private_key.includes('BEGIN PRIVATE KEY') ||
    tokenUri !== TOKEN_URI) throw new Error('invalid_firebase_config');
  return { projectId: object.project_id, clientEmail: object.client_email,
    privateKey: object.private_key, tokenUri };
}

export async function createAssertion(account: ServiceAccount, nowSeconds: number): Promise<string> {
  const header = encodeJson({ alg: 'RS256', typ: 'JWT' });
  const claims = encodeJson({ iss: account.clientEmail, scope: SCOPE, aud: account.tokenUri,
    iat: nowSeconds, exp: nowSeconds + 3600 });
  const signingInput = `${header}.${claims}`;
  const key = await crypto.subtle.importKey('pkcs8', decodePem(account.privateKey),
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' }, false, ['sign']);
  const signature = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', key,
    new TextEncoder().encode(signingInput));
  return `${signingInput}.${base64Url(new Uint8Array(signature))}`;
}

export async function requestAccessToken(
  account: ServiceAccount,
  fetcher: typeof fetch = fetch,
  now: () => number = Date.now,
): Promise<{ token: string; expiresAt: number }> {
  const assertion = await createAssertion(account, Math.floor(now() / 1000));
  const body = new URLSearchParams({ grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer', assertion });
  const response = await fetcher(account.tokenUri, { method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' }, body,
    signal: AbortSignal.timeout(NETWORK_TIMEOUT_MS) });
  const value: unknown = await response.json().catch(() => null);
  if (!response.ok || typeof value !== 'object' || value === null ||
    typeof (value as Record<string, unknown>).access_token !== 'string' ||
    typeof (value as Record<string, unknown>).expires_in !== 'number') throw new Error('oauth_error');
  const object = value as { access_token: string; expires_in: number };
  return { token: object.access_token, expiresAt: now() + object.expires_in * 1000 };
}

export function createTokenProvider(account: ServiceAccount, fetcher: typeof fetch = fetch,
  now: () => number = Date.now): () => Promise<string> {
  let cached: { token: string; expiresAt: number } | null = null;
  let pending: Promise<{ token: string; expiresAt: number }> | null = null;
  return async () => {
    if (cached && cached.expiresAt - now() > 60_000) return cached.token;
    pending ??= requestAccessToken(account, fetcher, now).finally(() => { pending = null; });
    cached = await pending;
    return cached.token;
  };
}
