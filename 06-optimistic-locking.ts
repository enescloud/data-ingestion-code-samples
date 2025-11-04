/**
 * Optimistic Locking Pattern with Automatic Retry
 *
 * Context: Chapter 4 - Database-Level Resilience
 *
 * Optimistic locking prevents race conditions during concurrent updates
 * without using pessimistic database locks, which can hurt performance.
 *
 * How It Works:
 * 1. Add a 'version' column to the table
 * 2. Read record with current version
 * 3. Update only if version hasn't changed
 * 4. If version changed, retry with exponential backoff
 *
 * Benefits:
 * - No long-lived locks (better performance)
 * - Automatic conflict resolution
 * - Works great for high-throughput systems
 * - Prevents lost updates
 */
// From: packages/utils/src/prisma.utils.ts
import { Prisma } from '@prisma/client';

// The operation to be retried
// Example: prisma.accountSync.update({ where: { id: 1, version: currentVersion }, data: { version: currentVersion + 1 } })
export async function updateWithOptimisticLock<T>(
  operation: () => Promise<T>,
  maxRetries: number = 5,
  baseDelayMs: number = 100,
): Promise<T> {
  let attempt = 0;
  while (true) {
    try {
      return await operation();
    } catch (error) {
      // Prisma's P2025 code indicates a failed `where` condition, which we use for the version check
      if (
        error instanceof Prisma.PrismaClientKnownRequestError &&
        error.code === 'P2025' &&
        attempt < maxRetries
      ) {
        attempt++;
        const delayMs =
          baseDelayMs * Math.pow(2, attempt) + Math.random() * baseDelayMs;
        logger.warn(
          `Optimistic lock conflict. Retrying in ${delayMs.toFixed(0)}ms...`,
        );
        await delay(delayMs);
      } else {
        throw error;
      }
    }
  }
}

/**
 * Example Usage:
 *
 * ```typescript
 * await updateWithOptimisticLock(async () => {
 *   const record = await prisma.accountSync.findUnique({
 *     where: { id: accountId }
 *   });
 *
 *   return await prisma.accountSync.update({
 *     where: {
 *       id: accountId,
 *       version: record.version  // ⚡ Version check
 *     },
 *     data: {
 *       status: 'COMPLETED',
 *       version: record.version + 1  // ⚡ Increment version
 *     }
 *   });
 * });
 * ```
 *
 * Key Points:
 * - Exponential backoff with jitter (prevents thundering herd)
 * - P2025 error = version mismatch (someone else updated)
 * - Automatic retry up to 5 times
 * - More performant than SELECT FOR UPDATE
 */

