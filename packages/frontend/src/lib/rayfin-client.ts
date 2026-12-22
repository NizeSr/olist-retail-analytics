import { browserSession } from '@microsoft/rayfin-auth';
import { RayfinClient, resolveRayfinConfig } from '@microsoft/rayfin-client';
import { dataService } from '@microsoft/rayfin-data';
import { connectorsService } from '@microsoft/rayfin-connectors';
import { fabricSemanticModel } from '@microsoft/rayfin-connector-fabric-semanticmodel';

import type { UniversalAppSchema } from '@rayfin-app/shared';
import type { AppConnectorsSchema } from './connectors';

import { connectorConfig } from '../../../../rayfin/connectors/powerbiassignment/schema';

export type AppClient = ReturnType<typeof createClient>;

let _client: Promise<AppClient> | undefined;

export class MissingRayfinConfigError extends Error {
  constructor(readonly missing: readonly string[]) {
    super(`Missing required Rayfin configuration: ${missing.join(', ')}`);
    this.name = 'MissingRayfinConfigError';
  }
}

export async function getRayfinClient(): Promise<AppClient> {
  if (!_client) {
    _client = resolveClient().catch((error) => {
      _client = undefined;
      throw error;
    });
  }

  return _client;
}

async function resolveClient() {
  const resolved = await resolveRayfinConfig({
    apiUrl: import.meta.env.VITE_RAYFIN_API_URL,
    publishableKey: import.meta.env.VITE_RAYFIN_PUBLISHABLE_KEY,
    workspaceId: import.meta.env.VITE_FABRIC_WORKSPACE_ID,
    itemId: import.meta.env.VITE_FABRIC_ITEM_ID,
    portalUrl: import.meta.env.VITE_FABRIC_PORTAL_URL,
  });

  if (!resolved.baseUrl || !resolved.publishableKey) {
    throw new MissingRayfinConfigError([
      ...(!resolved.baseUrl ? ['apiUrl'] : []),
      ...(!resolved.publishableKey ? ['publishableKey'] : []),
    ]);
  }

  return createClient({
    baseUrl: resolved.baseUrl,
    publishableKey: resolved.publishableKey,
    runtimeConfig: resolved.runtimeConfig,
  });
}

function createClient(config: {
  baseUrl: string;
  publishableKey: string;
  runtimeConfig: Awaited<
    ReturnType<typeof resolveRayfinConfig>
  >['runtimeConfig'];
}) {
  return RayfinClient.create({
    ...config,

    auth: browserSession({ storage: true }),

    services: {
      data: dataService<UniversalAppSchema>(),

      connectors: connectorsService<AppConnectorsSchema>({
        configs: {
          powerbiassignment: connectorConfig,
        },

        runtime: {
          powerbiassignment: fabricSemanticModel(),
        },
      }),
    },
  });
}