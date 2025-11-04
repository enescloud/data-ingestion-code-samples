/**
 * RANGE Partitioning for Time-Series Data
 * 
 * Context: Chapter 5 - PostgreSQL at Scale
 * 
 * RANGE partitioning splits time-series data by date ranges (e.g., quarters).
 * This enables:
 * - Lightning-fast time-based queries
 * - Instant data deletion (DROP PARTITION vs DELETE)
 * - Better index size and performance
 * - Simplified archival strategies
 * 
 * Example: Query for Q1 2025 only scans campaign_metrics_2025_q1 partition,
 * ignoring all other quarters.
 * 
 * Benefits:
 * - Query pruning (scan only relevant partitions)
 * - Fast bulk operations (DROP PARTITION is instant)
 * - Easier data lifecycle management
 * - Better compression opportunities
 */

-- From: packages/domains/platform-data/prisma/migrations/.../migration.sql
CREATE TABLE "campaign_metrics" (
  "id" BIGSERIAL NOT NULL,
  "date" TIMESTAMP(3) NOT NULL,
  "campaign_id" VARCHAR NOT NULL,
  "impressions" INTEGER,
  "clicks" INTEGER,
  "spend" DECIMAL(12,2),
  -- ... other columns
  CONSTRAINT "campaign_metric_pkey" PRIMARY KEY ("id", "date")
) PARTITION BY RANGE (date);

-- Create partitions for each quarter
CREATE TABLE "campaign_metrics_2025_q1" PARTITION OF "campaign_metrics"
  FOR VALUES FROM ('2025-01-01') TO ('2025-04-01');

CREATE TABLE "campaign_metrics_2025_q2" PARTITION OF "campaign_metrics"
  FOR VALUES FROM ('2025-04-01') TO ('2025-07-01');

CREATE TABLE "campaign_metrics_2025_q3" PARTITION OF "campaign_metrics"
  FOR VALUES FROM ('2025-07-01') TO ('2025-10-01');

CREATE TABLE "campaign_metrics_2025_q4" PARTITION OF "campaign_metrics"
  FOR VALUES FROM ('2025-10-01') TO ('2026-01-01');

/**
 * Query Examples:
 * 
 * -- Scans only Q1 partition (fast)
 * SELECT * FROM campaign_metrics 
 * WHERE date BETWEEN '2025-01-01' AND '2025-03-31';
 * 
 * -- Scans Q1 and Q2 partitions (still fast)
 * SELECT * FROM campaign_metrics 
 * WHERE date BETWEEN '2025-01-01' AND '2025-06-30';
 * 
 * Data Lifecycle Management:
 * 
 * -- Delete all Q1 2024 data (instant operation!)
 * DROP TABLE campaign_metrics_2024_q1;
 * 
 * -- vs traditional DELETE (slow, locks table)
 * DELETE FROM campaign_metrics 
 * WHERE date < '2024-04-01';  -- DON'T DO THIS!
 * 
 * Performance Impact:
 * - DROP PARTITION: <1ms (metadata operation)
 * - DELETE: Minutes to hours (scans and locks table)
 */

