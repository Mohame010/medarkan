import { handlePushRequest } from './handler.ts';
import { buildFcmMessage, classifyFcmResponse, parseDelivery,
  stableNotificationId, type Delivery } from './payload.ts';
import { parseServiceAccount } from './oauth.ts';
import { runPushWorker, type PushOps } from './worker.ts';

function assert(value: unknown, message: string): asserts value {
  if (!value) throw new Error(message);
}

const ids = {
  delivery: '10000000-0000-4000-8000-000000000001',
  notification: '20000000-0000-4000-8000-000000000002',
  entity: '30000000-0000-4000-8000-000000000003',
  job: '40000000-0000-4000-8000-000000000004',
  request: '50000000-0000-4000-8000-000000000005',
};

function delivery(overrides: Partial<Delivery> = {}): Delivery {
  return { deliveryId: ids.delivery, notificationId: ids.notification,
    deviceToken: 'valid-device-token-with-enough-characters',
    eventType: 'application_status_changed', entityId: ids.entity,
    data: { job_id: ids.job, status: 'shortlisted' }, preferredLocale: 'ar',
    attempt: 1, renderVariant: null, ...overrides };
}

Deno.test('claimed rows are validated and sensitive or malformed data is rejected', () => {
  const valid = parseDelivery({ delivery_id: ids.delivery, notification_id: ids.notification,
    device_token: 'valid-device-token-with-enough-characters',
    event_type: 'new_application', entity_id: ids.entity,
    data: { job_id: ids.job }, preferred_locale: 'en', attempt: 1 });
  assert(valid?.preferredLocale === 'en', 'valid row accepted');
  assert(parseDelivery({ delivery_id: ids.delivery, notification_id: ids.notification,
    device_token: 'valid-device-token-with-enough-characters',
    event_type: 'new_application', entity_id: ids.entity,
    data: { job_id: ids.job, phone: 'hidden' }, preferred_locale: 'ar', attempt: 1 }) === null,
  'unknown data is rejected');
});

Deno.test('service account parser pins the OAuth endpoint and validates identity fields', () => {
  const valid = parseServiceAccount(JSON.stringify({ project_id: 'medarkan-dev',
    client_email: 'push@medarkan-dev.iam.gserviceaccount.com',
    private_key: '-----BEGIN PRIVATE KEY-----\nplaceholder\n-----END PRIVATE KEY-----',
    token_uri: 'https://oauth2.googleapis.com/token' }));
  assert(valid.projectId === 'medarkan-dev', 'valid service account metadata');
  let rejected = false;
  try {
    parseServiceAccount(JSON.stringify({ project_id: 'medarkan-dev',
      client_email: 'push@medarkan-dev.iam.gserviceaccount.com',
      private_key: '-----BEGIN PRIVATE KEY-----\nplaceholder\n-----END PRIVATE KEY-----',
      token_uri: 'https://attacker.invalid/token' }));
  } catch { rejected = true; }
  assert(rejected, 'untrusted OAuth endpoint rejected');
});

Deno.test('payload is localized, string-only, stable, and contains route-safe fields only', () => {
  const input = delivery();
  const first = buildFcmMessage(input) as { message: { token: string;
    notification: { title: string; body: string }; data: Record<string, string> } };
  const second = buildFcmMessage(input) as typeof first;
  assert(first.message.notification.title === 'تحديث طلب التقديم', 'Arabic title');
  assert(Object.values(first.message.data).every((value) => typeof value === 'string'),
    'all FCM data values are strings');
  const content = JSON.parse(first.message.data.content) as Record<string, unknown>;
  const route = content.payload as Record<string, unknown>;
  assert(content.id === stableNotificationId(ids.notification), 'stable integer ID');
  assert(first.message.data.content === second.message.data.content, 'deterministic payload');
  assert(route.notification_id === ids.notification && route.entity_id === ids.entity &&
    route.job_id === ids.job && route.status === 'shortlisted', 'safe routing data retained');
  assert(!first.message.data.content.includes('valid-device-token'), 'token is not nested in data');
});

Deno.test('urgent payload accepts only a request UUID and contains no contact data', () => {
  const parsed = parseDelivery({
    delivery_id: ids.delivery,
    notification_id: ids.notification,
    device_token: 'valid-device-token-with-enough-characters',
    event_type: 'urgent_request_new',
    entity_id: ids.entity,
    data: { request_id: ids.request },
    preferred_locale: 'en',
    attempt: 1,
  });
  assert(parsed?.data.request_id === ids.request, 'urgent request accepted');
  assert(parseDelivery({
    delivery_id: ids.delivery,
    notification_id: ids.notification,
    device_token: 'valid-device-token-with-enough-characters',
    event_type: 'urgent_request_new',
    entity_id: ids.entity,
    data: { request_id: ids.request, phone: 'hidden' },
    preferred_locale: 'en',
    attempt: 1,
  }) === null, 'contact data rejected');
});

Deno.test('legal payloads are strict, localized, urgent-aware, and non-sensitive', () => {
  const legalEvents = [
    'legal_request_new','legal_direct_inquiry','legal_proposal_received',
    'legal_proposal_chosen','legal_proposal_not_chosen','legal_request_cancelled',
    'legal_request_expired','legal_review_received',
  ] as const;
  for (const event_type of legalEvents) {
    const parsed = parseDelivery({ delivery_id: ids.delivery,
      notification_id: ids.notification, device_token: 'valid-device-token-with-enough-characters',
      event_type, entity_id: ids.entity, data: { request_id: ids.request },
      preferred_locale: 'en', attempt: 1, render_variant: null });
    assert(parsed?.data.request_id === ids.request, `${event_type} accepted`);
    assert(parseDelivery({ delivery_id: ids.delivery, notification_id: ids.notification,
      device_token: 'valid-device-token-with-enough-characters', event_type,
      entity_id: ids.entity, data: { request_id: ids.request, phone: 'hidden' },
      preferred_locale: 'en', attempt: 1, render_variant: null }) === null,
    `${event_type} rejects extra payload keys`);
  }
  const urgent = delivery({ eventType: 'legal_request_new',
    data: { request_id: ids.request }, preferredLocale: 'en', renderVariant: 'urgent' });
  const english = JSON.stringify(buildFcmMessage(urgent));
  const arabic = JSON.stringify(buildFcmMessage({ ...urgent, preferredLocale: 'ar' }));
  assert(english.includes('Urgent legal consultation') && arabic.includes('عاجل'),
    'urgent copy is localized');
  for (const sensitive of ['phone','attachment','description','full_name']) {
    assert(!english.includes(sensitive) && !arabic.includes(sensitive),
      `${sensitive} absent from rendered copy`);
  }
  const content = JSON.parse((buildFcmMessage(urgent) as {
    message: { data: { content: string } } }).message.data.content) as {
      payload: Record<string, unknown> };
  assert(Object.keys(content.payload).sort().join(',') ===
    'entity_id,event_type,notification_id,request_id', 'Flutter legal payload has exact keys');
});

Deno.test('consultant verification decision uses the verified status contract', () => {
  const parsed = parseDelivery({ delivery_id: ids.delivery,
    notification_id: ids.notification, device_token: 'valid-device-token-with-enough-characters',
    event_type: 'consultant_verification_decided', entity_id: ids.entity,
    data: { status: 'approved' }, preferred_locale: 'ar', attempt: 1,
    render_variant: null });
  assert(parsed?.data.status === 'approved', 'consultant verification accepted');
});

Deno.test('FCM responses distinguish invalid tokens, transient failures, and payload errors', () => {
  const fcmError = (errorCode: string) => ({ error: { status: errorCode, details: [{
    '@type': 'type.googleapis.com/google.firebase.fcm.v1.FcmError', errorCode,
  }] } });
  assert(classifyFcmResponse(200, {}) === 'sent', 'success');
  assert(classifyFcmResponse(404, fcmError('UNREGISTERED')) === 'unregistered', 'unregistered');
  assert(classifyFcmResponse(400, fcmError('INVALID_ARGUMENT')) === 'unregistered', 'invalid token');
  assert(classifyFcmResponse(400, { error: { status: 'INVALID_ARGUMENT', details: [{
    '@type': 'type.googleapis.com/google.rpc.BadRequest',
  }] } }) === 'permanent', 'bad payload is permanent');
  for (const status of [401, 403, 408, 429, 500, 503]) {
    assert(classifyFcmResponse(status, {}) === 'retry', `${status} retries`);
  }
});

Deno.test('worker completes partial batches independently and performs cleanup', async () => {
  const outcomes: string[] = [];
  let cleaned = 0;
  const items = [delivery(), delivery({
    deliveryId: '50000000-0000-4000-8000-000000000005',
    notificationId: '60000000-0000-4000-8000-000000000006',
  })];
  let sends = 0;
  const ops: PushOps = {
    claim: async () => items,
    send: async () => ++sends === 1 ? { status: 200, body: {} } :
      { status: 503, body: { error: { status: 'UNAVAILABLE' } } },
    complete: async (_id, outcome) => { outcomes.push(outcome); },
    cleanup: async () => { cleaned++; },
  };
  const counts = await runPushWorker(ops);
  assert(counts.claimed === 2 && counts.sent === 1 && counts.retried === 1,
    'partial results counted');
  assert(outcomes.includes('sent') && outcomes.includes('retry') && cleaned === 1,
    'outcomes and cleanup completed');
});

Deno.test('network errors become retries without leaking error details', async () => {
  const outcomes: string[] = [];
  const counts = await runPushWorker({
    claim: async () => [delivery()],
    send: async () => { throw new Error('secret token and user data'); },
    complete: async (_id, outcome) => { outcomes.push(outcome); },
    cleanup: async () => {},
  });
  assert(counts.retried === 1 && outcomes[0] === 'retry', 'network retry');
  assert(!JSON.stringify(counts).includes('secret token'), 'counts contain no error detail');
});

Deno.test('unregistered token stops later claimed deliveries for that device', async () => {
  let sends = 0;
  let completions = 0;
  const second = delivery({
    deliveryId: '70000000-0000-4000-8000-000000000007',
    notificationId: '80000000-0000-4000-8000-000000000008',
  });
  const counts = await runPushWorker({
    claim: async () => [delivery(), second],
    send: async () => { sends++; return { status: 404,
      body: { error: { status: 'UNREGISTERED' } } }; },
    complete: async () => { completions++; },
    cleanup: async () => {},
  });
  assert(counts.claimed === 2 && counts.unregistered === 1, 'one token removed');
  assert(sends === 2 && completions === 1,
    'concurrent results complete only one row before the token cascade');
});

Deno.test('handler accepts only authorized POST and returns counts only', async () => {
  let created = 0;
  const createOps = (): PushOps => {
    created++;
    return { claim: async () => [], send: async () => ({ status: 200, body: {} }),
      complete: async () => {}, cleanup: async () => {} };
  };
  const missing = await handlePushRequest(new Request('https://example.invalid'), 'secret',
    createOps, () => {});
  const get = await handlePushRequest(new Request('https://example.invalid', {
    headers: { 'x-push-secret': 'secret' },
  }), 'secret', createOps, () => {});
  const allowed = await handlePushRequest(new Request('https://example.invalid', {
    method: 'POST', headers: { 'x-push-secret': 'secret' },
  }), 'secret', createOps, () => {});
  assert(missing.status === 405 && get.status === 405, 'GET rejected');
  const denied = await handlePushRequest(new Request('https://example.invalid', {
    method: 'POST', headers: { 'x-push-secret': 'wrong' },
  }), 'secret', createOps, () => {});
  assert(denied.status === 401 && allowed.status === 200 && created === 1, 'auth boundary');
  const body = await allowed.json() as Record<string, unknown>;
  assert(Object.keys(body).sort().join(',') ===
    'claimed,cleanupFailed,completionFailed,permanent,retried,sent,unregistered',
  'response exposes only counts');
});
