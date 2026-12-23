#!/usr/bin/env node
// Runs axe-core on the page a playwright-cli session has open, so signed-in pages work.
// Exit 0: no violations. Exit 1: violations. Exit 2: the check did not run.
import { execFileSync } from 'node:child_process';
import { existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const AXE_VERSION = '4.14.1';
const WCAG_AA_TAGS = ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa'];
const MAX_OUTPUT_BYTES = 64 * 1024 * 1024;
const EXIT = { clean: 0, violations: 1, didNotRun: 2 };
const USAGE = `Usage: axe-page.mjs [-s=<session>] [--include=<css selector>]

Checks the page that is open in the playwright-cli session against WCAG 2.2 A and AA.
Prints JSON: url, violations, and needsReview (what axe could not decide).`;

const run = (command, args) =>
  execFileSync(command, args, { encoding: 'utf8', maxBuffer: MAX_OUTPUT_BYTES, stdio: ['ignore', 'pipe', 'pipe'] });

const downloadAxe = directory => {
  run('npm', ['pack', `axe-core@${AXE_VERSION}`, '--silent', '--pack-destination', directory]);
  run('tar', ['-xzf', join(directory, `axe-core-${AXE_VERSION}.tgz`), '-C', directory]);
  return readFileSync(join(directory, 'package', 'axe.min.js'), 'utf8');
};

const readAxeSource = directory => {
  const installed = join(process.cwd(), 'node_modules', 'axe-core', 'axe.min.js');
  return existsSync(installed) ? readFileSync(installed, 'utf8') : downloadAxe(directory);
};

// Evaluating the source, instead of adding a script tag, also works under a strict CSP.
const buildPageCode = (axeSource, include) => `async page => {
  const source = ${JSON.stringify(`${axeSource};undefined`)};
  for (const frame of page.frames()) await frame.evaluate(source);
  return await page.evaluate(async ({ include, tags }) => {
    if (include && !document.querySelector(include)) throw new Error('No element matches ' + include);
    const result = await axe.run(include || document, { runOnly: { type: 'tag', values: tags } });
    const shorten = rules => rules.map(rule => ({
      id: rule.id,
      impact: rule.impact,
      help: rule.help,
      wcag: rule.tags.filter(tag => /^wcag\\d{3,}$/.test(tag)),
      helpUrl: rule.helpUrl,
      nodes: rule.nodes.map(node => ({ target: node.target, html: node.html.slice(0, 200), why: node.failureSummary })),
    }));
    return {
      url: location.href,
      axe: result.testEngine.version,
      rulesPassed: result.passes.length,
      violations: shorten(result.violations),
      needsReview: shorten(result.incomplete),
    };
  }, ${JSON.stringify({ include, tags: WCAG_AA_TAGS })});
}`;

const parseReport = output => {
  const section = output.split(/^### /m).find(part => part.startsWith('Result\n'));
  if (!section) throw new Error(output.trim().slice(0, 500) || 'playwright-cli printed nothing');
  const report = JSON.parse(section.slice('Result\n'.length));
  if (!Array.isArray(report.violations)) throw new Error('axe-core gave no result');
  return report;
};

const main = () => {
  const args = process.argv.slice(2);
  if (args.includes('--help')) {
    console.log(USAGE);
    return EXIT.clean;
  }
  const unknown = args.find(arg => !/^(-s|--include)=./.test(arg));
  if (unknown) throw new Error(`unknown argument ${unknown}\n${USAGE}`);
  const session = args.filter(arg => arg.startsWith('-s='));
  const include = args.find(arg => arg.startsWith('--include='))?.slice('--include='.length) ?? null;

  const workDirectory = mkdtempSync(join(tmpdir(), 'axe-page-'));
  try {
    const codePath = join(workDirectory, 'axe-run.js');
    writeFileSync(codePath, buildPageCode(readAxeSource(workDirectory), include));
    const report = parseReport(run('playwright-cli', [...session, 'run-code', `--filename=${codePath}`]));
    console.log(JSON.stringify(report, null, 2));
    return report.violations.length > 0 ? EXIT.violations : EXIT.clean;
  } finally {
    rmSync(workDirectory, { recursive: true, force: true });
  }
};

try {
  process.exitCode = main();
} catch (error) {
  console.error(`axe-page did not run: ${error.stderr || error.stdout || error.message}`);
  process.exitCode = EXIT.didNotRun;
}
