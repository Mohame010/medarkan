export type RemoveResult = { deleted: string[]; error: boolean };

export type StorageCleanupOps = {
  list: (afterName: string | null, limit: number) => Promise<string[]>;
  remove: (names: string[]) => Promise<RemoveResult>;
};

export type StorageCleanupResult = {
  complete: boolean;
  deleted: number;
  reason: 'empty' | 'time_limit' | 'iteration_limit' | 'list_error' | 'remove_error';
};

export const PAGE_SIZE = 100;
export const CHUNK_SIZE = 50;
export const MAX_PAGES = 10;
export const WORK_BUDGET_MS = 20_000;

export function isCanonicalObjectName(userId: string, name: string): boolean {
  return name.startsWith(`${userId}/`) && name.length > userId.length + 1;
}

function chunks<T>(items: T[], size: number): T[][] {
  const output: T[][] = [];
  for (let index = 0; index < items.length; index += size) {
    output.push(items.slice(index, index + size));
  }
  return output;
}

function isOutOfTime(startedAt: number, now: () => number): boolean {
  return now() - startedAt >= WORK_BUDGET_MS;
}

export async function purgeAccountStorage(
  ops: StorageCleanupOps,
  now: () => number = Date.now,
): Promise<StorageCleanupResult> {
  const startedAt = now();
  let deleted = 0;
  let afterName: string | null = null;

  for (let page = 0; page < MAX_PAGES; page++) {
    if (isOutOfTime(startedAt, now)) {
      return { complete: false, deleted, reason: 'time_limit' };
    }

    let names: string[];
    try {
      names = await ops.list(afterName, PAGE_SIZE);
    } catch {
      return { complete: false, deleted, reason: 'list_error' };
    }

    if (names.length === 0) {
      return { complete: true, deleted, reason: 'empty' };
    }
    if (names.length > PAGE_SIZE || names.some((name) => typeof name !== 'string')) {
      return { complete: false, deleted, reason: 'list_error' };
    }

    const sorted = [...names].sort();
    if (sorted.some((name, index) => name !== names[index]) ||
      (afterName !== null && names[0] <= afterName)) {
      return { complete: false, deleted, reason: 'list_error' };
    }

    for (const batch of chunks(names, CHUNK_SIZE)) {
      if (isOutOfTime(startedAt, now)) {
        return { complete: false, deleted, reason: 'time_limit' };
      }
      let result: RemoveResult;
      try {
        result = await ops.remove(batch);
      } catch {
        return { complete: false, deleted, reason: 'remove_error' };
      }
      const confirmed = new Set(result.deleted);
      if (result.error || batch.some((name) => !confirmed.has(name))) {
        return { complete: false, deleted, reason: 'remove_error' };
      }
      deleted += batch.length;
    }

    afterName = names[names.length - 1];
    if (names.length < PAGE_SIZE) {
      try {
        const remaining = await ops.list(null, 1);
        return remaining.length === 0
          ? { complete: true, deleted, reason: 'empty' }
          : { complete: false, deleted, reason: 'iteration_limit' };
      } catch {
        return { complete: false, deleted, reason: 'list_error' };
      }
    }
  }

  return { complete: false, deleted, reason: 'iteration_limit' };
}

