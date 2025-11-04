# Code Samples - Story and System Design

This folder contains all code examples referenced in the `story-and-system-design.md` document. Each file demonstrates the practical implementation of a pattern or technique described in the documentation.

## 📚 Contents

### Chapter 2: Core Architectural Patterns

1. **[01-dynamic-module-loading.ts](./01-dynamic-module-loading.ts)**
   - Runtime module assembly pattern
   - 68% memory savings (2.5GB → 800MB)
   - NestJS DynamicModule usage

### Chapter 3: Two-Phase Initial Sync

2. **[02-two-phase-initial-sync.ts](./02-two-phase-initial-sync.ts)**
   - Phase 1: Priority recent data (30 days)
   - Phase 2: Historical backfill
   - Event-driven architecture

### Chapter 4: Resilience Engineering

3. **[03-circuit-breaker.ts](./03-circuit-breaker.ts)**
   - Intelligent error filtering
   - 4xx vs 5xx error distinction
   - Cascading failure prevention

4. **[04-redis-semaphore.ts](./04-redis-semaphore.ts)**
   - System-wide concurrency control
   - Atomic INCR/DECR operations
   - Distributed coordination

5. **[05-redis-distributed-lock.ts](./05-redis-distributed-lock.ts)**
   - SETNX pattern (SET NX EX)
   - Exclusive resource access
   - Automatic expiry (deadlock prevention)

6. **[06-optimistic-locking.ts](./06-optimistic-locking.ts)**
   - Version-based concurrency control
   - Automatic retry with exponential backoff
   - High-throughput database updates

### Chapter 5: PostgreSQL at Scale

7. **[07-hash-partitioning.sql](./07-hash-partitioning.sql)**
   - Multi-tenancy isolation
   - 32 partitions by account_id
   - Query pruning for performance

8. **[08-range-partitioning.sql](./08-range-partitioning.sql)**
   - Time-series data management
   - Quarterly partitions
   - Instant data deletion (DROP PARTITION)

9. **[09-gin-index-full-text-search.sql](./09-gin-index-full-text-search.sql)**
   - pg_trgm extension
   - LIKE '%pattern%' optimization
   - 300x performance improvement

### Chapter 6: Observability

10. **[10-health-check-endpoint.json](./10-health-check-endpoint.json)**
    - Comprehensive health dashboard
    - Infrastructure + performance metrics
    - Load balancer integration

---

## 🎯 Usage

These examples are **for educational and reference purposes**. Actual implementations can be found in:

- `apps/platform-data/sync-manager/`
- `apps/platform-data/sync-worker/`
- `packages/`

directories.

## 📖 Documentation

For detailed explanations: [../story-and-system-design.md](../story-and-system-design.md)

---

## 🔧 Pattern Summary

| Pattern                | Problem                  | Solution                  | Benefit             |
| ---------------------- | ------------------------ | ------------------------- | ------------------- |
| Dynamic Module Loading | High memory usage        | Load only needed modules  | 68% memory ↓        |
| Two-Phase Sync         | Slow initial sync        | Prioritize recent data    | Fast time-to-value  |
| Circuit Breaker        | Cascading failures       | Fail fast on 5xx          | System stability    |
| Redis Semaphore        | Unbounded concurrency    | Limit parallel operations | Resource protection |
| Distributed Lock       | Duplicate processing     | Exclusive access (SETNX)  | Data consistency    |
| Optimistic Locking     | Database contention      | Version-based updates     | High throughput     |
| HASH Partitioning      | Multi-tenant performance | Physical data separation  | Query isolation     |
| RANGE Partitioning     | Time-series queries      | Date-based partitions     | Query pruning       |
| GIN Index              | LIKE '%pattern%' slow    | Trigram indexing          | 300x faster search  |
| Health Check           | Reactive monitoring      | Proactive health API      | Early detection     |

---

**Note:** All examples are production-tested patterns and taken from real project code.

