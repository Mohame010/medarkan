import { CHUNK_SIZE, isCanonicalObjectName, PAGE_SIZE, purgeAccountStorage,
  type StorageCleanupOps } from './storage_cleanup.ts';

function assert(value: unknown, message: string): asserts value {
  if (!value) throw new Error(message);
}

Deno.test('Storage cleanup paginates, chunks, and confirms an empty prefix', async () => {
  const names = Array.from({ length: PAGE_SIZE + 1 }, (_, index) =>
    `10000000-0000-4000-8000-000000000001/batch/file-${String(index).padStart(3, '0')}.jpg`);
  const remaining = new Set(names);
  const chunkSizes: number[] = [];
  const ops: StorageCleanupOps = {
    list: async (afterName, limit) => [...remaining].sort()
      .filter((name) => afterName === null || name > afterName).slice(0, limit),
    remove: async (batch) => {
      chunkSizes.push(batch.length);
      for (const name of batch) remaining.delete(name);
      return { deleted: batch, error: false };
    },
  };
  const result = await purgeAccountStorage(ops);
  assert(result.complete && result.deleted === names.length, 'all objects removed');
  assert(chunkSizes.every((size) => size <= CHUNK_SIZE), 'bounded chunks');
  assert(remaining.size === 0, 'prefix confirmed empty');
});

Deno.test('a partial chunk failure stops before reporting completion', async () => {
  const result = await purgeAccountStorage({
    list: async (afterName) => afterName === null ? ['user/bad.jpg', 'user/good.jpg'] : [],
    remove: async () => ({ deleted: ['user/good.jpg'], error: true }),
  });
  assert(!result.complete && result.reason === 'remove_error', 'partial failure');
});

Deno.test('retry after partial cleanup removes only remaining objects', async () => {
  const remaining = new Set(['user/one.jpg', 'user/two.jpg']);
  let fail = true;
  const ops: StorageCleanupOps = {
    list: async (afterName, limit) => [...remaining].sort()
      .filter((name) => afterName === null || name > afterName).slice(0, limit),
    remove: async (batch) => {
      if (fail) {
        fail = false;
        remaining.delete(batch[0]);
        return { deleted: [batch[0]], error: true };
      }
      for (const name of batch) remaining.delete(name);
      return { deleted: batch, error: false };
    },
  };
  const first = await purgeAccountStorage(ops);
  const second = await purgeAccountStorage(ops);
  assert(!first.complete && second.complete && remaining.size === 0, 'retry completes');
});

Deno.test('canonical prefix check rejects siblings and empty paths', () => {
  const user = '10000000-0000-4000-8000-000000000001';
  assert(isCanonicalObjectName(user, `${user}/batch/selfie.jpg`), 'own prefix accepted');
  assert(!isCanonicalObjectName(user, `${user}2/batch/selfie.jpg`), 'sibling rejected');
  assert(!isCanonicalObjectName(user, `${user}/`), 'empty object name rejected');
});

Deno.test('time budget prevents further Storage work', async () => {
  let clock = 0;
  let removes = 0;
  const result = await purgeAccountStorage({
    list: async () => { clock = 20_000; return ['user/file.jpg']; },
    remove: async () => { removes++; return { deleted: [], error: false }; },
  }, () => clock);
  assert(!result.complete && result.reason === 'time_limit', 'time limit');
  assert(removes === 0, 'no remove after deadline');
});

