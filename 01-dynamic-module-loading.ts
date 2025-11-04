/**
 * Dynamic Module Loading Pattern
 *
 * Context: Chapter 2 - Core Architectural Patterns
 *
 * This pattern allows runtime module assembly based on environment variables,
 * achieving 68% memory savings per worker (from 2.5GB to 800MB).
 *
 * Each worker only loads the modules it needs for its specific job type,
 * rather than loading the entire application.
 */
import { DynamicModule } from '@nestjs/common';

// 🎯 Load only what you need, when you need it
// In NestJS, this is typically done inside a DynamicModule
export class DynamicModuleLoader {
  static forRoot(): DynamicModule {
    const jobType = process.env.JOB_TYPE as JobType;

    // Only load modules relevant to this worker's specific job
    const moduleConfig = this.getModuleConfiguration()[jobType];
    return this.assembleWorkerModules(moduleConfig);
  }

  private static getModuleConfiguration(): ModuleConfigMap {
    return {
      CAMPAIGN_DETAILS: [CampaignModule, DatabaseModule, HttpModule],
      AD_METRICS: [MetricsModule, DatabaseModule, CacheModule],
      // Add new job types without touching core logic
    };
  }
}

/**
 * Benefits:
 * - 68% memory reduction per worker
 * - Faster startup times
 * - Better resource utilization
 * - Easy to add new job types
 */

