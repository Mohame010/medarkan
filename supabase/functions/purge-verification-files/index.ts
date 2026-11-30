import { createClient } from 'npm:@supabase/supabase-js@2.117.2';
import { handlePurgeRequest } from './handler.ts';
import { PAGE_SIZE, type PurgeOps } from './purge.ts';

const BUCKET = 'pharmacist-verification';

function createOps(): PurgeOps {
  const url = Deno.env.get('SUPABASE_URL');
  // Supabase currently injects this legacy JWT key alongside newer secret keys.
  const key = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  if (!url || !key) throw new Error('missing_config');
  const client = createClient(url, key, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  return {
    async list() {
      const { data, error } = await client.rpc('list_purgeable_verification_files',
        { p_limit: PAGE_SIZE });
      if (error || !Array.isArray(data) || !data.every((name) => typeof name === 'string')) {
        throw new Error('list_error');
      }
      return data as string[];
    },
    async remove(names) {
      const { data, error } = await client.storage.from(BUCKET).remove(names);
      return {
        deleted: Array.isArray(data) ? data.map((item) => item.name)
          .filter((name): name is string => typeof name === 'string') : [],
        error: error !== null,
      };
    },
    async mark() {
      const { data, error } = await client.rpc('mark_verification_files_purged',
        { p_limit: PAGE_SIZE });
      if (error || !Number.isInteger(data) || data < 0 || data > PAGE_SIZE) {
        throw new Error('mark_error');
      }
      return data as number;
    },
  };
}

Deno.serve((request) => handlePurgeRequest(
  request,
  Deno.env.get('PURGE_CRON_SECRET'),
  createOps,
  (category) => console.error(category),
));
