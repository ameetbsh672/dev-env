import fs from 'node:fs';
import path from 'node:path';

/**
 * Returns a path under <app>/docs/evidence/<milestone>/<name>.png, creating the folder.
 * Use it for screenshots that count as validation evidence for a milestone.
 */
export function evidencePath(milestone: string, name: string): string {
  const dir = path.resolve(__dirname, '../../../docs/evidence', milestone);
  fs.mkdirSync(dir, { recursive: true });
  return path.join(dir, `${name}.png`);
}
