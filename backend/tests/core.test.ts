import { describe, it, before } from 'node:test';
import assert from 'node:assert/strict';

// Set minimal valid env BEFORE importing app modules
process.env.NODE_ENV = 'test';
process.env.DATABASE_URL = 'postgresql://blindcode:test@127.0.0.1:5432/blindcode_test';
process.env.DATABASE_SSL = 'false';
process.env.JWT_SECRET = 'unit_test_secret_key_that_is_at_least_32_characters';
process.env.CORS_ORIGIN = 'https://blindcode-web.onrender.com,https://blindcode-web-*.onrender.com';

let cryptoMod: typeof import('../src/security/crypto.js');
let securityMod: typeof import('../src/middleware/security.js');
let runsMod: typeof import('../src/routes/runs.js');
let appMod: typeof import('../src/app.js');

before(async () => {
  cryptoMod = await import('../src/security/crypto.js');
  securityMod = await import('../src/middleware/security.js');
  runsMod = await import('../src/routes/runs.js');
  appMod = await import('../src/app.js');
});

describe('BlindCode crypto security', () => {
  it('hashes and verifies valid passwords and rejects wrong passwords', async () => {
    const hash = await cryptoMod.hashPassword('StrongPassword!123');
    assert.ok(hash.startsWith('scrypt$16384$'));
    assert.equal(await cryptoMod.verifyPassword('StrongPassword!123', hash), true);
    assert.equal(await cryptoMod.verifyPassword('WrongPassword', hash), false);
  });

  it('rejects malformed hashes and invalid scrypt cost without throwing', async () => {
    assert.equal(await cryptoMod.verifyPassword('pw', ''), false);
    assert.equal(await cryptoMod.verifyPassword('pw', 'bcrypt$10$salt$hash'), false);
    assert.equal(await cryptoMod.verifyPassword('pw', 'scrypt$999$abcd$' + '00'.repeat(64)), false);
    assert.equal(await cryptoMod.verifyPassword('pw', 'scrypt$16384$abcd$nothex'), false);
    assert.equal(await cryptoMod.verifyPassword('pw', cryptoMod.DUMMY_PASSWORD_HASH), false);
  });

  it('signs and verifies JWT auth tokens', () => {
    const token = cryptoMod.signAuthToken({ sub: 'user-123', username: 'akira' });
    const decoded = cryptoMod.verifyAuthToken(token);
    assert.deepEqual(decoded, { sub: 'user-123', username: 'akira' });
    assert.equal(cryptoMod.verifyAuthToken('invalid.jwt.token'), null);
  });
});

describe('BlindCode CORS & run metrics', () => {
  it('matches exact and wildcard origins without suffix spoofing', () => {
    const allowed = ['https://blindcode-web.onrender.com', 'https://blindcode-web-*.onrender.com'];
    assert.equal(securityMod.isOriginAllowed('https://blindcode-web.onrender.com', allowed), true);
    assert.equal(securityMod.isOriginAllowed('https://blindcode-web-pr42.onrender.com', allowed), true);
    assert.equal(securityMod.isOriginAllowed('https://blindcode-web.onrender.com.evil.com', allowed), false);
    assert.equal(securityMod.isOriginAllowed('https://evil.com', allowed), false);
  });

  it('computes WPM, accuracy, and enforces anti-cheat sanity bounds', () => {
    const normal = runsMod.computeRunMetrics({
      durationMs: 60_000,
      charsCorrect: 300,
      charsIncorrect: 15,
    });
    assert.equal(normal.computedWpm, 60);
    assert.equal(normal.computedRawWpm, 63);
    assert.equal(normal.plausible, true);

    const cheating = runsMod.computeRunMetrics({
      durationMs: 5_000,
      charsCorrect: 500,
      charsIncorrect: 0,
    });
    assert.equal(cheating.plausible, false);
  });
});

describe('BlindCode Express app health & headers', () => {
  it('serves lightweight /api/health without touching DB and returns 404 JSON on unknown routes', async () => {
    const app = appMod.createApp();
    const server = await new Promise<import('node:http').Server>((resolve) => {
      const s = app.listen(0, '127.0.0.1', () => resolve(s));
    });

    try {
      const addr = server.address() as { port: number };
      const base = `http://127.0.0.1:${addr.port}`;

      const healthRes = await fetch(`${base}/api/health`);
      assert.equal(healthRes.status, 200);
      const healthBody = (await healthRes.json()) as { status: string };
      assert.equal(healthBody.status, 'ok');
      assert.equal(healthRes.headers.get('x-content-type-options'), 'nosniff');
      assert.equal(healthRes.headers.get('x-frame-options'), 'DENY');
      assert.equal(healthRes.headers.get('cache-control'), 'no-store');

      const notFoundRes = await fetch(`${base}/api/does-not-exist`);
      assert.equal(notFoundRes.status, 404);
      const notFoundBody = (await notFoundRes.json()) as { error: string };
      assert.equal(notFoundBody.error, 'Not found');
    } finally {
      await new Promise<void>((resolve) => server.close(() => resolve()));
    }
  });
});
