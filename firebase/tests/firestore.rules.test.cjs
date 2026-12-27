const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');
const {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} = require('@firebase/rules-unit-testing');
const { doc, getDoc, setDoc } = require('firebase/firestore');

let environment;

test.before(async () => {
  environment = await initializeTestEnvironment({
    projectId: 'astravela-demo-local',
    firestore: {
      rules: fs.readFileSync(
        path.join(__dirname, '..', 'firestore.rules'),
        'utf8',
      ),
    },
  });
  await environment.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), 'publicEvents', 'event-1'), {
      title: 'Evento público',
    });
    await setDoc(doc(context.firestore(), 'notificationJobs', 'job-1'), {
      status: 'pending',
    });
  });
});

test.after(async () => {
  await environment?.cleanup();
});

test('anonymous clients can read the public catalog but cannot write it', async () => {
  const db = environment.unauthenticatedContext().firestore();
  await assertSucceeds(getDoc(doc(db, 'publicEvents', 'event-1')));
  await assertFails(setDoc(doc(db, 'publicEvents', 'event-2'), { title: 'fake' }));
});

test('private preferences are owner-only', async () => {
  const owner = environment.authenticatedContext('owner-1').firestore();
  const other = environment.authenticatedContext('other-1').firestore();
  const target = doc(owner, 'users', 'owner-1', 'preferences', 'alerts');
  await assertSucceeds(setDoc(target, { lunarPhases: true }));
  await assertSucceeds(getDoc(target));
  await assertFails(getDoc(doc(other, 'users', 'owner-1', 'preferences', 'alerts')));
});

test('device registrations reject precise coordinate fields', async () => {
  const db = environment.authenticatedContext('owner-1').firestore();
  const target = doc(db, 'users', 'owner-1', 'deviceRegistrations', 'device-1');
  await assertSucceeds(setDoc(target, {
    installationId: 'private-installation',
    categories: ['lunarPhases'],
    regionCode: 'MX-NLE',
    createdAtUtc: '2027-01-01T00:00:00Z',
    expiresAtUtc: '2027-02-01T00:00:00Z',
  }));
  await assertFails(setDoc(target, {
    installationId: 'private-installation',
    categories: ['lunarPhases'],
    latitude: 25.1,
    longitude: -99.8,
  }));
});

test('notification jobs remain server-only even for authenticated clients', async () => {
  const db = environment.authenticatedContext('owner-1').firestore();
  await assertFails(getDoc(doc(db, 'notificationJobs', 'job-1')));
  await assertFails(setDoc(doc(db, 'notificationJobs', 'job-2'), { status: 'pending' }));
});
