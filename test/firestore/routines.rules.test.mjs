import assert from 'node:assert/strict';
import { before, test } from 'node:test';

const project = 'demo-round-by-round-routines';
const firestore = process.env.FIRESTORE_EMULATOR_HOST;
const auth = process.env.FIREBASE_AUTH_EMULATOR_HOST;
assert.ok(firestore && auth, 'Run with the local Firestore and Auth emulators.');
assert.match(firestore, /^(localhost|127\.0\.0\.1):\d+$/);
assert.match(auth, /^(localhost|127\.0\.0\.1):\d+$/);

const database = `projects/${project}/databases/(default)/documents`;
const base = `http://${firestore}/v1/${database}`;
const id = 'routine_abcdefghijklmnopqrst';
const deletedId = 'routine_ABCDEFGHIJKLMNOPQRST';
const createdAt = { timestampValue: '2026-12-01T12:00:00Z' };
const deletedAt = { timestampValue: '2026-12-02T12:00:00Z' };
const string = (stringValue) => ({ stringValue });
const exercises = (...ids) => ({ arrayValue: { values: ids.map(string) } });
const live = {
  name: string('Strength'),
  createdAt,
  deletedAt: { nullValue: null },
  exerciseIds: exercises(),
};

let owner;
let other;
let collection;

async function signIn() {
  const response = await fetch(
    `http://${auth}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo-key`,
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ returnSecureToken: true }),
    },
  );
  assert.equal(response.status, 200);
  return response.json();
}

before(async () => {
  [owner, other] = await Promise.all([signIn(), signIn()]);
  collection = `users/${owner.localId}/routines`;
});

function request(path, account, options = {}) {
  const headers = { 'Content-Type': 'application/json' };
  if (account) headers.Authorization = `Bearer ${account.idToken}`;
  return fetch(`${base}${path}`, { ...options, headers });
}

async function expectStatus(responsePromise, expected) {
  const response = await responsePromise;
  const body = await response.text();
  assert.equal(response.status, expected, body);
}

function write(path, account, fields, serverTime = true) {
  const write = { update: { name: `${database}/${path}`, fields } };
  if (serverTime) {
    write.updateTransforms = [{ fieldPath: 'updatedAt', setToServerValue: 'REQUEST_TIME' }];
  }
  return request(':commit', account, {
    method: 'POST',
    body: JSON.stringify({ writes: [write] }),
  });
}

test('owner can create, list and rename, with no cross-account or unauthenticated access', async () => {
  const path = `${collection}/${id}`;
  await expectStatus(write(path, owner, live), 200);
  await expectStatus(request(`/${path}`, owner), 200);
  await expectStatus(request(`/${collection}`, owner), 200);
  await expectStatus(write(path, owner, { ...live, name: { stringValue: 'أرجل 🦵' } }), 200);
  await expectStatus(request(`/${path}`, other), 403);
  await expectStatus(request(`/${collection}`, other), 403);
  await expectStatus(write(path, other, live), 403);
  await expectStatus(request(`/${path}`), 403);
});

test('validates IDs, full payload, name, timestamps and immutable creation time', async () => {
  const path = `${collection}/${id}`;
  await expectStatus(write(`${collection}/bad-id`, owner, live), 403);
  await expectStatus(write(path, owner, { ...live, revision: { integerValue: '1' } }), 403);
  await expectStatus(write(path, owner, { name: live.name, createdAt }), 403);
  await expectStatus(write(path, owner, { ...live, name: { stringValue: ' \t\n ' } }), 403);
  await expectStatus(write(path, owner, { ...live, deletedAt: string('bad') }), 403);
  await expectStatus(write(path, owner, { ...live, exerciseIds: string('not a list') }), 403);
  await expectStatus(write(path, owner, { ...live, exerciseIds: exercises('builtin:row', 'builtin:row') }), 403);
  await expectStatus(write(path, owner, { ...live, deletedAt, exerciseIds: exercises('builtin:row') }), 403);
  await expectStatus(write(path, owner, { ...live, updatedAt: createdAt }, false), 403);
  await expectStatus(write(path, owner, { ...live, createdAt: deletedAt }), 403);
});

test('owner can write ordered content and a legacy-shaped write cannot erase it', async () => {
  const path = `${collection}/${id}`;
  const orderedIds = exercises('builtin:row', 'custom_00000000000000000001');
  await expectStatus(write(path, owner, { ...live, exerciseIds: orderedIds }), 200);
  const response = await request(`/${path}`, owner);
  assert.equal(response.status, 200);
  assert.deepEqual((await response.json()).fields.exerciseIds, orderedIds);
  const { exerciseIds, ...legacyLive } = live;
  await expectStatus(write(path, owner, legacyLive), 403);
});

test('custom exercise activity and tracking are fixed from creation', async () => {
  const path = `users/${owner.localId}/customExercises/custom_00000000000000000001`;
  const exercise = {
    name: string('Press'),
    group: string('chest'),
    trackingType: string('weightReps'),
    equipment: { nullValue: null },
    note: { nullValue: null },
    createdAt,
    deletedAt: { nullValue: null },
  };
  await expectStatus(write(path, owner, exercise), 200);
  await expectStatus(write(path, owner, { ...exercise, trackingType: string('repsOnly') }), 403);
  await expectStatus(write(path, owner, {
    ...exercise,
    group: string('cardio'),
    trackingType: string('duration'),
  }), 403);
  const edited = { ...exercise, group: string('back'), name: string('Row'), note: string('Note') };
  await expectStatus(write(path, owner, edited), 200);
  await expectStatus(write(path, owner, { ...edited, deletedAt }), 200);
  await expectStatus(write(path, owner, { ...edited, deletedAt }), 200);
  await expectStatus(write(path, owner, edited), 403);
});

test('soft deletion, tombstone creation and identical replay are allowed; revival and hard deletion are denied', async () => {
  const path = `${collection}/${id}`;
  const removed = { ...live, name: { stringValue: 'أرجل 🦵' }, deletedAt };
  await expectStatus(write(path, owner, removed), 200);
  await expectStatus(write(path, owner, removed), 200);
  await expectStatus(write(`${collection}/${deletedId}`, owner, { ...live, deletedAt }), 200);
  await expectStatus(write(path, owner, live), 403);
  await expectStatus(write(path, owner, { ...removed, deletedAt: createdAt }), 403);
  await expectStatus(request(`/${path}`, owner, { method: 'DELETE' }), 403);
});

test('owner weight rules still accept a valid weight and reject an invalid one', async () => {
  const path = `users/${owner.localId}`;
  await expectStatus(write(path, owner, { bodyWeightKg: { doubleValue: 80.5 } }, false), 200);
  await expectStatus(write(path, owner, { bodyWeightKg: { doubleValue: 80.2 } }, false), 403);
});
