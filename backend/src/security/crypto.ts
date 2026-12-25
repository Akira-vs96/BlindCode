import crypto from 'node:crypto';
import jwt from 'jsonwebtoken';
import { env } from '../config/env.js';

const SCRYPT_KEYLEN = 64;
const SCRYPT_COST = 16384;
const MIN_SCRYPT_COST = 1024;
const MAX_SCRYPT_COST = 131072;

// Valid pre-computed scrypt format dummy hash to equalize login timing when username does not exist
export const DUMMY_PASSWORD_HASH =
  `scrypt$${SCRYPT_COST}$00000000000000000000000000000000$${'00'.repeat(SCRYPT_KEYLEN)}`;

function isValidScryptCost(cost: number): boolean {
  return (
    Number.isInteger(cost) &&
    cost >= MIN_SCRYPT_COST &&
    cost <= MAX_SCRYPT_COST &&
    (cost & (cost - 1)) === 0
  );
}

export async function hashPassword(password: string): Promise<string> {
  const salt = crypto.randomBytes(16).toString('hex');
  const derived = await new Promise<Buffer>((resolve, reject) => {
    crypto.scrypt(password, salt, SCRYPT_KEYLEN, { N: SCRYPT_COST }, (err, key) => {
      if (err) reject(err);
      else resolve(key);
    });
  });
  return `scrypt$${SCRYPT_COST}$${salt}$${derived.toString('hex')}`;
}

export async function verifyPassword(password: string, storedHash: string): Promise<boolean> {
  try {
    const parts = storedHash.split('$');
    if (parts.length !== 4 || parts[0] !== 'scrypt') return false;
    const cost = Number(parts[1]);
    const salt = parts[2];
    const expectedHex = parts[3];
    if (!isValidScryptCost(cost) || !salt || !expectedHex) return false;
    if (!/^[0-9a-fA-F]+$/.test(expectedHex) || expectedHex.length !== SCRYPT_KEYLEN * 2) {
      return false;
    }

    const derived = await new Promise<Buffer>((resolve, reject) => {
      crypto.scrypt(password, salt, SCRYPT_KEYLEN, { N: cost }, (err, key) => {
        if (err) reject(err);
        else resolve(key);
      });
    });

    const expectedBuf = Buffer.from(expectedHex, 'hex');
    if (derived.length !== expectedBuf.length) return false;
    return crypto.timingSafeEqual(derived, expectedBuf);
  } catch {
    return false;
  }
}

export interface AuthTokenPayload {
  sub: string;
  username: string;
}

export function signAuthToken(payload: AuthTokenPayload): string {
  return jwt.sign(payload, env.JWT_SECRET, {
    expiresIn: '7d',
    issuer: 'blindcode-api',
    audience: 'blindcode-client',
  });
}

export function verifyAuthToken(token: string): AuthTokenPayload | null {
  try {
    const decoded = jwt.verify(token, env.JWT_SECRET, {
      issuer: 'blindcode-api',
      audience: 'blindcode-client',
    });
    if (typeof decoded === 'object' && decoded !== null && 'sub' in decoded && 'username' in decoded) {
      return {
        sub: String(decoded.sub),
        username: String(decoded.username),
      };
    }
    return null;
  } catch {
    return null;
  }
}
