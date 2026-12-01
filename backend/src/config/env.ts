import 'dotenv/config';
import { z } from 'zod';

const envSchema = z.object({
  NODE_ENV: z.enum(['development', 'production', 'test']).default('development'),
  PORT: z.coerce.number().int().min(1).max(65535).default(4000),
  TRUST_PROXY: z
    .string()
    .optional()
    .transform((v) => v === 'true' || v === '1'),
  FORCE_HTTPS: z
    .string()
    .optional()
    .transform((v) => v === 'true' || v === '1'),
  CORS_ORIGIN: z.string().default('http://localhost:5173,http://localhost:8080'),
  DATABASE_URL: z.string().min(1, 'DATABASE_URL is required'),
  DATABASE_SSL: z
    .string()
    .optional()
    .transform((v) => (v === undefined ? undefined : v === 'true' || v === '1')),
  JWT_SECRET: z.string().min(16, 'JWT_SECRET must be at least 16 characters'),
  COOKIE_SAME_SITE: z.enum(['lax', 'strict', 'none']).default('lax'),
});

const parsed = envSchema.safeParse(process.env);

if (!parsed.success) {
  console.error('❌ Invalid environment variables:', parsed.error.flatten().fieldErrors);
  process.exit(1);
}

const data = parsed.data;

if (
  data.NODE_ENV === 'production' &&
  (data.JWT_SECRET.includes('change_me') || data.JWT_SECRET.length < 32)
) {
  console.error('❌ Production requires a strong JWT_SECRET (at least 32 random characters).');
  process.exit(1);
}

const isNeonOrSslUrl =
  data.DATABASE_URL.includes('neon.tech') ||
  data.DATABASE_URL.includes('sslmode=require') ||
  data.DATABASE_URL.includes('sslmode=verify-full');

export const env = {
  ...data,
  isProd: data.NODE_ENV === 'production',
  databaseSsl: data.DATABASE_SSL ?? (data.NODE_ENV === 'production' || isNeonOrSslUrl),
  corsOrigins: data.CORS_ORIGIN.split(',')
    .map((origin) => origin.trim())
    .filter(Boolean),
};
