Make a Hugo site with the step pack's sample content in a sites folder, build and serve it, and prove it with its first webship-js feature.

`claude` is the default launcher; the text between the triple quotes is plain and can be given to another AI CLI as it is.

```
claude --permission-mode bypassPermissions """
Build a Hugo site named <name> in this sites folder and test it with webship-js
# ~/workspace/<dev|test|sandboxes|demos> · https://<name>.ddev.site · container-based (DDEV by default)
# the builder deletes a project of the same name first: stop if <name> is a site somebody still needs
# nothing on the host: no hugo, node, npm or npx outside the site's container
# a static site: no database and no accounts, and none is added to make a tool happy
# a feature to write or a run to read: the book Automated Functional Testing Recipes first (its README.md, then the matching chapter), from .claude/automated-functional-testing-recipes/ in the project, ~/.claude/automated-functional-testing-recipes/ or https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes

1. bash cmd-hugo-project.sh <name> --install --sample-content
   (the generator 0.171.2 in the container, the theme of its quick start at a pinned commit, the step pack's test site, built for https://<name>.ddev.site)
2. bash cmd-tools-hugo-cli.sh <name>
   tell me the version, the address and how many pages the build has
3. bash cmd-tools-testing.sh <name>
   webship-js, the step pack and tests/features/site.feature
4. bash cmd-tools-testing.sh <name> --dry-run --path tests/features/site.feature
5. bash cmd-tools-testing.sh <name> --run --path tests/features/site.feature
   the first feature fits the sample content: on a site of other content, tell me which scenarios do not apply instead of changing them

If a command fails, show the line that failed and stop. Do not retry with other flags.
When the feature is green: the address, the version, how many scenarios and steps passed.
Then ask me whether to keep the site or remove it with: bash cmd-tools-remove.sh <name>
"""
```
