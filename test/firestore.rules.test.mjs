// firebase emulators:exec --project demo-orders-rules --only auth,firestore "node --test test/firestore.rules.test.mjs"
import assert from 'node:assert/strict';
import test from 'node:test';

function emulator(host) {
  assert.match(host, /^(localhost|127\.0\.0\.1):\d+$/);
  return `http://${host}`;
}

const auth = emulator(process.env.FIREBASE_AUTH_EMULATOR_HOST);
const firestore = emulator(process.env.FIRESTORE_EMULATOR_HOST);
const documents = 'projects/demo-orders-rules/databases/(default)/documents';
const order = '/orderStatus/CFC0060300';

async function request(url, method, token, body, expected = 200) {
  const headers = { 'Content-Type': 'application/json' };
  if (token) headers.Authorization = `Bearer ${token}`;
  const response = await fetch(url, {
    method, headers, body: JSON.stringify(body),
  });
  assert.equal(response.status, expected, `${method} ${url}: ${response.status}`);
  return response.json();
}

test('only signed-in users can read statuses and no client can write', async () => {
  const { idToken } = await request(
    `${auth}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo`,
    'POST', null, { returnSecureToken: true },
  );
  assert.ok(idToken);
  const url = `${firestore}/v1/${documents}`;
  const delivered = {
    fields: {
      status: { stringValue: 'Delivered' },
      merchantId: { stringValue: 'MC-0002' },
      updatedAt: { timestampValue: new Date().toISOString() },
    },
  };
  // The emulator accepts the owner token for server-side fixture setup.
  await request(url + order, 'PATCH', 'owner', delivered);
  const query = {
    structuredQuery: {
      from: [{ collectionId: 'orderStatus' }],
      where: {
        fieldFilter: {
          field: { fieldPath: '__name__' },
          op: 'IN',
          value: {
            arrayValue: { values: [{ referenceValue: documents + order }] },
          },
        },
      },
    },
  };
  await request(url + order, 'GET', null, undefined, 403);
  await request(url + ':runQuery', 'POST', null, query, 403);
  await request(url + order, 'GET', idToken);
  const rows = await request(url + ':runQuery', 'POST', idToken, query);
  assert.equal(rows[0].document.fields.status.stringValue, 'Delivered');
  await request(url + '/orders/CF0003034', 'GET', idToken, undefined, 403);
  await request(url + order + '/private/doc', 'GET', idToken, undefined, 403);

  const cancelled = {
    fields: { ...delivered.fields, status: { stringValue: 'Cancelled' } },
  };
  for (const token of [null, idToken]) {
    await request(url + '/orderStatus/CF0003034', 'PATCH', token, delivered, 403);
    await request(url + order, 'PATCH', token, cancelled, 403);
    await request(url + order, 'DELETE', token, undefined, 403);
  }
});
