#!/usr/bin/env bash

# workspace-name: Hugo (static site)

# Installed by the Hugo plugin (plugins.sh --install hugo); __WORKSPACE__ is the workspace it was installed into.
#
# Make a site with the generator (hugo new site) and the theme of its quick start, in a container, at
# https://<name>.ddev.site. With --sample-content the step pack's test site goes in it; with --install it is built and
# the container's web server serves the build. A generated site is static: it has no accounts.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# The template the site is made from: one of Hugo's own (blog, basics, minimal, …), or a
# repository on GitHub (user/repository).
site_template="blog";

# Distribution.
distribution_name="hugo";
distribution_title="Hugo";
distribution_webroot="site/public";

ARGPARSE_DESCRIPTION="Build a ${distribution_title} site in __WORKSPACE__"
# The args file comes with the plugin: core/scripts/plugins/hugo/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/hugo/args/arg-hugo.sh || exit 1 ;

shift $#;

hugo_build ;
