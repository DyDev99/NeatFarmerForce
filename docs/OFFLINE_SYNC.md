# Working offline, and syncing

The pages read only the database on the phone. No button waits for the internet.

```
Tap > save in SQLite, with its outbox row, in one transaction > the page changes > sync later
```

| Kept where | What |
|---|---|
| The phone: Drift, SQLite | everything; the only source of the pages |
| Supabase | farms, records, jobs, settings, and a row for each photo |
| Cloudinary | the pictures, private |

## On the phone

Synced tables use `SyncedTable`: `ownerId`, `updatedAt`, `deletedAt`, `syncStatus`. Ids are UUIDs made on the phone. Someone who only looks around has the owner `guest`; signing in gives the guest data to the account.

| File | Does |
|---|---|
| `sync/domain/sync_service.dart` | what the app may ask for; `MockSyncService` is for tests |
| `sync/data/outbox_sync_service.dart` | when and in what order to sync |
| `sync/data/supabase_server.dart` | all calls to Supabase and Cloudinary |
| `sync/data/local/sync_dao.dart` | outbox, lock, and rows that come in |
| `sync/data/background_sync.dart` | the same round, with the app closed |

After a table change, raise `schemaVersion`, write the migration, then:

```bash
dart run build_runner build
dart run drift_dev schema dump lib/core/database/app_database.dart drift_schemas/
dart run drift_dev schema generate drift_schemas/ test/generated
```

## One round

1. Ask the server itself whether it answers. A Wi-Fi sign in page does not count.
2. Send the outbox in order, 20 changes at a time. A row leaves it only after the server confirmed that row.
3. Read rows with a newer server time, 200 at a time. An empty answer or an error never removes anything.
4. Move photos, one at a time, and only on Wi-Fi if the setting says so.

A round starts when the app opens, when the internet returns, one second after a change, on "Send now", and in the background. A lock in the database allows one at a time. After a failure the next try comes after 5 s, 30 s, 2 min, 10 min, then every hour, each with up to 10% more or less.

Every call stops after 15 seconds. **Photos may take 90**, because 200 KB need about a minute on a slow mobile network.

iOS alone decides when background work runs. It can be rare.

## Who wins

| Case | Result |
|---|---|
| Same farm changed on two phones | the newest change, by server time |
| Two changes from one phone | the order of its outbox, however late a message arrives |
| Deleted here, changed earlier there | stays deleted |
| Deleted here, changed later there | the farm comes back, with its diary |
| Work records | only added, never overwritten |
| The same change sent twice | no duplicate |

A phone sends how long ago a change was made, not the time on its clock. The server works out the time, so a wrong clock does no harm.

## Photos

The phone makes a JPEG of at most 1280 px and about 200 KB, and leaves out the place the camera wrote into it.

1. The app asks Supabase for `photo_upload_ticket(photo_id)`.
2. Supabase checks that the photo belongs to this user and signs the upload.
3. The app sends the picture straight to Cloudinary, as `nff/<user>/<photo>`.

To show a photo on another phone, `photo_download_link(photo_id)` gives a link that works for ten minutes. Without it nobody can open a photo.

**The Cloudinary secret is only in the vault of the database.** It is never in the app.

### The photo of the farmer

It is a square of at most 512 px. On the phone it is a row of `PhotoRows` with the record `profile`. Its id goes to the server inside the profile, in `settings`, and the picture goes up like every other photo. `supabase/migrations/20270103000000_profile_photo.sql` lets the two functions sign for it, but only while it is in the profile of that user.

### What stays at Cloudinary

Removing a farm hides its photos in the app, and a new photo of the farmer replaces the old one there. The old pictures stay at Cloudinary, where nobody can open them without a signed link.

## Set up a project

1. Put the web address and the public key into `environments/dev/.env.dev`. `.env.example` lists the names.
2. Make `environments/dev/.env.admin`, which git ignores, with `SUPERBASE_PASSWORD`, `SUPERBASE_POOLER_HOST`, `SUPERBASE_POOLER_USER`, `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY` and `CLOUDINARY_API_SECRET`.
3. Make the tables and fill the vault:

   ```bash
   cd supabase/tools && npm install && npm run setup
   ```

4. In the Supabase dashboard, open **Authentication > Sign In / Providers > Google** and turn it on. Enter the **web** client ID of the Firebase project first, then the iOS client ID. If iPhones are refused because of a nonce, turn on "Skip nonce checks".

Run step 3 again after changing a key, and after a new file in `supabase/migrations`. `20270102000000_farm_place.sql` lets the place of a farm sync. Until it has run, that place stays on the phone where it was set, and everything else syncs as before.

Put later database changes in a new file in `supabase/migrations`; do not edit one that already ran.

Until step 4 is done, farms stay on the phone and wait.

## Test the rules

```bash
cd supabase/tests && npm install && npm test
```

This runs the real migration in a small PostgreSQL on your computer. It needs no project and no keys.
