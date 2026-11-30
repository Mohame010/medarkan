export type Counts = {
  listed: number;
  deleted: number;
  failed: number;
  marked: number;
  iterations: number;
  stoppedBecause: string;
};

export type RemoveResult = { deleted: string[]; error: boolean };
export type PurgeOps = {
  list: () => Promise<string[]>;
  remove: (names: string[]) => Promise<RemoveResult>;
  mark: () => Promise<number>;
};

export const PAGE_SIZE = 100;
export const CHUNK_SIZE = 50;
export const MAX_LIST_PASSES = 5;
export const MAX_MARK_PASSES = 5;
export const WORK_BUDGET_MS = 25_000;

export function chunks<T>(items: T[], size: number): T[][] {
  const output: T[][] = [];
  for (let i = 0; i < items.length; i += size) output.push(items.slice(i, i + size));
  return output;
}

export function outOfTime(startedAt: number, now: () => number): boolean {
  return now() - startedAt >= WORK_BUDGET_MS;
}

class BudgetExpired extends Error {}

async function withinBudget<T>(work: () => Promise<T>, startedAt: number,
  now: () => number): Promise<T> {
  const remaining = WORK_BUDGET_MS - (now() - startedAt);
  if (remaining <= 0) throw new BudgetExpired();
  let timer: number | undefined;
  try {
    return await Promise.race([
      work(),
      new Promise<never>((_, reject) => {
        timer = setTimeout(() => reject(new BudgetExpired()), remaining);
      }),
    ]);
  } finally {
    if (timer !== undefined) clearTimeout(timer);
  }
}

export async function runPurge(ops: PurgeOps, now: () => number = Date.now): Promise<Counts> {
  const startedAt = now();
  const counts: Counts = { listed: 0, deleted: 0, failed: 0, marked: 0,
    iterations: 0, stoppedBecause: 'empty' };
  const failedNames = new Set<string>();
  const deletedNames = new Set<string>();

  for (let pass = 0; pass < MAX_LIST_PASSES; pass++) {
    if (outOfTime(startedAt, now)) { counts.stoppedBecause = 'time_limit'; break; }
    let names: string[];
    try { names = await withinBudget(ops.list, startedAt, now); }
    catch (error) { counts.stoppedBecause = error instanceof BudgetExpired ? 'time_limit' : 'list_error'; break; }
    counts.iterations++;
    counts.listed += names.length;
    if (names.length === 0) { counts.stoppedBecause = 'empty'; break; }
    let pageProgress = 0;
    const candidates = names.filter((name) => !failedNames.has(name) && !deletedNames.has(name));
    for (const batch of chunks(candidates, CHUNK_SIZE)) {
      if (outOfTime(startedAt, now)) { counts.stoppedBecause = 'time_limit'; break; }
      let result: RemoveResult;
      try { result = await withinBudget(() => ops.remove(batch), startedAt, now); }
      catch (error) {
        if (error instanceof BudgetExpired) { counts.stoppedBecause = 'time_limit'; break; }
        result = { deleted: [], error: true };
      }
      if (result.error && batch.length > 1) {
        // Isolate the bad object while continuing the other objects in the chunk.
        for (const name of batch) {
          if (outOfTime(startedAt, now)) { counts.stoppedBecause = 'time_limit'; break; }
          let single: RemoveResult;
          try { single = await withinBudget(() => ops.remove([name]), startedAt, now); }
          catch (error) {
            if (error instanceof BudgetExpired) { counts.stoppedBecause = 'time_limit'; break; }
            single = { deleted: [], error: true };
          }
          const matched = single.error ? [] : single.deleted.filter((item) => item === name);
          if (matched.length && !deletedNames.has(name)) {
            deletedNames.add(name); counts.deleted++; pageProgress++;
          } else if (!failedNames.has(name)) {
            failedNames.add(name); counts.failed++;
          }
        }
      } else {
        const confirmed = new Set(result.error ? [] : result.deleted);
        for (const name of batch) {
          if (confirmed.has(name) && !deletedNames.has(name)) {
            deletedNames.add(name); counts.deleted++; pageProgress++;
          } else if (!failedNames.has(name)) {
            failedNames.add(name); counts.failed++;
          }
        }
      }
      if (counts.stoppedBecause === 'time_limit') break;
    }
    if (counts.stoppedBecause === 'time_limit') break;
    if (pageProgress === 0) { counts.stoppedBecause = 'no_progress'; break; }
    if (pass === MAX_LIST_PASSES - 1) counts.stoppedBecause = 'iteration_limit';
  }

  for (let pass = 0; pass < MAX_MARK_PASSES; pass++) {
    if (outOfTime(startedAt, now)) { counts.stoppedBecause = 'time_limit'; break; }
    let marked: number;
    try { marked = await withinBudget(ops.mark, startedAt, now); }
    catch (error) { counts.stoppedBecause = error instanceof BudgetExpired ? 'time_limit' : 'mark_error'; break; }
    counts.marked += marked;
    if (marked < PAGE_SIZE) break;
    if (pass === MAX_MARK_PASSES - 1) counts.stoppedBecause = 'mark_limit';
  }
  return counts;
}
