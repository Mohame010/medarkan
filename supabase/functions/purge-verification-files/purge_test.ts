import { handlePurgeRequest } from './handler.ts';
import { constantTimeEqual } from '../_shared/constant_time.ts';
import { chunks, runPurge, type PurgeOps } from './purge.ts';

function assert(value: unknown, message: string): asserts value {
  if (!value) throw new Error(message);
}

function request(secret?: string): Request {
  return new Request('https://example.invalid/purge', {
    method: 'POST', headers: secret ? { 'x-purge-secret': secret } : {},
  });
}

Deno.test('secret comparison rejects missing values and accepts only the exact secret', () => {
  assert(!constantTimeEqual(null, 'stored'), 'missing header');
  assert(!constantTimeEqual('supplied', undefined), 'missing environment secret');
  assert(!constantTimeEqual('storedx', 'stored'), 'different length');
  assert(!constantTimeEqual('stared', 'stored'), 'different bytes');
  assert(constantTimeEqual('stored', 'stored'), 'matching bytes');
});

Deno.test('chunking keeps each Storage request below the chosen size', () => {
  const result = chunks(Array.from({ length: 101 }, (_, i) => i), 50);
  assert(result.length === 3 && result[0].length === 50 &&
    result[1].length === 50 && result[2].length === 1, '50/50/1 chunks');
});

Deno.test('one failing object in a failed chunk does not block the others', async () => {
  const calls: string[][] = [];
  let lists = 0;
  const ops: PurgeOps = {
    list: async () => ++lists === 1 ? ['private/bad.jpg', 'private/good.jpg'] : ['private/bad.jpg'],
    remove: async (names) => {
      calls.push(names);
      return names.includes('private/bad.jpg')
        ? { deleted: [], error: true }
        : { deleted: names, error: false };
    },
    mark: async () => 0,
  };
  const result = await runPurge(ops);
  assert(calls.length === 3, 'batch then both individual retries');
  assert(result.deleted === 1 && result.failed === 1, 'good object deleted');
  assert(result.stoppedBecause === 'no_progress', 'repeated failed-only page stops');
});

Deno.test('missing objects are not counted as deleted', async () => {
  const result = await runPurge({
    list: async () => ['gone.jpg'],
    remove: async () => ({ deleted: [], error: false }),
    mark: async () => 0,
  });
  assert(result.deleted === 0 && result.failed === 1, 'absent response is a failure');
  assert(result.stoppedBecause === 'no_progress', 'no infinite retry');
});

Deno.test('unauthorized responses reveal no reason and do not create a client', async () => {
  let created = 0;
  const createOps = (): PurgeOps => { created++; throw new Error('must not run'); };
  const logs: string[] = [];
  const missing = await handlePurgeRequest(request(), 'secret-value', createOps, (s) => logs.push(s));
  const wrong = await handlePurgeRequest(request('wrong'), 'secret-value', createOps, (s) => logs.push(s));
  const noEnv = await handlePurgeRequest(request('secret-value'), '', createOps, (s) => logs.push(s));
  assert(missing.status === 401 && wrong.status === 401 && noEnv.status === 401, 'all denied');
  assert(await missing.text() === await wrong.text(), 'identical missing and wrong responses');
  assert(created === 0 && logs.length === 0, 'no work and no logs');
});

Deno.test('only POST is accepted', async () => {
  const response = await handlePurgeRequest(new Request('https://example.invalid/purge'),
    'secret', () => { throw new Error('must not run'); }, () => {});
  assert(response.status === 405, 'GET denied');
});

Deno.test('logs and responses contain no secret or object name on error paths', async () => {
  const secret = 'private-secret-value';
  const name = 'user-id/batch-id/selfie.jpg';
  const logs: string[] = [];
  const createOps = (): PurgeOps => ({
    list: async () => [name],
    remove: async () => { throw new Error(`${secret} ${name}`); },
    mark: async () => 0,
  });
  const response = await handlePurgeRequest(request(secret), secret, createOps,
    (category) => logs.push(category));
  const output = await response.text();
  assert(response.status === 200 && output.includes('"failed":1'), 'counts returned');
  assert(!output.includes(secret) && !output.includes(name), 'response has no identifiers');
  assert(!logs.join(' ').includes(secret) && !logs.join(' ').includes(name), 'log has no identifiers');

  const fatal = await handlePurgeRequest(request(secret), secret,
    () => { throw new Error(`${secret} ${name}`); }, (category) => logs.push(category));
  const fatalOutput = await fatal.text();
  assert(fatal.status === 500 && !fatalOutput.includes(secret) &&
    !fatalOutput.includes(name), 'fatal response has no identifiers');
  assert(!logs.join(' ').includes(secret) && !logs.join(' ').includes(name), 'fatal log has no identifiers');

  for (const failingStep of ['list', 'mark']) {
    const failure = await handlePurgeRequest(request(secret), secret, () => ({
      list: async () => {
        if (failingStep === 'list') throw new Error(`${secret} ${name}`);
        return [];
      },
      remove: async () => ({ deleted: [], error: false }),
      mark: async () => { throw new Error(`${secret} ${name}`); },
    }), (category) => logs.push(category));
    const body = await failure.text();
    assert(failure.status === 500 && !body.includes(secret) && !body.includes(name),
      'RPC error response has no identifiers');
  }
  assert(!logs.join(' ').includes(secret) && !logs.join(' ').includes(name),
    'RPC error logs have no identifiers');
});

Deno.test('the 25-second budget stops before the next Storage call', async () => {
  let clock = 0;
  let removes = 0;
  const result = await runPurge({
    list: async () => { clock = 25_000; return ['private/file.jpg']; },
    remove: async () => { removes++; return { deleted: [], error: false }; },
    mark: async () => 0,
  }, () => clock);
  assert(result.stoppedBecause === 'time_limit', 'time boundary reported');
  assert(removes === 0 && result.iterations === 1, 'no Storage call after budget');
});
