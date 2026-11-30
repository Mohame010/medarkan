export type AuthenticatedDeletionUser = {
  userId: string;
  sessionId: string;
  otpAuthenticatedAt: string;
  aal: string;
};

type AuthUser = { id: string };
type GetUserResult = {
  data: { user: AuthUser | null };
  error: unknown | null;
};

export type AuthClient = {
  auth: {
    getUser: (token: string) => Promise<GetUserResult>;
  };
};

function decodeBase64Url(value: string): string | null {
  try {
    const normalized = value.replaceAll('-', '+').replaceAll('_', '/');
    const padded = normalized.padEnd(Math.ceil(normalized.length / 4) * 4, '=');
    return new TextDecoder().decode(Uint8Array.from(atob(padded), (char) => char.charCodeAt(0)));
  } catch {
    return null;
  }
}

function parseClaims(token: string): Record<string, unknown> | null {
  const parts = token.split('.');
  if (parts.length !== 3) return null;
  const payload = decodeBase64Url(parts[1]);
  if (payload === null) return null;
  try {
    const claims: unknown = JSON.parse(payload);
    return claims !== null && typeof claims === 'object' && !Array.isArray(claims)
      ? claims as Record<string, unknown>
      : null;
  } catch {
    return null;
  }
}

function latestOtpTimestamp(claims: Record<string, unknown>): number | null {
  if (!Array.isArray(claims.amr)) return null;
  let latest: number | null = null;
  for (const item of claims.amr) {
    if (item === null || typeof item !== 'object' || Array.isArray(item)) continue;
    const entry = item as Record<string, unknown>;
    if (entry.method !== 'otp' || typeof entry.timestamp !== 'number' ||
      !Number.isSafeInteger(entry.timestamp) || entry.timestamp <= 0 ||
      entry.timestamp > 8_640_000_000_000) continue;
    latest = latest === null ? entry.timestamp : Math.max(latest, entry.timestamp);
  }
  return latest;
}

export async function authenticateDeletionUser(
  client: AuthClient,
  token: string,
): Promise<AuthenticatedDeletionUser | null> {
  const { data, error } = await client.auth.getUser(token);
  if (error !== null || data.user === null) return null;

  const claims = parseClaims(token);
  if (claims === null || claims.sub !== data.user.id ||
    claims.role !== 'authenticated' || typeof claims.session_id !== 'string' ||
    !/^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i
      .test(claims.session_id) ||
    (claims.aal !== 'aal1' && claims.aal !== 'aal2')) return null;

  const otpTimestamp = latestOtpTimestamp(claims);
  if (otpTimestamp === null) return null;

  const otpDate = new Date(otpTimestamp * 1000);
  if (Number.isNaN(otpDate.getTime())) return null;

  return {
    userId: data.user.id,
    sessionId: claims.session_id,
    otpAuthenticatedAt: otpDate.toISOString(),
    aal: claims.aal,
  };
}

