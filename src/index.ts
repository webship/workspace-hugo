/**
 * Hugo for Webship Workspace: a platform plugin.
 *
 * What the package carries is placed by the installer from the manifest: the builder and the
 * the generator's tool in the sites folders, their functions and argparse under
 * core/scripts/plugins/hugo/, its AI items (ai/) in the AI folders. The dashboard needs nothing
 * drawn for it: the builder is in the Build list because it is a cmd-*-project.sh, the row menus
 * are the core's, the AI items are listed like any other. What register() adds is what the
 * assistant is told.
 *
 * Everything the dashboard is asked for goes through `api`; this package requires nothing from the
 * dashboard's own files, so it can be installed from npm and removed without a trace.
 */

import type { PluginApi } from '@webship.co/workspace-plugin-api';

/** The plugin's name, which its functions are named after. */
export const PLATFORM = 'hugo';

/** The commands the installer places in every sites folder. */
export const COMMANDS = ['cmd-hugo-project.sh', 'cmd-tools-hugo-cli.sh'];

/** The agents the installer places in the AI Agents folder. */
export const AGENTS = ['hugo-site-builder', 'hugo-tester'];

/** The skill the installer places in the AI Skills folder (a folder each, with its SKILL.md). */
export const SKILLS = ['hugo-scenarios'];

/** The slash command the installer places in the AI Commands folder. */
export const AI_COMMANDS = ['hugo-test'];

/** The prompt the installer places in the AI Prompts folder: a whole launch command for a new session. */
export const PROMPTS = ['hugo-build-and-test'];

/** What the assistant is told about Hugo in this workspace. */
export function assistantContext(): string {
  return [
    'Hugo (a plugin, @webship.co/workspace-hugo), the static site generator: a site is made with',
    '`bash cmd-hugo-project.sh <name> --install --sample-content` from a sites folder (dev, test, sandboxes, demos),',
    'in a container like every other project: the generator 0.171.2 (extended, its download checked) in the web image, the site in <name>/site with the theme of its quick start (Ananke, at a pinned commit),',
    'built for https://<name>.ddev.site and served there by the container\'s web server, a missing page answered with the site\'s 404 page. It is static: there is no database and there are no accounts.',
    '`--sample-content` puts the step pack\'s test site in it: seven posts (a draft and a future one among them), tags and categories, English and French, an old address, a figure and highlighted code.',
    '`bash cmd-tools-hugo-cli.sh <name>` says what the site is; `--build` builds it again after a change, `--sample-content` adds the sample content and builds, `--run "<command>"` runs the generator in the site\'s folder (version, list drafts …).',
    '`bash cmd-tools-testing.sh <name>` sets up webship-js with the Hugo step pack; `--run` runs the suite against the build.',
    `For Hugo work, hand over to the agents ${AGENTS.map((a) => `\`${a}\``).join(' and ')}.`,
    `The plugin also places the skill ${SKILLS.map((a) => `\`${a}\``).join(', ')} (the step pack's phrases, by area) in ai-skills/,`,
    `the command ${AI_COMMANDS.map((a) => `\`/${a} <site>\``).join(', ')} in ai-commands/ and the prompt ${PROMPTS.map((a) => `\`${a}\``).join(' and ')} in ai-prompts/.`,
    'Never run the generator, node or npm on the host for a project.',
  ].join(' ');
}

export function register(api: PluginApi): void {
  api.addAssistantContext(assistantContext);
}
