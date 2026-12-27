import assert from "node:assert/strict";
import test from "node:test";
import {
  createJob,
  InMemoryNotificationJobStore,
  MockNotificationSender,
  NotificationProcessor,
  type DeviceRegistration,
  type PublicEvent,
} from "./notifications.js";

const now = new Date("2027-01-01T00:00:00.000Z");
const event: PublicEvent = {
  id: "local:lunar:2027-01",
  category: "lunarPhases",
  title: "Luna llena",
  maximumUtc: "2027-01-02T00:00:00.000Z",
  expiresAtUtc: "2027-01-03T00:00:00.000Z",
  temporalPrecision: "minute",
  sourceRevision: "catalog-v1:1",
  provenance: "calculated",
};
const registration: DeviceRegistration = {
  id: "registration-1",
  ownerUid: "owner-1",
  installationId: "mock-installation-id",
  categories: ["lunarPhases"],
  createdAtUtc: "2026-12-01T00:00:00.000Z",
  expiresAtUtc: "2027-02-01T00:00:00.000Z",
};

test("job identities are deterministic across retries", () => {
  const first = createJob(event, registration, now);
  const second = createJob(event, registration, now);
  assert.ok(first);
  assert.equal(first.id, second?.id);
  assert.equal(first.idempotencyKey, second?.idempotencyKey);
});

test("imprecise events and unsubscribed registrations create no job", () => {
  assert.equal(createJob({ ...event, temporalPrecision: "interval" }, registration, now), undefined);
  assert.equal(createJob(event, { ...registration, categories: [] }, now), undefined);
});

test("processor claims and sends a job exactly once", async () => {
  const store = new InMemoryNotificationJobStore();
  const sender = new MockNotificationSender();
  const job = createJob(event, registration, now);
  assert.ok(job);
  store.jobs.set(job.id, job);
  store.registrations.set(registration.id, registration);
  const processor = new NotificationProcessor(store, sender, "worker-a");
  assert.deepEqual(await processor.process(now), { accepted: 1, rejected: 0 });
  assert.deepEqual(await processor.process(now), { accepted: 0, rejected: 0 });
  assert.deepEqual(sender.sent, [job.id]);
  assert.equal(store.jobs.get(job.id)?.status, "accepted");
});

test("expired jobs and revoked registrations are cancelled without send", async () => {
  const store = new InMemoryNotificationJobStore();
  const sender = new MockNotificationSender();
  const job = createJob(event, registration, now);
  assert.ok(job);
  store.jobs.set(job.id, { ...job, expiresAtUtc: "2026-12-31T23:00:00.000Z" });
  store.registrations.set(registration.id, registration);
  const result = await new NotificationProcessor(store, sender, "worker-a").process(now);
  assert.deepEqual(result, { accepted: 0, rejected: 1 });
  assert.equal(store.jobs.get(job.id)?.status, "cancelled");
  assert.deepEqual(sender.sent, []);
});

test("FCM acceptance is recorded as accepted, not delivered", async () => {
  const store = new InMemoryNotificationJobStore();
  const sender = new MockNotificationSender({ accepted: true, providerMessageId: "fcm-accepted" });
  const job = createJob(event, registration, now);
  assert.ok(job);
  store.jobs.set(job.id, job);
  store.registrations.set(registration.id, registration);
  await new NotificationProcessor(store, sender, "worker-a").process(now);
  assert.equal(store.jobs.get(job.id)?.status, "accepted");
  assert.equal("delivered" in (store.jobs.get(job.id) ?? {}), false);
});
