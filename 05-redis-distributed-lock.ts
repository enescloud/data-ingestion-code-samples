/**
 * Redis Distributed Lock Pattern (SETNX)
 *
 * Context: Chapter 4 - Resource Locking with SETNX
 *
 * A distributed lock ensures exclusive access to a single resource across
 * multiple processes/servers. This prevents duplicate processing.
 *
 * Critical Implementation Details:
 * - Uses SET with NX (Not eXists) and EX (EXpiry) flags
 * - Single atomic operation (no race conditions)
 * - Automatic expiry (prevents deadlocks)
 *
 * Common Use Cases:
 * - Prevent duplicate event processing
 * - Ensure only one sync per account at a time
 * - Exclusive access to shared resources
 */

export class ConcurrencyManagerService {
  /**
   * Acquires a distributed lock using Redis's atomic "SET if Not eXists with TTL" command.
   * This is the modern, safe implementation of the SETNX pattern.
   */
  async acquireLock(key: string, ttl: number): Promise<boolean> {
    // This single 'set' command with 'NX' and 'EX' flags is an atomic operation.
    // It prevents race conditions and deadlocks by setting the key and its expiry together.
    const result = await this.redisClient.set(key, 'locked', 'EX', ttl, 'NX');
    return result === 'OK';
  }

  async releaseLock(key: string): Promise<void> {
    await this.redisClient.del(key);
  }
}

// ============================================================================
// Example Usage: Preventing Duplicate Account Syncs
// ============================================================================

export class OrchestratorService {
  async orchestrateSync(request: SyncJobRequest): Promise<void> {
    const { accountId } = request;

    // Try to acquire account-specific lock
    const lockKey = `sync:account:${accountId}:lock`;
    const lockAcquired = await this.concurrencyManager.acquireLock(
      lockKey,
      900, // 15 minutes TTL
    );

    if (!lockAcquired) {
      this.logger.warn(
        `Account ${accountId} is already being synced. Skipping.`,
      );
      return; // Another worker is handling this account
    }

    try {
      // Critical section: Only one worker can be here for this accountId
      await this.performSync(accountId);
    } finally {
      // Always release the lock, even if sync fails
      await this.concurrencyManager.releaseLock(lockKey);
    }
  }
}

/**
 * Key Points:
 *
 * 1. Atomicity: SET NX EX is a single operation (no race conditions)
 * 2. TTL: Lock auto-expires if worker crashes (no deadlocks)
 * 3. Finally Block: Lock released even on errors
 * 4. Idempotency: Safe to call multiple times
 *
 * Why Not Separate SETNX + EXPIRE?
 * - Race condition: Worker could crash between SETNX and EXPIRE
 * - Result: Permanent lock (deadlock)
 * - Solution: Atomic SET NX EX combines both operations
 */

