export const EVENT_TYPES = [
  'new_application',
  'application_status_changed',
  'practitioner_verification_decided',
  'pharmacy_verification_decided',
  'urgent_request_new',
  'urgent_payment_confirmed',
  'urgent_response_received',
  'urgent_response_chosen',
  'urgent_response_not_chosen',
  'urgent_request_cancelled',
  'urgent_request_expired',
  'consultant_verification_decided',
  'legal_request_new',
  'legal_direct_inquiry',
  'legal_proposal_received',
  'legal_proposal_chosen',
  'legal_proposal_not_chosen',
  'legal_request_cancelled',
  'legal_request_expired',
  'legal_review_received',
  'legal_request_completed',
  'career_consultation_completed',
] as const;

export type EventType = typeof EVENT_TYPES[number];
export type Delivery = {
  deliveryId: string;
  notificationId: string;
  deviceToken: string;
  eventType: EventType;
  entityId: string;
  data: Record<string, string>;
  preferredLocale: 'ar' | 'en';
  attempt: number;
  renderVariant: 'urgent' | null;
};
export type DeliveryOutcome = 'sent' | 'retry' | 'unregistered' | 'permanent';

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
const APPLICATION_STATUSES = new Set(['shortlisted', 'rejected', 'hired']);
const VERIFICATION_STATUSES = new Set(['approved', 'rejected', 'needs_resubmission']);

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value);
}

function exactStringData(value: unknown, allowed: Set<string>): Record<string, string> | null {
  if (!isRecord(value)) return null;
  const result: Record<string, string> = {};
  for (const [key, item] of Object.entries(value)) {
    if (!allowed.has(key) || typeof item !== 'string') return null;
    result[key] = item;
  }
  return result;
}

export function parseDelivery(value: unknown): Delivery | null {
  if (!isRecord(value)) return null;
  const eventType = value.event_type;
  if (typeof eventType !== 'string' || !EVENT_TYPES.includes(eventType as EventType)) return null;
  const allowed = eventType.startsWith('urgent_') || eventType.startsWith('legal_')
    ? new Set(['request_id'])
    : eventType === 'career_consultation_completed'
    ? new Set<string>()
    : eventType === 'new_application'
    ? new Set(['job_id'])
    : eventType === 'application_status_changed'
    ? new Set(['job_id', 'status'])
    : eventType === 'pharmacy_verification_decided'
    ? new Set(['pharmacy_id', 'status'])
    : new Set(['status']);
  const data = exactStringData(value.data, allowed);
  const locale = value.preferred_locale === 'en' ? 'en' : 'ar';
  const attempt = value.attempt;
  const renderVariant = value.render_variant === 'urgent' ? 'urgent' : null;
  if (!data || typeof value.device_token !== 'string' || value.device_token.length < 20 ||
    typeof attempt !== 'number' || !Number.isInteger(attempt) || attempt < 1 || attempt > 5) return null;
  if (value.render_variant !== null && value.render_variant !== undefined &&
    value.render_variant !== 'urgent') return null;
  if (renderVariant === 'urgent' && eventType !== 'legal_request_new') return null;
  for (const key of ['delivery_id', 'notification_id', 'entity_id']) {
    if (typeof value[key] !== 'string' || !UUID.test(value[key])) return null;
  }
  if (data.job_id !== undefined && !UUID.test(data.job_id)) return null;
  if (data.pharmacy_id !== undefined && !UUID.test(data.pharmacy_id)) return null;
  if (data.request_id !== undefined && !UUID.test(data.request_id)) return null;
  if (eventType === 'application_status_changed' && !APPLICATION_STATUSES.has(data.status ?? '')) return null;
  if (eventType.endsWith('verification_decided') && !VERIFICATION_STATUSES.has(data.status ?? '')) return null;
  return {
    deliveryId: value.delivery_id as string,
    notificationId: value.notification_id as string,
    deviceToken: value.device_token,
    eventType: eventType as EventType,
    entityId: value.entity_id as string,
    data,
    preferredLocale: locale,
    attempt,
    renderVariant,
  };
}

function copy(locale: 'ar' | 'en', type: EventType,
  variant: 'urgent' | null): { title: string; body: string } {
  const ar = {
    new_application: ['طلب تقديم جديد', 'لديك طلب جديد على إحدى الوظائف.'],
    application_status_changed: ['تحديث طلب التقديم', 'تم تحديث حالة أحد طلبات التقديم.'],
    practitioner_verification_decided: ['تحديث التحقق', 'تم تحديث حالة طلب التحقق من الحساب.'],
    pharmacy_verification_decided: ['تحديث التحقق', 'تم تحديث حالة طلب التحقق من الصيدلية.'],
    urgent_request_new: ['طلب تغطية عاجل', 'يتوفر طلب جديد لتغطية يوم محدد في محافظتك.'],
    urgent_payment_confirmed: ['تم تأكيد الدفع', 'أصبح طلب التغطية العاجل مباشرًا الآن.'],
    urgent_response_received: ['استجابة جديدة', 'استجاب صيدلي لطلب التغطية العاجل.'],
    urgent_response_chosen: ['تم اختيارك', 'اختارتك الصيدلية لتغطية اليوم المحدد.'],
    urgent_response_not_chosen: ['تحديث طلب التغطية', 'تم اختيار صيدلي آخر لهذا الطلب.'],
    urgent_request_cancelled: ['أُلغي طلب التغطية', 'ألغت الصيدلية طلب التغطية المحدد.'],
    urgent_request_expired: ['انتهى طلب التغطية', 'انتهت مدة طلب التغطية العاجل.'],
    consultant_verification_decided: ['تحديث التحقق', 'تم تحديث حالة طلب التحقق من حساب المستشار القانوني.'],
    legal_request_new: variant === 'urgent'
      ? ['طلب استشارة قانونية عاجل', 'يتوفر طلب قانوني عاجل جديد في تخصصك.']
      : ['طلب استشارة قانونية جديد', 'يتوفر طلب قانوني جديد في تخصصك.'],
    legal_direct_inquiry: ['استشارة قانونية مباشرة', 'لديك طلب استشارة قانونية مباشر جديد.'],
    legal_proposal_received: ['عرض قانوني جديد', 'وصل عرض جديد على أحد طلبات الاستشارة القانونية.'],
    legal_proposal_chosen: ['تم اختيار عرضك', 'تم اختيار عرضك لأحد طلبات الاستشارة القانونية.'],
    legal_proposal_not_chosen: ['تحديث عرض قانوني', 'تم اختيار عرض آخر لطلب الاستشارة القانونية.'],
    legal_request_cancelled: ['أُلغي طلب الاستشارة', 'تم إلغاء طلب الاستشارة القانونية المحدد.'],
    legal_request_expired: ['انتهى طلب الاستشارة', 'انتهت مدة أحد طلبات الاستشارة القانونية.'],
    legal_review_received: ['تقييم قانوني جديد', 'تلقيت تقييمًا جديدًا بعد استشارة قانونية مكتملة.'],
    legal_request_completed: ['اكتملت الاستشارة', 'تم إنهاء الاستشارة. اضغط هنا لتقييم الخدمة.'],
    career_consultation_completed: ['اكتملت الاستشارة المهنية', 'يمكنك الآن تقييم الخدمة من داخل التطبيق.'],
  } as const;
  const en = {
    new_application: ['New application', 'You have a new application for one of your jobs.'],
    application_status_changed: ['Application update', 'The status of one of your applications was updated.'],
    practitioner_verification_decided: ['Verification update', 'Your account verification request was updated.'],
    pharmacy_verification_decided: ['Verification update', 'Your pharmacy verification request was updated.'],
    urgent_request_new: ['Urgent coverage request', 'A new request is available in your governorate.'],
    urgent_payment_confirmed: ['Payment confirmed', 'Your urgent coverage request is now live.'],
    urgent_response_received: ['New response', 'A pharmacist responded to your urgent coverage request.'],
    urgent_response_chosen: ['You were selected', 'The pharmacy selected you for the requested coverage.'],
    urgent_response_not_chosen: ['Coverage request update', 'Another pharmacist was selected for this request.'],
    urgent_request_cancelled: ['Coverage request cancelled', 'The pharmacy cancelled the selected coverage request.'],
    urgent_request_expired: ['Coverage request expired', 'Your urgent coverage request has expired.'],
    consultant_verification_decided: ['Verification update', 'Your legal consultant verification request was updated.'],
    legal_request_new: variant === 'urgent'
      ? ['Urgent legal consultation', 'A new urgent legal request is available in your specialty.']
      : ['New legal consultation', 'A new legal request is available in your specialty.'],
    legal_direct_inquiry: ['Direct legal inquiry', 'You have received a new direct legal consultation request.'],
    legal_proposal_received: ['New legal proposal', 'A new proposal was received for one of your legal requests.'],
    legal_proposal_chosen: ['Your proposal was selected', 'Your proposal was selected for a legal consultation request.'],
    legal_proposal_not_chosen: ['Legal proposal update', 'Another proposal was selected for the legal consultation request.'],
    legal_request_cancelled: ['Legal request cancelled', 'The selected legal consultation request was cancelled.'],
    legal_request_expired: ['Legal request expired', 'One of your legal consultation requests has expired.'],
    legal_review_received: ['New legal review', 'You received a new review after a completed legal consultation.'],
    legal_request_completed: ['Consultation completed', 'Your consultation is complete. Tap here to rate the service.'],
    career_consultation_completed: ['Career consultation completed', 'You can now rate the service in the app.'],
  } as const;
  const [title, body] = (locale === 'ar' ? ar : en)[type];
  return { title, body };
}

export function stableNotificationId(uuid: string): number {
  let hash = 2166136261;
  for (const byte of new TextEncoder().encode(uuid)) {
    hash ^= byte;
    hash = Math.imul(hash, 16777619);
  }
  return (hash >>> 0) % 2_147_483_646 + 1;
}

export function buildFcmMessage(delivery: Delivery): Record<string, unknown> {
  const { title, body } = copy(delivery.preferredLocale, delivery.eventType,
    delivery.renderVariant);
  const routePayload = {
    notification_id: delivery.notificationId,
    event_type: delivery.eventType,
    entity_id: delivery.entityId,
    ...delivery.data,
  };
  const channelKey = delivery.eventType === 'new_application' ||
    delivery.eventType.startsWith('urgent_') || delivery.eventType.startsWith('legal_')
    ? 'job_updates' : 'account_updates';
  const content = JSON.stringify({
    id: stableNotificationId(delivery.notificationId),
    channelKey,
    title,
    body,
    displayOnForeground: true,
    displayOnBackground: true,
    notificationLayout: 'Default',
    privacy: 'Private',
    payload: routePayload,
  });
  return {
    message: {
      token: delivery.deviceToken,
      notification: { title, body },
      data: { content },
      android: {
        priority: 'high',
        ttl: '86400s',
        notification: {
          icon: 'res_notification_icon',
          channel_id: channelKey,
        },
      },
    },
  };
}

export function classifyFcmResponse(status: number, body: unknown): DeliveryOutcome {
  if (status >= 200 && status < 300) return 'sent';
  const error = isRecord(body) && isRecord(body.error) ? body.error : null;
  const code = error && typeof error.status === 'string' ? error.status : '';
  const details = error && Array.isArray(error.details) ? error.details : [];
  const fcmCode = details.find((item) => isRecord(item) &&
    item['@type'] === 'type.googleapis.com/google.firebase.fcm.v1.FcmError');
  const registrationInvalid = isRecord(fcmCode) &&
    (fcmCode.errorCode === 'UNREGISTERED' || fcmCode.errorCode === 'INVALID_ARGUMENT');
  if (code === 'UNREGISTERED' || registrationInvalid) return 'unregistered';
  if (status === 408 || status === 429 || status >= 500 || status === 401 || status === 403) return 'retry';
  return 'permanent';
}
