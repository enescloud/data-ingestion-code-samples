/**
 * HASH Partitioning for Multi-Tenancy
 * 
 * Context: Chapter 5 - PostgreSQL at Scale
 * 
 * HASH partitioning physically separates data by account_id, ensuring that:
 * - One large client doesn't slow down queries for others
 * - Queries scan only the relevant partition
 * - Better parallelization and cache utilization
 * 
 * Example: With 32 partitions, a query for account 'ABC' only scans
 * partition campaigns_p15 (hash(ABC) % 32 = 15), not all 32 partitions.
 * 
 * Benefits:
 * - Isolated tenant performance
 * - Parallel query execution
 * - Better index efficiency
 * - Simplified tenant deletion (DROP PARTITION)
 */

-- From: packages/domains/platform-data/prisma/migrations/.../migration.sql
CREATE TABLE "campaigns" (
  "id" VARCHAR NOT NULL,
  "account_id" VARCHAR NOT NULL,
  -- ... other columns
  CONSTRAINT "campaigns_pkey" PRIMARY KEY ("id", "account_id")
) PARTITION BY HASH (account_id);

-- Create 32 sub-partitions
CREATE TABLE "campaigns_p0" PARTITION OF "campaigns"
  FOR VALUES WITH (MODULUS 32, REMAINDER 0);

CREATE TABLE "campaigns_p1" PARTITION OF "campaigns"
  FOR VALUES WITH (MODULUS 32, REMAINDER 1);

-- ... and so on for 32 partitions
CREATE TABLE "campaigns_p31" PARTITION OF "campaigns"
  FOR VALUES WITH (MODULUS 32, REMAINDER 31);

/**
 * Query Example:
 * 
 * SELECT * FROM campaigns WHERE account_id = 'ABC123';
 * 
 * PostgreSQL automatically routes this query to the correct partition
 * based on hash(account_id) % 32, scanning only ~3% of total data.
 * 
 * Performance Impact:
 * - Without partitioning: Scans entire table (slow)
 * - With HASH partitioning: Scans single partition (fast)
 */

