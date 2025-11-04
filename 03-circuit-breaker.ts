/**
 * Intelligent Circuit Breaker Pattern
 *
 * Context: Chapter 4 - Battle-Tested Resilience Engineering
 *
 * The circuit breaker prevents cascading failures by detecting unhealthy
 * external services and temporarily stopping requests to them.
 *
 * States:
 * - Closed: Normal operation, requests pass through
 * - Open: Too many failures, requests fail fast
 * - Half-Open: Testing if service recovered
 *
 * Smart Error Filtering:
 * - 4xx errors: Client-side issues, don't trip breaker
 * - 5xx errors: Server-side issues, trip breaker
 * - Network errors: Infrastructure issues, trip breaker
 */

// 🔧 Smart error filtering - not all errors are created equal
export class ApiCircuitBreakerService {
  private shouldTriggerBreaker(error: any): boolean {
    // 4xx errors? That's a client-side issue (e.g., bad request).
    // Don't trip the breaker, just fail the job.
    if (error.status >= 400 && error.status < 500) {
      return false;
    }

    // 5xx errors or network issues? That's an external failure. Trip it!
    return error.status >= 500 || error.code === 'NETWORK_ERROR';
  }
}

/**
 * Why This Matters:
 * - Prevents hammering struggling services
 * - Fast failure (no waiting for timeouts)
 * - Automatic recovery testing
 * - Distinguishes between client and server errors
 */

