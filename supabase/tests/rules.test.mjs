// Tests of the tables, the rules and push_changes() in a real Postgres that
// runs inside Node. It touches no server.
//
//   cd supabase/tests && npm install && npm test
import { PGlite } from '@electric-sql/pglite';
import { pgcrypto } from '@electric-sql/pglite/contrib/pgcrypto';
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { readFileSync, readdirSync } from 'node:fs';
import { before, beforeEach, test } from 'node:test';

const A = '00000000-0000-4000-8000-00000000000a';
const B = '00000000-0000-4000-8000-00000000000b';
let db;

before(async () => {
  db = new PGlite({ extensions: { pgcrypto } });
  // The parts of Supabase that the migration builds on.
  await db.exec(`
    create role anon nologin; create role authenticated nologin;
    create schema auth;
    create table auth.users (id uuid primary key);
    create function auth.uid() returns uuid language sql stable as
      $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
    create schema vault; create schema extensions;
    create extension pgcrypto schema extensions;
    create table vault.decrypted_secrets (name text, decrypted_secret text);
    insert into vault.decrypted_secrets values
      ('cloudinary_cloud_name', 'demo'), ('cloudinary_api_key', '123'), ('cloudinary_api_secret', 'top-secret');
    grant usage on schema auth, public to anon, authenticated;
    insert into auth.users values ('${A}'), ('${B}');
  `);
  const folder = new URL('../migrations/', import.meta.url);
  for (const file of readdirSync(folder).sort()) {
    await db.exec(readFileSync(new URL(file, folder), 'utf8'));
  }
});

beforeEach(async () => {
  await db.exec('truncate public.settings, public.farms, public.records, public.jobs, public.photos cascade');
});

/** Runs SQL as one user, or as someone without an account. */
const as = (user, sql, values) =>
  db.transaction(async (t) => {
    await t.exec(`set local role ${user ? 'authenticated' : 'anon'}; set local request.jwt.claim.sub = '${user ?? ''}'`);
    return (await t.query(sql, values)).rows;
  });
const push = async (user, ...changes) =>
  (await as(user, 'select public.push_changes($1::jsonb) r', [JSON.stringify(changes)]))[0].r;

const farm = (id, name, ageMs = 0) => ({
  entity: 'farms', id, action: 'save', age_ms: ageMs,
  data: { name, crop: 'rice', land: 'low', hectares: 1.5, status: 'justAdded', added_at: '2026-12-01T00:00:00Z', border: [[13, 103], [13, 104], [14, 104]] },
});
const removal = (id, ageMs = 0) => ({ entity: 'farms', id, action: 'remove', age_ms: ageMs });
const record = (id, farmId, cost = 1000) => ({
  entity: 'records', id, action: 'save', age_ms: 0,
  data: { farm_id: farmId, kind: 'water', amount: 5, at: '2026-12-02T00:00:00Z', cost, income: 0, title: null },
});
const photo = (id, farmId, recordId) => ({
  entity: 'photos', id, action: 'save', age_ms: 0, data: { farm_id: farmId, record_id: recordId, taken_at: '2026-12-02T00:00:00Z' },
});
const job = (id, farmId, done, ageMs = 0) => ({
  entity: 'jobs', id, action: 'save', age_ms: ageMs, data: { farm_id: farmId, need: 'water', title: 'x', day: '2026-12-02T00:00:00Z', done },
});
const DAY = 86400000;

test('a user sees only their own rows', async () => {
  await push(A, farm('f', 'Of A'), record('r', 'f'), job('j', 'f', true), photo('p', 'f', 'r'),
    { entity: 'settings', id: 'app', action: 'save', age_ms: 0, data: { data: { look: 'dark' } } });
  for (const table of ['settings', 'farms', 'records', 'jobs', 'photos']) {
    assert.equal((await as(A, `select * from public.${table}`)).length, 1, table);
    assert.equal((await as(B, `select * from public.${table}`)).length, 0, table);
    await assert.rejects(as(null, `select * from public.${table}`), /permission denied/, table);
  }
});

test('a user cannot write for someone else, and cannot really delete', async () => {
  await push(A, farm('f', 'Of A'));
  await assert.rejects(
    as(B, `insert into public.farms (owner_id, id, name, crop, land, hectares, status, added_at) values ('${A}', 'x', 'n', 'rice', 'low', 1, 's', now())`),
    /row-level security/);
  await as(B, `update public.farms set name = 'taken'`);
  assert.equal((await as(A, 'select name from public.farms'))[0].name, 'Of A');
  await assert.rejects(as(A, `update public.farms set owner_id = '${B}'`), /row-level security/);
  await assert.rejects(as(A, 'delete from public.farms'), /permission denied/);
});

test('the same id of two users stays two rows', async () => {
  await push(A, farm('same', 'Of A'));
  await push(B, farm('same', 'Of B'));
  assert.equal((await as(A, 'select name from public.farms'))[0].name, 'Of A');
  assert.equal((await as(B, 'select name from public.farms'))[0].name, 'Of B');
});

test('without an account nothing can be sent', async () => {
  await assert.rejects(push(null, farm('f', 'x')), /permission denied/);
});

test('sending twice makes no second row and never changes a record', async () => {
  const batch = [farm('f', 'Field'), record('r', 'f', 1000)];
  await push(A, ...batch);
  const again = await push(A, farm('f', 'Field'), record('r', 'f', 999999));
  assert.ok(again.every((a) => a.ok));
  const rows = await as(A, 'select cost from public.records');
  assert.deepEqual(rows.map((r) => Number(r.cost)), [1000]);
});

test('the newest change wins, whichever comes first', async () => {
  await push(A, farm('f', 'Tuesday', DAY));
  const late = await push(A, farm('f', 'Monday', 2 * DAY));
  assert.equal(late[0].row.name, 'Tuesday');
  await push(A, farm('f', 'Today'));
  assert.equal((await as(A, 'select name from public.farms'))[0].name, 'Today');
});

test('changes of one phone follow its own order, however slow a message was', async () => {
  const from = (device, seq, change) => ({ ...change, device, seq });
  // The first message took a minute, so it looks newer than the second.
  await push(A, from('one', 1, farm('f', 'First', 0)));
  await push(A, from('one', 2, farm('f', 'Second', 60000)));
  const name = async () => (await as(A, 'select name from public.farms'))[0].name;
  assert.equal(await name(), 'Second');
  // A message that got lost for a while arrives after all.
  await push(A, from('one', 1, farm('f', 'First', 0)));
  assert.equal(await name(), 'Second');
  // Another phone is compared by time.
  await push(A, from('two', 1, farm('f', 'Old one of two', DAY)));
  assert.equal(await name(), 'Second');
  // Its own removal counts too, and an old message does not undo it.
  await push(A, from('one', 3, removal('f', 60000)));
  const [late] = await push(A, from('one', 2, farm('f', 'Second', 0)));
  assert.notEqual(late.row.deleted_at, null);
});

test('a removal wins over an older change, and takes the diary with it', async () => {
  await push(A, farm('f', 'Field', 3 * DAY), record('r', 'f'), removal('f', DAY));
  const late = await push(A, farm('f', 'Old edit', 2 * DAY));
  assert.notEqual(late[0].row.deleted_at, null);
  assert.equal(late[0].row.name, 'Field');
  assert.notEqual((await as(A, 'select deleted_at from public.records'))[0].deleted_at, null);
});

test('a change after the removal brings the farm and its diary back', async () => {
  await push(A, farm('f', 'Field', 3 * DAY), record('r', 'f'), removal('f', 2 * DAY));
  const late = await push(A, farm('f', 'New edit', DAY));
  assert.equal(late[0].row.deleted_at, null);
  assert.equal((await as(A, 'select deleted_at from public.records'))[0].deleted_at, null);
  // The other order ends the same way.
  await push(A, farm('g', 'Field', 3 * DAY), farm('g', 'New edit', DAY), removal('g', 2 * DAY));
  assert.equal((await as(A, `select deleted_at from public.farms where id = 'g'`))[0].deleted_at, null);
});

test('ticking and unticking follows the newest change', async () => {
  await push(A, farm('f', 'Field'), job('j', 'f', true, 1000), job('j', 'f', false, 0), job('j', 'f', true, 2000));
  assert.equal((await as(A, 'select done from public.jobs'))[0].done, false);
});

test('one bad change does not stop the others, and tells no data', async () => {
  const answers = await push(A, farm('f', 'Field'), farm('bad', 'x'.repeat(81)), record('r', 'missing'), record('ok', 'f'));
  assert.deepEqual(answers.map((a) => a.ok), [true, false, false, true]);
  assert.deepEqual(answers[1], { ok: false, code: '23514' });
  assert.deepEqual(answers[2], { ok: false, code: '23503' });
});

test('the time of the server counts, whatever the phone says', async () => {
  await push(A, farm('f', 'Field', -50 * DAY));
  await as(A, `update public.farms set updated_at = '2099-01-01', changed_at = '2099-01-01'`);
  const [row] = await as(A, `select updated_at <= clock_timestamp() u, changed_at <= clock_timestamp() c from public.farms`);
  assert.deepEqual(row, { u: true, c: true });
});

const sha1 = (text) => createHash('sha1').update(text).digest('hex');

test('a photo gets a signature that Cloudinary can check, without the secret', async () => {
  await push(A, farm('f', 'Field'), record('r', 'f'), photo('p', 'f', 'r'));
  const [{ t }] = await as(A, `select public.photo_upload_ticket('p') t`);
  const { api_key, signature, ...signed } = t.fields;
  const params = Object.keys(signed).sort().map((k) => `${k}=${signed[k]}`).join('&');
  assert.equal(signature, sha1(`${params}top-secret`));
  assert.equal(signed.public_id, `nff/${A}/p`);
  assert.equal(signed.type, 'authenticated');
  assert.ok(!JSON.stringify(t).includes('top-secret'));

  const [{ l }] = await as(A, `select public.photo_download_link('p') l`);
  const link = new URL(l);
  const q = Object.fromEntries(link.searchParams);
  const names = ['expires_at', 'format', 'public_id', 'timestamp', 'type'];
  assert.equal(q.signature, sha1(names.map((k) => `${k}=${q[k]}`).join('&') + 'top-secret'));
  assert.equal(Number(q.expires_at) - Number(q.timestamp), 600);
});

test('nobody gets a signature for a photo of someone else, or sees the secret', async () => {
  await push(A, farm('f', 'Field'), record('r', 'f'), photo('p', 'f', 'r'));
  for (const call of [`public.photo_upload_ticket('p')`, `public.photo_download_link('p')`]) {
    await assert.rejects(as(B, `select ${call}`), /not your photo/);
    await assert.rejects(as(null, `select ${call}`), /permission denied/);
  }
  await assert.rejects(as(A, `select public.photo_upload_ticket('other')`), /not your photo/);
  for (const user of [A, null]) {
    await assert.rejects(as(user, `select private.cloudinary('cloudinary_api_secret')`), /permission denied/);
    await assert.rejects(as(user, `select private.sign('x')`), /permission denied/);
    await assert.rejects(as(user, 'select * from vault.decrypted_secrets'), /permission denied/);
  }
  await push(A, removal('f'));
  await assert.rejects(as(A, `select public.photo_download_link('p')`), /not your photo/);
});

test('the photo of the farmer is signed only while it is in their own profile', async () => {
  const profile = (photo) => ({ entity: 'settings', id: 'profile', action: 'save', age_ms: 0, data: { data: { name: 'A', photo } } });
  await push(A, profile('face'));
  const [{ t }] = await as(A, `select public.photo_upload_ticket('face') t`);
  assert.equal(t.fields.public_id, `nff/${A}/face`);
  assert.equal(t.fields.type, 'authenticated');
  await as(A, `select public.photo_download_link('face')`);
  await assert.rejects(as(B, `select public.photo_upload_ticket('face')`), /not your photo/);
  await assert.rejects(as(null, `select public.photo_upload_ticket('face')`), /permission denied/);
  // The same name in the profile of B leads to the folder of B.
  await push(B, profile('face'));
  assert.equal((await as(B, `select public.photo_upload_ticket('face') t`))[0].t.fields.public_id, `nff/${B}/face`);
  // A name that leaves the folder is refused, and so is a photo that was replaced.
  await push(A, profile('../x'));
  await assert.rejects(as(A, `select public.photo_upload_ticket('../x')`), /not your photo/);
  await assert.rejects(as(A, `select public.photo_download_link('face')`), /not your photo/);
  await push(A, profile(''));
  await assert.rejects(as(A, `select public.photo_upload_ticket('')`), /not your photo/);
});

test('the place of a farm is kept, also when an older app does not send it', async () => {
  const placed = farm('f', 'Field', 1000);
  Object.assign(placed.data, { latitude: 11.56, longitude: 104.92 });
  const [sent] = await push(A, placed);
  assert.deepEqual([sent.row.latitude, sent.row.longitude], [11.56, 104.92]);
  const [older] = await push(A, farm('f', 'New name'));
  assert.deepEqual([older.row.name, older.row.latitude], ['New name', 11.56]);
  const half = farm('g', 'Half');
  half.data.latitude = 11;
  assert.equal((await push(A, half))[0].ok, false);
});
