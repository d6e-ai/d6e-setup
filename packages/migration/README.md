# Database schema and seed scripts

The SQL schema and seed data of D6E, copied from the D6E release named in the top-level [README](../../README.md) (currently v2.6.0; migration 095 of v2.6.0 adds a slot to the one-shot executions so that a runtime profile can run several at once; migrations 088–094 of v2.5.0 add the tables, columns and indexes of the execution runtime, the embedding and Drive sync queues, usage reporting, billing budgets and file uploads; v2.4.1–v2.4.5 have no new migration; migration 086 of v2.4.0 adds the reasoning-effort columns of the workspace default models and writes the previous default into the existing workspaces that saved none; migrations 082–085 of v2.3.0 add columns and tables, and migration 081 of v2.2.0 changes only data).

## Layout

- `seed.sql` — the whole schema for a fresh database. Vector-dependent tables (`file_embedding`, `file_embedding_chunk`) are guarded, so it succeeds even when `pgvector` is absent.
- `migrations/*.sql` — numbered, incremental migrations (`001`–`095`; 087 is not used) for a database that is already running.
- `scripts/seed_libraries.mjs`, `scripts/seed_fonts.mjs` — populate the `stf_library` table with STF helper libraries and fonts.

## Applying the schema

There is no migration runner or tracking table.

- **Fresh database**: apply `seed.sql`, then run both seed scripts.
- **Existing database**: apply the migrations you have not applied yet, in numeric order, directly against PostgreSQL (for example with `psql`). Apply them before starting the new images.

## Commands

```sh
npm install
DATABASE_URL="postgres://..." npm run seed:libraries   # STF libraries
DATABASE_URL="postgres://..." npm run seed:fonts       # fonts
```
