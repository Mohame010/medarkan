import { buildFcmMessage, classifyFcmResponse, type Delivery,
  type DeliveryOutcome } from './payload.ts';

export type PushCounts = {
  claimed: number;
  sent: number;
  retried: number;
  unregistered: number;
  permanent: number;
  completionFailed: number;
  cleanupFailed: number;
};
export type PushOps = {
  claim: (limit: number) => Promise<Delivery[]>;
  send: (message: Record<string, unknown>) => Promise<{ status: number; body: unknown }>;
  complete: (deliveryId: string, outcome: DeliveryOutcome) => Promise<void>;
  cleanup: () => Promise<void>;
};

export const BATCH_SIZE = 10;
export const CONCURRENCY = 5;

async function sendOne(delivery: Delivery, ops: PushOps): Promise<DeliveryOutcome> {
  try {
    const response = await ops.send(buildFcmMessage(delivery));
    return classifyFcmResponse(response.status, response.body);
  } catch {
    return 'retry';
  }
}

async function completeOne(delivery: Delivery, outcome: DeliveryOutcome,
  ops: PushOps, counts: PushCounts): Promise<boolean> {
  try {
    await ops.complete(delivery.deliveryId, outcome);
    if (outcome === 'sent') counts.sent++;
    else if (outcome === 'retry') counts.retried++;
    else if (outcome === 'unregistered') counts.unregistered++;
    else counts.permanent++;
  } catch {
    counts.completionFailed++;
    return false;
  }
  return true;
}

export async function runPushWorker(ops: PushOps): Promise<PushCounts> {
  const counts: PushCounts = { claimed: 0, sent: 0, retried: 0, unregistered: 0,
    permanent: 0, completionFailed: 0, cleanupFailed: 0 };
  const deliveries = await ops.claim(BATCH_SIZE);
  counts.claimed = deliveries.length;
  const removedTokens = new Set<string>();
  for (let offset = 0; offset < deliveries.length; offset += CONCURRENCY) {
    const batch = deliveries.slice(offset, offset + CONCURRENCY)
      .filter((delivery) => !removedTokens.has(delivery.deviceToken));
    const results = await Promise.all(batch.map(async (delivery) => ({
      delivery,
      outcome: await sendOne(delivery, ops),
    })));

    // Delete each invalid token first. Its other claimed rows cascade, so they
    // must not be completed after the deletion.
    const blockedTokens = new Set<string>();
    for (const result of results) {
      if (result.outcome !== 'unregistered' || blockedTokens.has(result.delivery.deviceToken)) {
        continue;
      }
      blockedTokens.add(result.delivery.deviceToken);
      if (await completeOne(result.delivery, result.outcome, ops, counts)) {
        removedTokens.add(result.delivery.deviceToken);
      }
    }
    await Promise.all(results.filter((result) =>
      !blockedTokens.has(result.delivery.deviceToken)
    ).map((result) => completeOne(result.delivery, result.outcome, ops, counts)));
  }
  try { await ops.cleanup(); } catch { counts.cleanupFailed++; }
  return counts;
}
