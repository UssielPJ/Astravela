import type { Messaging } from "firebase-admin/messaging";

export type NotificationCategory =
  | "lunarPhases"
  | "seasons"
  | "eclipses"
  | "conjunctions"
  | "meteorShowers"
  | "planets"
  | "comets"
  | "asteroids"
  | "satellites"
  | "iss"
  | "auroras"
  | "solarActivity"
  | "favorableConditions";

export interface PublicEvent {
  id: string;
  category: NotificationCategory;
  title: string;
  maximumUtc: string;
  expiresAtUtc: string;
  temporalPrecision: "minute" | "hour" | "day" | "interval";
  sourceRevision: string;
  provenance: "calculated" | "forecast" | "observed" | "editorial";
}

export interface DeviceRegistration {
  id: string;
  ownerUid: string;
  installationId: string;
  categories: NotificationCategory[];
  regionCode?: string;
  createdAtUtc: string;
  expiresAtUtc: string;
  revokedAtUtc?: string;
}

export interface NotificationJob {
  id: string;
  idempotencyKey: string;
  eventId: string;
  eventVersion: string;
  registrationId: string;
  title: string;
  body: string;
  category: NotificationCategory;
  deepLink: string;
  scheduledAtUtc: string;
  expiresAtUtc: string;
  status: "pending" | "claimed" | "accepted" | "failed" | "cancelled";
  attemptCount: number;
  leaseOwner?: string;
  leaseUntilUtc?: string;
}

export interface SendAcceptance {
  accepted: boolean;
  providerMessageId?: string;
  errorCode?: string;
}

export interface NotificationSender {
  send(job: NotificationJob, registration: DeviceRegistration): Promise<SendAcceptance>;
}

export interface NotificationJobStore {
  claimDue(nowUtc: Date, workerId: string, limit: number): Promise<NotificationJob[]>;
  findRegistration(id: string): Promise<DeviceRegistration | undefined>;
  complete(jobId: string, workerId: string, result: SendAcceptance): Promise<void>;
  cancel(jobId: string, reason: string): Promise<void>;
}

const allowedDeepLink = /^\/(alertas|eventos|evento\/[^/?#]+|cielo|pronostico)(\?.*)?$/;

export function validateJob(job: NotificationJob, nowUtc: Date): string | undefined {
  if (!job.id || !job.idempotencyKey || !job.eventId || !job.registrationId) {
    return "missing-identity";
  }
  if (job.title.length === 0 || job.title.length > 120 || job.body.length > 500) {
    return "invalid-content";
  }
  if (!allowedDeepLink.test(job.deepLink) || job.deepLink.includes("://")) {
    return "invalid-deep-link";
  }
  const expires = new Date(job.expiresAtUtc);
  if (Number.isNaN(expires.valueOf()) || expires <= nowUtc) return "expired";
  return undefined;
}

export function createJob(
  event: PublicEvent,
  registration: DeviceRegistration,
  scheduledAtUtc: Date,
): NotificationJob | undefined {
  if (event.temporalPrecision !== "minute" && event.temporalPrecision !== "hour") {
    return undefined;
  }
  if (!registration.categories.includes(event.category) || registration.revokedAtUtc) {
    return undefined;
  }
  const idempotencyKey = [
    "notification-v1",
    event.id,
    event.sourceRevision,
    registration.id,
    scheduledAtUtc.toISOString(),
  ].join("|");
  return {
    id: stableId(idempotencyKey),
    idempotencyKey,
    eventId: event.id,
    eventVersion: event.sourceRevision,
    registrationId: registration.id,
    title: event.title,
    body: "Aviso astronómico informativo",
    category: event.category,
    deepLink: `/evento/${encodeURIComponent(event.id)}`,
    scheduledAtUtc: scheduledAtUtc.toISOString(),
    expiresAtUtc: event.expiresAtUtc,
    status: "pending",
    attemptCount: 0,
  };
}

export class NotificationProcessor {
  constructor(
    private readonly store: NotificationJobStore,
    private readonly sender: NotificationSender,
    private readonly workerId: string,
  ) {}

  async process(nowUtc: Date, limit = 100): Promise<{ accepted: number; rejected: number }> {
    const jobs = await this.store.claimDue(nowUtc, this.workerId, Math.min(limit, 100));
    let accepted = 0;
    let rejected = 0;
    for (const job of jobs) {
      const invalid = validateJob(job, nowUtc);
      const registration = await this.store.findRegistration(job.registrationId);
      if (invalid || !registration || registration.revokedAtUtc || new Date(registration.expiresAtUtc) <= nowUtc) {
        await this.store.cancel(job.id, invalid ?? "registration-unavailable");
        rejected++;
        continue;
      }
      const result = await this.sender.send(job, registration);
      await this.store.complete(job.id, this.workerId, result);
      result.accepted ? accepted++ : rejected++;
    }
    return { accepted, rejected };
  }
}

export class FirebaseAdminSender implements NotificationSender {
  constructor(private readonly messaging: Messaging) {}

  async send(job: NotificationJob, registration: DeviceRegistration): Promise<SendAcceptance> {
    try {
      const providerMessageId = await this.messaging.send({
        token: registration.installationId,
        data: {
          messageId: job.id,
          title: job.title,
          body: job.body,
          category: job.category,
          deepLink: job.deepLink,
          createdAtUtc: new Date().toISOString(),
          expiresAtUtc: job.expiresAtUtc,
        },
      });
      // FCM acceptance is not evidence of delivery to a device.
      return { accepted: true, providerMessageId };
    } catch (error) {
      return {
        accepted: false,
        errorCode: error instanceof Error ? error.name : "unknown-send-error",
      };
    }
  }
}

export class MockNotificationSender implements NotificationSender {
  readonly sent: string[] = [];
  constructor(private readonly acceptance: SendAcceptance = { accepted: true, providerMessageId: "mock" }) {}
  async send(job: NotificationJob): Promise<SendAcceptance> {
    this.sent.push(job.id);
    return this.acceptance;
  }
}

export class InMemoryNotificationJobStore implements NotificationJobStore {
  readonly jobs = new Map<string, NotificationJob>();
  readonly registrations = new Map<string, DeviceRegistration>();
  readonly cancellationReasons = new Map<string, string>();

  async claimDue(nowUtc: Date, workerId: string, limit: number): Promise<NotificationJob[]> {
    const claimed: NotificationJob[] = [];
    const leaseUntil = new Date(nowUtc.getTime() + 60_000).toISOString();
    for (const job of this.jobs.values()) {
      if (claimed.length >= limit) break;
      const leaseExpired = !job.leaseUntilUtc || new Date(job.leaseUntilUtc) <= nowUtc;
      if (job.status !== "pending" || !leaseExpired || new Date(job.scheduledAtUtc) > nowUtc) continue;
      const next = { ...job, status: "claimed" as const, leaseOwner: workerId, leaseUntilUtc: leaseUntil };
      this.jobs.set(job.id, next);
      claimed.push(next);
    }
    return claimed;
  }

  async findRegistration(id: string): Promise<DeviceRegistration | undefined> {
    return this.registrations.get(id);
  }

  async complete(jobId: string, workerId: string, result: SendAcceptance): Promise<void> {
    const job = this.jobs.get(jobId);
    if (!job || job.leaseOwner !== workerId || job.status !== "claimed") return;
    this.jobs.set(jobId, {
      ...job,
      status: result.accepted ? "accepted" : "failed",
      attemptCount: job.attemptCount + 1,
      leaseOwner: undefined,
      leaseUntilUtc: undefined,
    });
  }

  async cancel(jobId: string, reason: string): Promise<void> {
    const job = this.jobs.get(jobId);
    if (job) this.jobs.set(jobId, { ...job, status: "cancelled" });
    this.cancellationReasons.set(jobId, reason);
  }
}

function stableId(value: string): string {
  let hash = 0x811c9dc5;
  for (const character of value) {
    hash ^= character.codePointAt(0) ?? 0;
    hash = Math.imul(hash, 0x01000193) >>> 0;
  }
  return `job-${hash.toString(16)}`;
}
