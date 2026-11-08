---
name: database-migrations
description: Use when changing a database schema (tables, columns, indexes, constraints, enums), writing or reviewing a migration, backfilling data, or rolling back a schema change.
---

# Database migrations

A migration runs once against data you cannot recreate. Treat every one as a
deploy that must be safe while old and new code run at the same time.

## Before writing

1. Find the project's migration tool and flow (Drizzle: `drizzle-kit generate`
   then `migrate`; Prisma: `prisma migrate dev`; plain SQL files; framework
   migrations). Follow it. Never use a schema "push" (`drizzle-kit push`,
   `prisma db push`) against shared or production databases.
2. Read the current schema and the latest migrations so the new one builds on
   the real state.
3. Estimate table size and traffic. A change that is instant on 1,000 rows can
   lock a table with 10 million.

## Expand, then contract

Never rename or drop something live code still reads. Split breaking changes:

1. **Expand:** add the new column, table, or index. New columns are nullable or
   have a default. Deploy.
2. **Migrate code:** write to both old and new, or read new with a fallback.
   Deploy.
3. **Backfill** existing rows (below). Verify counts.
4. **Switch:** read and write only the new shape. Deploy.
5. **Contract:** drop the old column or table in a later migration, after the
   switch has been live.

A rename is add new, copy, switch, drop old, never `RENAME` on a live column
that deployed code still uses.

## Postgres specifics

- Create indexes on large tables with `CREATE INDEX CONCURRENTLY` (outside a
  transaction; many tools need a separate, non-transactional migration).
- Add a foreign key or check constraint as `NOT VALID`, then `VALIDATE
  CONSTRAINT` in a later step.
- `ALTER COLUMN ... SET NOT NULL` scans the table; on large tables add a
  validated `CHECK (col IS NOT NULL)` first.
- Set `lock_timeout` (for example `SET lock_timeout = '5s'`) so a blocked
  migration fails instead of queuing every query behind it.
- Changing a column type usually rewrites the table; prefer a new column.
- Adding a value to an enum is safe; removing or renaming one is not.

## Backfills

- Run in batches (for example 1,000–10,000 rows by primary key range), each in
  its own transaction, resumable, and idempotent.
- Keep backfills out of schema migrations when they are large; run them as a
  separate script or job and log progress.
- Verify with counts before and after (`SELECT count(*) WHERE new_col IS NULL`).

## Review the generated SQL

Generated migrations need reading, not trust. Check for: a drop and re-create
where you meant a rename, a missing `CONCURRENTLY`, a default that rewrites the
table, data loss on type changes, and the order of statements.

## Rollback

Write down how to undo each step before running it. Expand steps roll back by
dropping what was added. Contract steps are not reversible once data is gone,
so back up (or keep the old column) until the new shape is proven.

## Test

- Apply all migrations to an empty database and to a copy of realistic data.
- Run the app's test suite against the migrated schema.
- For a backfill, test on a sample with the edge cases: nulls, duplicates,
  invalid legacy values.
