#!/usr/bin/env bash

# Installed by the Hugo plugin (plugins.sh --install hugo); __WORKSPACE__ is the workspace it was installed into.
#
# A Hugo site of this folder: what it is; --build builds it again; --sample-content puts the step pack's test site in
# it; --run runs a command of the generator in the folder of the site.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="hugo";

ARGPARSE_DESCRIPTION="A Hugo site of __WORKSPACE__: what it is, a build, the sample content, a command of the generator"
# The args file comes with the plugin: core/scripts/plugins/hugo/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/hugo/args/arg-hugo-cli.sh || exit 1 ;

shift $#;

hugo_cli_tool ;
