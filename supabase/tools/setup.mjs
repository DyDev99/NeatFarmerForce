// Makes the tables and rules in the Supabase project, and puts the Cloudinary
// keys into the vault of the database.
//
//   cd supabase/tools && npm install && npm run setup
//
// It reads environments/dev/.env.admin, which is never in git, and never
// prints a value from it. Running it again is safe: a migration runs once, and
// the keys in the vault are replaced. Run it again after you change a key.

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import pg from 'pg';

const here = path.dirname(fileURLToPath(import.meta.url));
const envFile = process.argv[2] ?? path.join(here, '../../environments/dev/.env.admin');
const migrations = path.join(here, '../migrations');

const env = Object.fromEntries(
  fs.readFileSync(envFile, 'utf8').split('\n')
    .map((line) => line.match(/^\s*([A-Z_]+)\s*=\s*(.*?)\s*$/))
    .filter(Boolean)
    .map(([, name, value]) => [name, value.replace(/^(['"])(.*)\1$/, '$2')]),
);
const need = [
  'SUPERBASE_PASSWORD', 'SUPERBASE_POOLER_HOST', 'SUPERBASE_POOLER_USER',
  'CLOUDINARY_CLOUD_NAME', 'CLOUDINARY_API_KEY', 'CLOUDINARY_API_SECRET',
];
const missing = need.filter((name) => !env[name]);
if (missing.length > 0) {
  console.error(`Missing in .env.admin: ${missing.join(', ')}`);
  process.exit(1);
}

const db = new pg.Client({
  host: env.SUPERBASE_POOLER_HOST,
  port: 5432,
  user: env.SUPERBASE_POOLER_USER,
  password: env.SUPERBASE_PASSWORD,
  database: 'postgres',
  // Only the real Supabase may see the password.
  ssl: { ca: fs.readFileSync(path.join(here, 'supabase-ca.crt'), 'utf8') },
  connectionTimeoutMillis: 15000,
});

try {
  await db.connect();

  // The same list that the Supabase CLI keeps.
  await db.query('create schema if not exists supabase_migrations');
  await db.query(`create table if not exists supabase_migrations.schema_migrations
    (version text primary key, statements text[], name text)`);

  for (const file of fs.readdirSync(migrations).filter((f) => f.endsWith('.sql')).sort()) {
    const [, version, name] = file.match(/^(\d+)_(.*)\.sql$/);
    const sql = fs.readFileSync(path.join(migrations, file), 'utf8');
    await db.query('begin');
    await db.query("select pg_advisory_xact_lock(hashtext('nff-setup'))");
    const { rowCount } = await db.query(
      'insert into supabase_migrations.schema_migrations (version, name, statements) values ($1, $2, $3) on conflict do nothing',
      [version, name, [sql]],
    );
    if (rowCount > 0) {
      await db.query(sql);
    }
    await db.query('commit');
    console.log(rowCount > 0 ? `Done:    ${file}` : `Already: ${file}`);
  }

  for (const name of need.filter((n) => n.startsWith('CLOUDINARY_'))) {
    const key = name.toLowerCase();
    const { rows } = await db.query('select id from vault.secrets where name = $1', [key]);
    await (rows.length > 0
      ? db.query('select vault.update_secret($1, $2)', [rows[0].id, env[name]])
      : db.query('select vault.create_secret($1, $2)', [env[name], key]));
    console.log(`Vault:   ${key}`);
  }
  // The web address of the project has to learn about the new functions.
  await db.query("notify pgrst, 'reload schema'");
} catch (e) {
  // Not the whole error: it can hold the connection settings.
  console.error(`Stopped: ${e.code ?? ''} ${e.message}`);
  process.exitCode = 1;
} finally {
  await db.end().catch(() => {});
}
