# @webship.co/workspace-hugo

<!-- links:start -->
**Links:** [npm](https://www.npmjs.com/package/@webship.co/workspace-hugo) · [GitHub](https://github.com/webship/workspace-hugo) · [Issues](https://github.com/webship/workspace-hugo/issues) · [Changelog](https://github.com/webship/workspace-hugo/blob/1.0.x/CHANGELOG.md) · [Docs](https://webship.co/docs/webship-workspace/1.0.x/plugins/hugo) · [Webship Workspace](https://webship.co/docs/webship-workspace/1.0.x)
<!-- links:end -->

Hugo, the static site generator, for the [Webship Workspace](https://github.com/webship/workspace), container-based
(DDEV by default). The plugin brings:

- **a builder**, `cmd-hugo-project.sh`: a site made by the generator (`hugo new site`), with the theme of its quick
  start (Ananke, at a pinned commit), built for the project's address and served by the container's web server, with
  the step pack's test site as sample content;
- **a tool**, `cmd-tools-hugo-cli.sh`: what a site is, a build, the sample content, a command of the generator;
- **the step pack** [`@webship-js/hugo-steps`](https://github.com/webship/hugo-steps) wired into the workspace's
  testing setup, with a first feature for a site;
- **AI items** in their folders: two agents, a skill, a command and a prompt.

## Install

```bash
cd ~/workspace
bash core/scripts/plugins.sh --require @webship.co/workspace-hugo   # npm install into the dashboard
bash core/scripts/plugins.sh --activate hugo --with-needs           # plugins.hugo in settings.yml
bash core/scripts/plugins.sh --install hugo                         # commands, functions, args, sample content, AI items
```

Or the same steps with the core's command line, from the workspace: `webship-workspace plugin require hugo --with-needs`, then `plugin activate`, `plugin install` (and `plugin configure`) with the same name.

The same steps are buttons on the dashboard's **Settings → Plugins** page. The plugin has nothing to configure.
`--install` is idempotent. `--uninstall` removes what it placed; an AI item you edited stays.

## What it needs

A workspace starts empty, so the manifest says what else this plugin needs (`needs`):

- one sites folder, for the builder and the tool: `dev`, `test`, `sandboxes`, `demos` (`dev` is the one added when
  none is there). The folder also carries `cmd-tools-testing.sh` and the Users tools this plugin's hooks answer to.
- `ai-agents`, `ai-skills`, `ai-commands` and `ai-prompts`: the AI folders its agents, its skill, its command and its
  prompt are placed in.

Everything the builder runs for a site runs in the site's own container, through the container tool the workspace
already needs (DDEV); the plugin asks for no command of its own on the machine. The first build of a project
downloads the generator into its web image (about 20 MB, checked against the release's digest) and the theme from
GitHub.

## What the package holds

| Path | What it is |
| --- | --- |
| `commands/cmd-hugo-project.sh` | The builder, in the Build list as **Hugo (static site)**, installed into every sites folder |
| `commands/cmd-tools-hugo-cli.sh` | The tool for one project: what the site is, a build, the sample content, a command of the generator |
| `scripts/functions/fun-hugo.sh` | The bash functions behind both, sourced by bootstrap once installed; the names the core's tools look for (`set_hugo_users`, `add_hugo_users`, `cancel_hugo_users`, `testing_configure_hugo`) |
| `scripts/args/arg-hugo.sh`, `arg-hugo-cli.sh` | Their argparse; the Build form draws the builder's flags from the first |
| `sample/` | The sample content: the step pack's test site (its configuration, posts, pages and image) |
| `testing/site.feature` | The first feature a Hugo project gets when testing is set up |
| `ai/agents/hugo-site-builder.md` | The agent that makes and maintains Hugo sites with these commands |
| `ai/agents/hugo-tester.md` | The agent that writes and runs scenarios with the Hugo step pack |
| `ai/skills/hugo-scenarios/` | The skill: the step pack's phrases by area, the sample content, the traps found on a real site, three example features |
| `ai/commands/hugo-test.md` | The slash command `/hugo-test <site>`: set up, match every step, run, report |
| `ai/prompts/hugo-build-and-test.md` | A prompt: the whole launch command for a new session |
| `src/index.ts` | `register(api)`: what the assistant is told about Hugo here |
| `features/hugo.feature` | Scenarios for the dashboard's own browser suite |
| `docs/plugin-items-pattern.md` | How a plugin carries its own commands and AI items, and how to prove it |

The `workspacePlugin` block in `package.json` is the manifest the installer reads.

## Users and roles

None: the sites this covers have no sign-in, so no account is needed.

## The commands

### Build a site

```bash
cd ~/workspace/sandboxes                                    # or dev, test, demos
bash cmd-hugo-project.sh blog --install --sample-content    # the step pack's test site, built and served
bash cmd-hugo-project.sh blog --install                     # an empty site with the theme, built and served
bash cmd-hugo-project.sh blog                               # made, left to build
```

| Flag | What it does |
| --- | --- |
| `--install` | Build the site for `https://<name>.ddev.site` (its links, aliases, feed and sitemap name that address) and serve it |
| `--sample-content` | Put the step pack's test site in the site: seven posts (a draft and a future one among them), tags and categories, English and French, an old address, a figure and highlighted code |
| `--add-users` | A generated site is static: nothing is added |
| `--launch` | Open the site when it is ready |

The project has no database. The container's web server serves `site/public` and answers a missing page with the
site's own `404.html` and the status 404 (`.ddev/nginx/hugo-404.conf`). A project of the same name is deleted first.

### Work on a site

```bash
bash cmd-tools-hugo-cli.sh blog                          # what the site is: the generator, the build
bash cmd-tools-hugo-cli.sh blog --build                  # build again after a change
bash cmd-tools-hugo-cli.sh blog --sample-content         # the sample content, then build
bash cmd-tools-hugo-cli.sh blog --run "list drafts"      # a command of the generator, in site/
```

### Test a site

```bash
bash cmd-tools-testing.sh blog                           # webship-js, the step pack, a first feature
bash cmd-tools-testing.sh blog --run
```

The testing setup adds `@webship-js/hugo-steps` to the project, its step definitions to `cucumber.js` and the tags
that keep the pack's assertions that must fail out of a normal run, and places `tests/features/site.feature`, which
passes on a site built with `--install --sample-content`. There is no users registry: the site has no accounts.

## The AI items

| Kind | Item | What it is for |
| --- | --- | --- |
| Agent | `hugo-site-builder` | Make, build and look after Hugo sites |
| Agent | `hugo-tester` | Test a site with the step pack: look at the pages first, write scenarios, run, read |
| Skill | `hugo-scenarios` | The pack's phrases by area, the sample content, the traps found on a real site, whole features |
| Command | `/hugo-test <site>` | Set the testing stack up, run the suite, report |
| Prompt | `hugo-build-and-test` | Make a site with the sample content and prove it with its first feature |

## Develop it

```bash
npm install     # builds dist/ (TypeScript)
npm run lint
npm test        # the manifest, the commands, the AI items, the functions against a scaffolded project
```

## Sponsor

Webship-js, its step packs, Webship Workspace and its plugins are free and open source. If they help your team, please [sponsor Webship](https://webship.co/sponsor). Sponsorship keeps them working with every new release of the platforms they test.

## License

ISC (see `LICENSE`). Hugo itself is Apache-2.0 and the theme Ananke MIT: the plugin downloads them and carries neither.

## Languages

The strings this plugin draws are in `i18n/en.json`, written from the sources by the core's extractor, and translated in `i18n/ar.json`, which the manifest's `translations` ships. On a dashboard drawn in Arabic the plugin's menus, pages and settings labels are in Arabic; an older dashboard shows the English text.

After changing a text a person reads, run `WORKSPACE_APP=<core>/core/workspace-app npm run i18n` and add its translation to each catalog: `npm test` fails on a string that is not in the catalogs.
