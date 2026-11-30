export interface FawaterakEnvConfig {
  baseUrl: string;
  apiKey: string;
  vendorKey: string;
  successUrl: string;
  failUrl: string;
  pendingUrl: string;
}

export function getFawaterakConfig(): FawaterakEnvConfig {
  const isStaging = Deno.env.get('FAWATERAK_ENV') === 'staging';
  const defaultBaseUrl = isStaging
    ? 'https://staging.fawaterk.com'
    : 'https://app.fawaterk.com';

  const baseUrl = Deno.env.get('FAWATERAK_BASE_URL') || defaultBaseUrl;
  const apiKey = Deno.env.get('FAWATERAK_API_KEY') || '';
  const vendorKey = Deno.env.get('FAWATERAK_VENDOR_KEY') || '';

  const siteUrl = Deno.env.get('SITE_URL') || 'https://medarkan.app';
  const successUrl = Deno.env.get('FAWATERAK_SUCCESS_URL') || `${siteUrl}/fawaterak/success`;
  const failUrl = Deno.env.get('FAWATERAK_FAIL_URL') || `${siteUrl}/fawaterak/fail`;
  const pendingUrl = Deno.env.get('FAWATERAK_PENDING_URL') || `${siteUrl}/fawaterak/pending`;

  return {
    baseUrl: baseUrl.replace(/\/+$/, ''),
    apiKey,
    vendorKey,
    successUrl,
    failUrl,
    pendingUrl,
  };
}

export const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};
