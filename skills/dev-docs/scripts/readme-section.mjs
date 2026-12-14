#!/usr/bin/env node
// readme-section.mjs — thay thân một mục README do dev-docs sở hữu (references/write-docs.md §1); mục chưa có
// thì nối vào cuối file. Mọi byte ngoài mục giữ nguyên. Heading trong khối code rào bị bỏ qua.
//   readme-section.mjs <README> "<heading>" <body-file|-> [--level 2] [--apply]
//     không --apply: in diff -u và dừng; --apply: ghi file
//   readme-section.mjs --self-check
// Thoát 0 xong (kể cả không đổi) · 2 sai tham số / heading trùng.
import { existsSync, readFileSync, writeFileSync, mkdtempSync, rmSync, realpathSync } from 'node:fs';
import { join } from 'node:path';
import { tmpdir } from 'node:os';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const HEAD = /^(#{1,6})\s+(.*?)\s*#*\s*$/;

// → { text, action: replaced|appended|unchanged } ; throw khi heading trùng
export function setSection(text, heading, body, level = 2) {
  const lines = text.split('\n'), want = heading.trim().toLowerCase(), hits = [];
  let fence = null;
  const heads = lines.map((l, i) => {
    const f = l.match(/^\s*(`{3,}|~{3,})/);
    if (f) { if (!fence) fence = f[1][0]; else if (f[1][0] === fence) fence = null; return null; }
    const m = !fence && l.match(HEAD);
    return m ? { i, level: m[1].length, text: m[2].trim().toLowerCase() } : null;
  }).filter(Boolean);
  for (const h of heads) if (h.text === want) hits.push(h);
  if (hits.length > 1) throw new Error('heading "' + heading + '" appears ' + hits.length + ' times');
  const b = body.replace(/\s+$/, '');
  if (!hits.length) {
    const sep = text === '' ? '' : text.endsWith('\n\n') ? '' : text.endsWith('\n') ? '\n' : '\n\n';
    return { text: text + sep + '#'.repeat(level) + ' ' + heading.trim() + '\n\n' + b + '\n', action: 'appended' };
  }
  const h = hits[0], next = heads.find((x) => x.i > h.i && x.level <= h.level);
  const end = next ? next.i : lines.length;
  const tail = next ? ['', ...lines.slice(end)] : (text.endsWith('\n') ? [''] : []);
  const out = [...lines.slice(0, h.i + 1), '', ...b.split('\n'), ...tail].join('\n');
  return { text: out, action: out === text ? 'unchanged' : 'replaced' };
}

function selfCheck() {
  const eq = (a, b, m) => { if (a !== b) throw new Error(m + ':\n' + JSON.stringify(a) + '\n!==\n' + JSON.stringify(b)); };
  const fence = '```';
  const readme = '# App\n\nIntro kept.\n\n## Features\n\nold row\n\n' + fence + 'sh\n## not a heading\n' + fence + '\n\n### Sub\n\nsub text\n\n## Mine\n\nuser text  \n';
  let r = setSection(readme, 'features', '| a |\n\n');
  eq(r.action, 'replaced', 'replace');
  eq(r.text, '# App\n\nIntro kept.\n\n## Features\n\n| a |\n\n## Mine\n\nuser text  \n', 'replace text (subsections belong to the section)');
  eq(setSection(r.text, 'Features', '| a |').action, 'unchanged', 'idempotent');
  r = setSection(readme, 'Remaining work', '- x', 2);
  eq(r.text, readme + '\n## Remaining work\n\n- x\n', 'append');
  eq(setSection('', 'Tree', 'x', 3).text, '### Tree\n\nx\n', 'empty file');
  eq(setSection('## Tree\nold', 'Tree', 'new').text, '## Tree\n\nnew', 'no trailing newline kept');
  let threw = false; try { setSection('## A\n## A\n', 'A', 'x'); } catch { threw = true; }
  eq(threw, true, 'duplicate heading');
  console.log('readme-section self-check: ok (replace, fenced heading ignored, idempotent, append, empty, duplicate)');
}

if (realpathSync(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const a = process.argv.slice(2);
  if (a.includes('--self-check')) { selfCheck(); process.exit(0); }
  if (a.includes('-h') || a.includes('--help')) { console.log(readFileSync(fileURLToPath(import.meta.url), 'utf8').split('\n').slice(1, 7).join('\n')); process.exit(0); }
  const apply = a.includes('--apply'), li = a.indexOf('--level');
  const level = li >= 0 ? Number(a[li + 1]) : 2;
  const pos = a.filter((x, i) => !x.startsWith('--') && (li < 0 || i !== li + 1));
  if (pos.length !== 3 || !(level >= 1 && level <= 6) || (pos[2] !== '-' && !existsSync(pos[2]))) {
    console.error('readme-section: usage: readme-section.mjs <README> "<heading>" <body-file|-> [--level 2] [--apply]'); process.exit(2);
  }
  const [readme, heading, bodyFile] = pos;
  const old = existsSync(readme) ? readFileSync(readme, 'utf8') : '';
  let r;
  try { r = setSection(old, heading, readFileSync(bodyFile === '-' ? 0 : bodyFile, 'utf8'), level); }
  catch (e) { console.error('readme-section: ' + e.message); process.exit(2); }
  if (r.action === 'unchanged') { console.log('readme-section: "' + heading + '" unchanged'); process.exit(0); }
  if (apply) { writeFileSync(readme, r.text); console.log('readme-section: "' + heading + '" ' + r.action + ' in ' + readme); process.exit(0); }
  const d = mkdtempSync(join(tmpdir(), 'readme-section-'));
  writeFileSync(join(d, 'a'), old); writeFileSync(join(d, 'b'), r.text);
  process.stdout.write(spawnSync('diff', ['-u', '--label', readme, '--label', readme + ' (new)', join(d, 'a'), join(d, 'b')], { encoding: 'utf8' }).stdout);
  rmSync(d, { recursive: true, force: true });
  console.log('readme-section: "' + heading + '" would be ' + r.action + ' — preview only, add --apply to write');
}
