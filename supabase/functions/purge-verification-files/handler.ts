import { constantTimeEqual } from '../_shared/constant_time.ts';
import { runPurge, type Counts, type PurgeOps } from './purge.ts';

const emptyCounts = (stoppedBecause: string): Counts => ({
  listed: 0, deleted: 0, failed: 0, marked: 0, iterations: 0, stoppedBecause,
});

export async function handlePurgeRequest(
  request: Request,
  expectedSecret: string | undefined,
  createOps: () => PurgeOps,
  logCategory: (category: string) => void,
  now: () => number = Date.now,
): Promise<Response> {
  if (request.method !== 'POST') {
    return Response.json(emptyCounts('method_not_allowed'), { status: 405 });
  }
  if (!constantTimeEqual(request.headers.get('x-purge-secret'), expectedSecret)) {
    return Response.json(emptyCounts('rejected'), { status: 401 });
  }
  try {
    const counts = await runPurge(createOps(), now);
    if (counts.failed > 0) logCategory('remove_failed');
    if (counts.stoppedBecause === 'list_error' || counts.stoppedBecause === 'mark_error') {
      logCategory(counts.stoppedBecause);
      return Response.json(counts, { status: 500 });
    }
    return Response.json(counts);
  } catch {
    logCategory('internal_error');
    return Response.json(emptyCounts('internal_error'), { status: 500 });
  }
}
