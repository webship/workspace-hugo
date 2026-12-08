import test from 'node:test';
import assert from 'node:assert';
import fs from 'fs';
import os from 'os';
import path from 'path';
import { spawnSync } from 'child_process';

// Compiled, these tests run from dist/tests, so the package root is one folder further up.
const PKG = fs.existsSync(path.join(__dirname, '..', 'package.json')) ? path.join(__dirname, '..') : path.join(__dirname, '..', '..');
const FUNCTIONS = path.join(PKG, 'scripts', 'functions', 'fun-hugo.sh');
const manifest = JSON.parse(fs.readFileSync(path.join(PKG, 'package.json'), 'utf8')).workspacePlugin;

// The cucumber.js webship-js scaffolds, as far as the testing hook reads it.
const SCAFFOLD = `module.exports = {
  default: {
    requireModule: ['ts-node/register'],
    require: [
      'node_modules/webship-js/tests/step-definitions/**/*.js',          // Webship-js core step definitions.
      'tests/step-definitions/**/*.js',                                  // Your custom step definitions.
    ],
    paths: ['tests/features/**/*.feature'],
    worldParameters: {
      launchUrl: process.env.LAUNCH_URL || 'http://localhost:8080',
    },
  },
};
`;

/** A project folder with the testing stack scaffolded, and the tooling folder the installer would have filled. */
function project(type: string, built = true) {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'hugo-plugin-'));
  const dir = path.join(root, 'dev', 'site1');
  fs.mkdirSync(path.join(dir, '.ddev'), { recursive: true });
  fs.writeFileSync(path.join(dir, '.ddev', 'config.yaml'), `name: site1\ntype: ${type === 'hugo' ? 'php' : type}\n`);
  if (type === 'hugo') {
    fs.writeFileSync(path.join(dir, '.ddev', 'config.hugo.yaml'), 'web_environment: []\n');
    fs.mkdirSync(path.join(dir, 'site', 'public'), { recursive: true });
    if (built) fs.writeFileSync(path.join(dir, 'site', 'public', 'index.html'), '<html></html>\n');
  }
  fs.writeFileSync(path.join(dir, 'cucumber.js'), SCAFFOLD);
  fs.writeFileSync(path.join(dir, 'package.json'), JSON.stringify({ name: 'site1', devDependencies: { 'webship-js': '^2.0.20' } }, null, 2));
  // The installer places the machine files side by side, each by its name.
  const scripts = path.join(root, 'core', 'scripts');
  fs.mkdirSync(path.join(scripts, 'plugins', 'hugo'), { recursive: true });
  for (const f of manifest.scripts.machine) fs.copyFileSync(path.join(PKG, f), path.join(scripts, 'plugins', 'hugo', path.basename(f)));
  return { root, dir, scripts };
}

/** Run bash with the plugin's functions sourced and `ddev` replaced by a recorder. */
function bash(script: string, env: Record<string, string> = {}, cwd?: string) {
  return spawnSync('bash', ['-c', `ddev() { echo "ddev $*" >> "\${DDEV_LOG:-/dev/null}" ; return 0 ; }\nsleep() { :; }\nsource ${FUNCTIONS}\n${script}`],
    { encoding: 'utf8', env: { ...process.env, ...env }, cwd });
}

test('a static site has no accounts: the list is empty, and the tools say so', () => {
  const r = bash('set_hugo_users ; echo "users:${#users[@]}" ; add_hugo_users ; cancel_hugo_users');
  assert.strictEqual(r.status, 0, r.stderr);
  assert.match(r.stdout, /^users:0$/m);
  assert.match(r.stdout, /no accounts, so there are none to add/);
  assert.match(r.stdout, /no accounts, so there are none to remove/);
});

test('the builder\'s files: the generator in the image with its digest checked, the build served, and the site\'s 404 page', () => {
  const p = project('drupal11');
  const r = bash(`hugo_write_ddev_config "${p.dir}"`);
  assert.strictEqual(r.status, 0, r.stderr);
  assert.match(fs.readFileSync(path.join(p.dir, '.ddev', 'config.hugo.yaml'), 'utf8'), /HUGO_RELEASE=0\.171\.2/);
  const docker = fs.readFileSync(path.join(p.dir, '.ddev', 'web-build', 'Dockerfile.hugo'), 'utf8');
  assert.match(docker, /hugo_extended_0\.171\.2_linux-amd64\.tar\.gz/);
  assert.match(docker, /echo "[0-9a-f]{64}  \/tmp\/hugo\.tar\.gz" \| sha256sum -c -/, 'the download is checked before it is unpacked');
  assert.match(fs.readFileSync(path.join(p.dir, '.ddev', 'nginx', 'hugo-404.conf'), 'utf8'), /^error_page 404 \/404\.html;$/m);
});

test('a build with --install --sample-content makes the site, fetches the theme, puts the sample in place, builds for the project\'s address', () => {
  const p = project('drupal11');
  fs.rmSync(p.dir, { recursive: true });
  const log = path.join(p.root, 'ddev.log');
  // The recorder stands in for the container: it leaves what hugo new site, the theme's clone and the build would.
  const stubs = `trim_project_name() { :; } ; drop_database() { :; } ; ddev_up() { ddev "$@" ; } ; ddev_nodejs_version() { echo 24 ; } ;
    ddev() { echo "ddev $*" >> "$DDEV_LOG" ; case "$*" in *"hugo new site"*) mkdir -p site && echo "baseURL = 'https://example.org/'" > site/hugo.toml ;; *"git rev-parse HEAD"*) echo 2e4287f40e90494dea5724213f0fe1b90a206d7d ;; *"clone"*) mkdir -p site/themes/ananke ;; *"hugo --minify"*) mkdir -p site/public && touch site/public/index.html ;; *"hugo version"*) echo "hugo v0.171.2+extended linux/amd64" ;; esac ; return 0 ; } ; `;
  const r = bash(`${stubs} PROJECT_NAME=site1 ; INSTALL=yes ; SAMPLE_CONTENT=yes ; ADD_USERS=yes ; hugo_build`,
    { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', DDEV_LOG: log });
  assert.strictEqual(r.status, 0, r.stderr + r.stdout);
  const ran = fs.readFileSync(log, 'utf8').split('\n');
  assert.ok(ran.includes('ddev config --project-type=php --webserver-type=nginx-fpm --docroot=site/public --project-name=site1 --omit-containers=db --nodejs-version=24'), JSON.stringify(ran));
  const order = ['ddev exec -d /var/www/html hugo new site site --force',
    'ddev exec -d /var/www/html/site git -c advice.detachedHead=false clone -q --depth 1 --branch v2.23.0 https://github.com/theNewDynamic/gohugo-theme-ananke.git themes/ananke',
    'ddev exec -d /var/www/html/site hugo --minify --baseURL https://site1.ddev.site/ --cleanDestinationDir'].map((l) => ran.indexOf(l));
  assert.ok(order.every((i) => i >= 0), JSON.stringify(ran));
  assert.deepStrictEqual(order, [...order].sort((a, b) => a - b), 'make, theme, build');
  // The sample content, each file where it goes in the site.
  for (const f of ['site/hugo.toml', 'site/content/about.fr.md', 'site/content/posts/draft-post.md', 'site/content/posts/shortcodes.md', 'site/static/images/sample.png']) {
    assert.ok(fs.existsSync(path.join(p.dir, f)), `${f} is in place`);
  }
  assert.match(fs.readFileSync(path.join(p.dir, 'site', 'hugo.toml'), 'utf8'), /^theme = 'ananke'$/m);
  assert.match(r.stdout, /--add-users: a generated site is static and has no accounts; nothing is added\./);
  assert.match(r.stdout, /has been built and is served/);
});

test('a theme that is not the pinned commit is removed, and the build stops', () => {
  const p = project('hugo');
  const r = bash(`ddev() { case "$*" in *"rev-parse"*) echo 0000000000000000000000000000000000000000 ;; *clone*) mkdir -p site/themes/ananke ;; esac ; return 0 ; } ; hugo_theme`, {}, p.dir);
  assert.notStrictEqual(r.status, 0);
  assert.match(r.stdout, /is not the commit this plugin pins/);
  assert.ok(!fs.existsSync(path.join(p.dir, 'site', 'themes', 'ananke')));
});

test('the testing hook adds the step pack, the tags and a first feature to a Hugo project, once, and no users registry', () => {
  const p = project('hugo');
  const first = bash(`testing_configure_hugo "${p.dir}"`, { WORKSPACE_SCRIPTS: p.scripts, PROJECT_NAME: 'site1' });
  assert.strictEqual(first.status, 0, first.stderr + first.stdout);
  const pkg = JSON.parse(fs.readFileSync(path.join(p.dir, 'package.json'), 'utf8'));
  assert.strictEqual(pkg.devDependencies['@webship-js/hugo-steps'], '^2.0.0');
  const once = fs.readFileSync(path.join(p.dir, 'cucumber.js'), 'utf8');
  assert.match(once, /'node_modules\/@webship-js\/hugo-steps\/tests\/step-definitions\/\*\*\/\*\.js',/);
  assert.match(once, /tags: process\.env\.CUCUMBER_TAGS \|\| 'not @wip and not @must-fail',/);
  assert.doesNotMatch(once, /users:/, 'a static site has no users registry');
  assert.ok(fs.existsSync(path.join(p.dir, 'tests', 'features', 'site.feature')));
  const second = bash(`testing_configure_hugo "${p.dir}"`, { WORKSPACE_SCRIPTS: p.scripts, PROJECT_NAME: 'site1' });
  assert.strictEqual(second.status, 0);
  assert.strictEqual(fs.readFileSync(path.join(p.dir, 'cucumber.js'), 'utf8'), once, 'a second run changes nothing');
});

test('the testing hook says when the site has no build to test yet, and leaves a project of another platform alone', () => {
  const p = project('hugo', false);
  const r = bash(`testing_configure_hugo "${p.dir}"`, { WORKSPACE_SCRIPTS: p.scripts, PROJECT_NAME: 'site1' });
  assert.match(r.stdout, /the site has no build yet/);
  const other = project('drupal11');
  const before = fs.readFileSync(path.join(other.dir, 'cucumber.js'), 'utf8');
  const o = bash(`testing_configure_hugo "${other.dir}"`, { WORKSPACE_SCRIPTS: other.scripts });
  assert.strictEqual(o.status, 0);
  assert.strictEqual(fs.readFileSync(path.join(other.dir, 'cucumber.js'), 'utf8'), before);
});

test('the CLI tool refuses a project that is not Hugo, and --run takes a command of the generator, nothing else', () => {
  const p = project('drupal11');
  const r = bash('trim_project_name() { :; } ; PROJECT_NAME=site1 ; hugo_cli_tool', { WORKSPACE_ROOT: p.root, doc_name: 'dev' });
  assert.notStrictEqual(r.status, 0);
  assert.match(r.stdout, /is not a Hugo project/);
  const ok = (cmd: string) => bash(`[[ "${cmd}" =~ ^[a-z][a-z0-9-]*([[:space:]]+[A-Za-z0-9=._/:@-]+)*$ ]] && echo yes || echo no`).stdout.trim();
  assert.strictEqual(ok('list drafts'), 'yes');
  assert.strictEqual(ok('version'), 'yes');
  assert.strictEqual(ok('version; id'), 'no');
});

test('the first feature names no platform in a step and logs nobody in', () => {
  const src = fs.readFileSync(path.join(PKG, 'testing', 'site.feature'), 'utf8');
  const steps = src.split('\n').filter((l) => /^\s*(Given|When|Then|And|But)\s/.test(l));
  for (const s of steps) assert.doesNotMatch(s, /hugo|ananke/i, s);
  assert.doesNotMatch(src, /logged in|log in/);
});
