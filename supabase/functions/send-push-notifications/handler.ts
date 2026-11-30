import { constantTimeEqual } from '../_shared/constant_time.ts';
import { runPushWorker, type PushCounts, type PushOps } from './worker.ts';

const emptyCounts = (): PushCounts => ({ claimed: 0, sent: 0, retried: 0,
  unregistered: 0, permanent: 0, completionFailed: 0, cleanupFailed: 0 });

export async function handlePushRequest(
  request: Request,
  expectedSecret: string | undefined,
  createOps: () => PushOps,
  logCategory: (category: string) => void,
): Promise<Response> {
  if (request.method !== 'POST') return Response.json(emptyCounts(), { status: 405 });
  if (!constantTimeEqual(request.headers.get('x-push-secret'), expectedSecret)) {
    return Response.json(emptyCounts(), { status: 401 });
  }
  try {
    const counts = await runPushWorker(createOps());
    if (counts.completionFailed > 0) logCategory('completion_failed');
    if (counts.cleanupFailed > 0) logCategory('cleanup_failed');
    const status = counts.completionFailed > 0 ? 500 : 200;
    return Response.json(counts, { status });
  } catch {
    logCategory('worker_failed');
    return Response.json(emptyCounts(), { status: 500 });
  }
}
