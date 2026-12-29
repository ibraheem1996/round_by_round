import assert from 'node:assert/strict';
import { test } from 'node:test';

const project = 'demo-round-by-round-workouts';
const firestore = process.env.FIRESTORE_EMULATOR_HOST;
const auth = process.env.FIREBASE_AUTH_EMULATOR_HOST;
assert.match(firestore ?? '', /^(localhost|127\.0\.0\.1):\d+$/);
assert.match(auth ?? '', /^(localhost|127\.0\.0\.1):\d+$/);

const database = `projects/${project}/databases/(default)/documents`;
const base = `http://${firestore}/v1/${database}`;
const string = (stringValue) => ({ stringValue });
const timestamp = (timestampValue) => ({ timestampValue });
const startedAt = timestamp('2026-12-01T12:00:00Z');
const completed = {
  name: string('Workout'),
  status: string('completed'),
  source: string('empty'),
  sourceId: { nullValue: null },
  bodyWeightKg: { doubleValue: 76.5 },
  startedAt,
  timerStartedAt: startedAt,
  finishedAt: timestamp('2026-12-01T12:45:00Z'),
  createdAt: startedAt,
  deletedAt: { nullValue: null },
  exercises: { arrayValue: { values: [] } },
};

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

async function expectStatus(account, path, status, options = {}) {
  const response = await fetch(`${base}${path}`, {
    ...options,
    headers: {
      'Content-Type': 'application/json',
      ...(account && { Authorization: `Bearer ${account.idToken}` }),
    },
  });
  assert.equal(response.status, status, await response.text());
}

function write(account, path, fields, status, serverTime = true) {
  const write = { update: { name: `${database}/${path}`, fields } };
  if (serverTime) {
    write.updateTransforms = [{ fieldPath: 'updatedAt', setToServerValue: 'REQUEST_TIME' }];
  }
  return expectStatus(account, ':commit', status, {
    method: 'POST',
    body: JSON.stringify({ writes: [write] }),
  });
}

test('allows owner creation, reads and identical retries only for completed workouts', async () => {
  const [owner, other] = await Promise.all([signIn(), signIn()]);
  const collection = `users/${owner.localId}/workouts`;
  const path = `${collection}/workout_abcdefghijklmnopqrst`;
  const newPath = `${collection}/workout_ABCDEFGHIJKLMNOPQRST`;

  await write(owner, path, completed, 200);
  await write(owner, path, completed, 200);
  await expectStatus(owner, `/${path}`, 200);
  await expectStatus(owner, `/${collection}`, 200);
  await expectStatus(other, `/${path}`, 403);
  await expectStatus(other, `/${collection}`, 403);
  await expectStatus(null, `/${path}`, 403);
  await write(other, newPath, completed, 403);
  await write(owner, path, { ...completed, name: string('Edited') }, 403);
  await expectStatus(owner, `/${path}`, 403, { method: 'DELETE' });

  await write(owner, newPath, { ...completed, status: string('active') }, 403);
  await write(owner, newPath, { ...completed, bodyWeightKg: { doubleValue: 'Infinity' } }, 403);
  await write(owner, newPath, { ...completed, finishedAt: timestamp('2026-11-30T12:00:00Z') }, 403);
  await write(owner, newPath, { ...completed, durationSeconds: { integerValue: '2700' } }, 403);
  await write(owner, newPath, { ...completed, updatedAt: startedAt }, 403, false);
  await write(owner, newPath, {
    ...completed,
    source: string('routine'),
    sourceId: string('routine_abcdefghijklmnopqrst'),
  }, 200);
});
