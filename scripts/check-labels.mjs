// Memastikan kode di labels.json sama dengan domain category/difficulty di migrasi SQL.
// Jalankan dari root repo: node scripts/check-labels.mjs
import { readFileSync, readdirSync, existsSync } from 'node:fs';

// labels.json pindah ke frontend saat FE-13; sebelum itu masih di backend.
const labelsPath = ['frontend/src/lib/labels.json', 'backend/labels.json'].find((p) => existsSync(p));
const labels = JSON.parse(readFileSync(labelsPath, 'utf8'));

const dir = 'supabase/migrations';
const sql = readdirSync(dir)
	.sort()
	.map((f) => readFileSync(`${dir}/${f}`, 'utf8'))
	.join('\n');

let failed = false;
for (const group of ['category', 'difficulty']) {
	const m = [...sql.matchAll(new RegExp(`create domain public\\.${group}\\b[\\s\\S]*?check \\(value in \\(([^)]*)\\)\\)`, 'gi'))].at(-1);
	if (!m) {
		console.error(`domain public.${group} tidak ditemukan di ${dir}`);
		failed = true;
		continue;
	}
	const inSql = [...m[1].matchAll(/'([^']+)'/g)].map((x) => x[1]).sort();
	const inJson = Object.keys(labels[group] ?? {}).sort();
	if (inSql.join() !== inJson.join()) {
		console.error(`${group}: SQL [${inSql}] ≠ ${labelsPath} [${inJson}]`);
		failed = true;
	}
}

if (failed) process.exit(1);
console.log(`labels OK (${labelsPath})`);
