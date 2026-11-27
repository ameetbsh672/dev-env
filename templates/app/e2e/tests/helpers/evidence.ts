import fs from 'node:fs';
import path from 'node:path';

/**
 * Path for a screenshot that counts as validation evidence: <app>/docs/evidence/<milestone>/<name>.png
 *
 * Existing evidence is kept: regression runs of older milestones must not overwrite it with newer UI.
 * A file is written there only when it doesn't exist yet, or when the run targets that milestone
 * (e2e.sh <app> --evidence M1). Otherwise the screenshot goes to the ignored test-results folder.
 */
export function evidencePath(milestone: string, name: string): string {
  const kept = path.resolve(__dirname, '../../../docs/evidence', milestone, `${name}.png`);
  const record = process.env.EVIDENCE_MILESTONE === milestone || !fs.existsSync(kept);
  const target = record ? kept : path.resolve(__dirname, '../../test-results/evidence', milestone, `${name}.png`);
  fs.mkdirSync(path.dirname(target), { recursive: true });
  return target;
}
