#!/usr/bin/env bash
set -euo pipefail

mkdir -p src/reports
cat <<'EOF' > src/reports/summary.ts
export type TReportEntry = {
  category: string;
  type: 'income' | 'expense';
  amountCents: number;
};

export function sumByType(
  entries: TReportEntry[],
  type: 'income' | 'expense',
): number {
  return entries
    .filter((entry) => entry.type === type)
    .reduce((acc, entry) => acc + entry.amountCents, 0);
}
EOF
