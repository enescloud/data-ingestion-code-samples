/**
 * GIN Index for Full-Text Search
 * 
 * Context: Chapter 5 - PostgreSQL at Scale - Surgical Indexing
 * 
 * PostgreSQL's GIN (Generalized Inverted Index) with pg_trgm extension
 * enables lightning-fast partial text searches, including:
 * - LIKE '%search%' queries
 * - Case-insensitive searches
 * - Fuzzy matching
 * - Pattern matching
 * 
 * Without GIN index:
 * - LIKE '%keyword%' = Full table scan (SLOW)
 * - B-tree index is useless for pattern searches
 * 
 * With GIN index:
 * - Sub-millisecond search on millions of rows
 * - Works with wildcards in any position
 * 
 * Use Cases:
 * - Campaign name searches: "Find campaigns containing 'Summer Sale'"
 * - Ad text searches: "Find ads mentioning 'discount'"
 * - Product name searches
 */

-- This type of advanced index is created via a custom SQL migration

-- Step 1: Enable the pg_trgm extension (trigram similarity)
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- Step 2: Create GIN index on the text column
CREATE INDEX campaign_name_gin_idx ON campaigns 
USING gin (name gin_trgm_ops);

/**
 * Query Examples:
 * 
 * -- All of these queries now use the GIN index (FAST):
 * 
 * -- Starts with pattern
 * SELECT * FROM campaigns WHERE name LIKE 'Summer%';
 * 
 * -- Contains pattern (this is where GIN shines!)
 * SELECT * FROM campaigns WHERE name LIKE '%Sale%';
 * 
 * -- Ends with pattern
 * SELECT * FROM campaigns WHERE name LIKE '%2025';
 * 
 * -- Case-insensitive search
 * SELECT * FROM campaigns WHERE name ILIKE '%summer sale%';
 * 
 * -- Multiple words
 * SELECT * FROM campaigns WHERE name ILIKE '%black friday%';
 * 
 * 
 * Performance Comparison (1M rows):
 * 
 * Without GIN Index:
 * - Query: LIKE '%Sale%'
 * - Time: 2.5 seconds (full table scan)
 * - Rows scanned: 1,000,000
 * 
 * With GIN Index:
 * - Query: LIKE '%Sale%'
 * - Time: 8 milliseconds
 * - Rows scanned: 1,234 (matches only)
 * 
 * 300x faster! 🚀
 * 
 * 
 * Trigram Similarity Search (Bonus):
 * 
 * -- Find campaigns similar to "Sumer Sal" (typos)
 * SELECT name, similarity(name, 'Sumer Sal') as score
 * FROM campaigns
 * WHERE name % 'Sumer Sal'  -- % operator = similar
 * ORDER BY score DESC
 * LIMIT 10;
 * 
 * -- Results:
 * -- "Summer Sale" (score: 0.85)
 * -- "Summer Sales Campaign" (score: 0.72)
 */

