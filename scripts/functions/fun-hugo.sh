#!/usr/bin/env bash

# Hugo for the Webship Workspace: make a site with the generator, with the theme its quick start uses (Ananke), build
# it, serve the built site, run the generator on it, and wire its step pack into the testing setup.
#
# Placed by `plugins.sh --install hugo` in core/scripts/plugins/hugo/functions/, where bootstrap sources it after the
# core's own functions. Everything runs in the project's container (DDEV by default), never on the host: the
# generator is in the web image (the release this plugin pins, its download checked against the release's digest),
# the site is the project's site/ folder, and the container's web server serves its build (site/public) at the
# project's address, answering a missing page with the site's own 404 page. There is no database.
#
# A generated site is static: it has no accounts. DDEV has no project type for it, so a Hugo project is recognised by
# a file (.ddev/config.hugo.yaml, written by the builder), and four names are the ones the core's tools look for:
#   set_hugo_users          an empty list: there are no accounts  (cmd-tools-add-users.sh <project> hugo)
#   add_hugo_users          says so, and adds nothing             (the same tool)
#   cancel_hugo_users       says so, and removes nothing          (cmd-tools-cancel-users.sh <project> hugo)
#   testing_configure_hugo  the step pack in the testing stack    (cmd-tools-testing.sh <project>)

# The step pack a Hugo project is tested with, and the release line it is required at.
readonly HUGO_STEPS_PACKAGE='@webship-js/hugo-steps';
readonly HUGO_STEPS_VERSION='^2.0.0';

# The generator this plugin pins (its extended edition), and the digest of its download.
readonly HUGO_RELEASE='0.171.2';
readonly HUGO_SHA256='00e1b0726d687284446337c5308d53a83e64758825a43248086a121124cf13a1';
readonly HUGO_DOWNLOAD="https://github.com/gohugoio/hugo/releases/download/v${HUGO_RELEASE}/hugo_extended_${HUGO_RELEASE}_linux-amd64.tar.gz";

# The theme of the generator's quick start, at the commit this plugin pins.
readonly HUGO_THEME_REPO='https://github.com/theNewDynamic/gohugo-theme-ananke.git';
readonly HUGO_THEME_TAG='v2.23.0';
readonly HUGO_THEME_COMMIT='2e4287f40e90494dea5724213f0fe1b90a206d7d';

# Where the site lives in the web container.
readonly HUGO_SITE='/var/www/html/site';

# The sample content of --sample-content: the step pack's test site, placed by the plugin's install beside its scripts
# (each file by its name), and where each goes in the site.
readonly HUGO_SAMPLE='hugo.toml:. about.md:content about.fr.md:content first-post.md:content/posts first-post.fr.md:content/posts second-post.md:content/posts third-post.md:content/posts fourth-post.md:content/posts fifth-post.md:content/posts draft-post.md:content/posts future-post.md:content/posts shortcodes.md:content/posts sample.png:static/images';

# A static site has no accounts: the list is empty.
function set_hugo_users() {
  users=();
}

# Is this folder a Hugo project? The builder leaves .ddev/config.hugo.yaml in it.
function hugo_is_project() {
  local project_path="$1";
  [ -f "${project_path}/.ddev/config.hugo.yaml" ] ;
}

# Go to the project a tool was asked about, or say why not.
function hugo_enter_project() {
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}";
  if [ ! -d "${project_path}" ] ; then
    echo "No project ${PROJECT_NAME} in ${WORKSPACE_ROOT}/${doc_name}." ;
    return 1 ;
  fi
  if ! hugo_is_project "${project_path}" ; then
    echo "${doc_name}/${PROJECT_NAME} is not a Hugo project (it has no .ddev/config.hugo.yaml)." ;
    return 1 ;
  fi
  cd "${project_path}" || return 1 ;
}

# What the container tool is told about the site: the generator in the web image (its download checked), the web
# server's document root the build (site/public), and its answer to a missing page the site's own 404 page.
function hugo_write_ddev_config() {
  local project_path="$1";
  mkdir -p "${project_path}/.ddev/web-build" "${project_path}/.ddev/nginx" || return 1 ;
  cat > "${project_path}/.ddev/config.hugo.yaml" <<YAMLEOF
# Hugo in this project. Written by the Hugo builder of the workspace; build again rather than editing by hand. The
# site is ../site, its build ../site/public, which the web server serves at the project's address; the generator
# (${HUGO_RELEASE}, extended) is in the web image.
web_environment:
  - HUGO_RELEASE=${HUGO_RELEASE}
YAMLEOF
  cat > "${project_path}/.ddev/web-build/Dockerfile.hugo" <<DOCKEREOF
# The generator ${HUGO_RELEASE} (extended) in the web image, its download checked against the release's digest.
# Written by the Hugo builder of the workspace.
RUN curl -fsSL -o /tmp/hugo.tar.gz "${HUGO_DOWNLOAD}" \\
    && echo "${HUGO_SHA256}  /tmp/hugo.tar.gz" | sha256sum -c - \\
    && tar -xzf /tmp/hugo.tar.gz -C /usr/local/bin hugo && rm /tmp/hugo.tar.gz && hugo version
DOCKEREOF
  cat > "${project_path}/.ddev/nginx/hugo-404.conf" <<'NGINXEOF'
# The site's own 404 page, with the status a missing page has. Written by the Hugo builder of the workspace.
error_page 404 /404.html;
NGINXEOF
}

# The generator in the container, in the folder of the site.
function hugo_cli() {
  ddev exec -d "${HUGO_SITE}" "hugo $*" ;
}

# The release of the generator in the web image.
function hugo_version() {
  ddev exec "hugo version" 2>/dev/null | tr -d '\r' | awk '{print $2}' | sed 's/[-+].*//' ;
}

# The theme at the commit this plugin pins, in the site's themes/ (a site of its own keeps its theme).
function hugo_theme() {
  [ -d site/themes/ananke ] && return 0 ;
  ddev exec -d "${HUGO_SITE}" "git -c advice.detachedHead=false clone -q --depth 1 --branch ${HUGO_THEME_TAG} ${HUGO_THEME_REPO} themes/ananke" \
    || { echo "The theme could not be fetched from ${HUGO_THEME_REPO}." ; return 1 ; } ;
  if [ "$(ddev exec -d "${HUGO_SITE}/themes/ananke" 'git rev-parse HEAD' 2>/dev/null | tr -d '\r')" != "${HUGO_THEME_COMMIT}" ] ; then
    rm -rf site/themes/ananke ;
    echo "The theme's ${HUGO_THEME_TAG} is not the commit this plugin pins: it was removed." ;
    return 1 ;
  fi
}

# The sample content (the step pack's test site), each file where it goes in the site.
function hugo_sample() {
  local from="${WORKSPACE_SCRIPTS}/plugins/hugo" entry file into ;
  for entry in ${HUGO_SAMPLE} ; do
    file="${entry%%:*}" ; into="${entry#*:}" ;
    [ -f "${from}/${file}" ] || { echo "${file} is not in ${from}: install the plugin (plugins.sh --install hugo)." ; return 1 ; } ;
    mkdir -p "site/${into}" && cp "${from}/${file}" "site/${into}/${file}" || return 1 ;
  done
}

# Build the site for the project's address (its links, aliases, feed and sitemap name it); the web server serves the
# new build at once.
function hugo_production_build() {
  local base_url="https://${PROJECT_NAME}.ddev.site/" ;
  echo "Building the site for ${base_url} (hugo --minify)." ;
  hugo_cli "--minify --baseURL ${base_url} --cleanDestinationDir" || { echo "The build of the site failed." ; return 1 ; } ;
  [ -f site/public/index.html ] || { echo "The build wrote no site/public/index.html." ; return 1 ; } ;
}

# Build a Hugo site from nothing: the container, the site (hugo new site), the theme; with --sample-content the step
# pack's test site in it; with --install the site built and served.
function hugo_build() {
  trim_project_name ;
  local base_url="https://${PROJECT_NAME}.ddev.site" ;
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}" ;

  if [ ${#PROJECT_NAME} -gt 40 ] || ! [[ "${PROJECT_NAME}" =~ ^[a-z0-9][a-z0-9-]*$ ]] ; then
    echo "The project name ${PROJECT_NAME} must be small letters, digits and dashes (its address and its containers take it). Nothing was changed." ;
    exit 1 ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name} || exit 1 ;

  drop_database ;
  rm -rf "${PROJECT_NAME}" ;
  mkdir -p "${PROJECT_NAME}" ;
  cd "${project_path}" || exit 1 ;

  # The container's web server and no database: the site is files, built and served.
  ddev config --project-type=php --webserver-type=nginx-fpm --docroot=site/public --project-name=${PROJECT_NAME} \
    --omit-containers=db --nodejs-version=$(ddev_nodejs_version) < /dev/null || exit 1 ;
  hugo_write_ddev_config "${project_path}" || exit 1 ;
  mkdir -p site/public ;
  ddev_up start -y < /dev/null || exit 1 ;

  echo "Making the site with the generator ${HUGO_RELEASE} (hugo new site), with the theme ${HUGO_THEME_TAG}." ;
  ddev exec -d /var/www/html "hugo new site site --force" > /dev/null || { echo "The generator could not make the site." ; exit 1 ; } ;
  hugo_theme || exit 1 ;
  grep -q '^theme' site/hugo.toml 2>/dev/null || printf "theme = 'ananke'\n" >> site/hugo.toml ;

  if [ "${SAMPLE_CONTENT}" == 'yes' ] ; then
    echo "Adding the sample content: seven posts (a draft and a future one among them), tags and categories, English and French, an old address, a figure and highlighted code." ;
    hugo_sample || exit 1 ;
  fi
  [ "${ADD_USERS}" == 'yes' ] && echo "--add-users: a generated site is static and has no accounts; nothing is added." ;

  if [ "${INSTALL}" == 'yes' ] ; then
    hugo_production_build || exit 1 ;
    echo "${doc_name} ${PROJECT_NAME} has been built and is served: the generator $(hugo_version).";
    echo "Go to ${base_url}";
  else
    echo "${doc_name} ${PROJECT_NAME} is ready to build: the generator $(hugo_version).";
    echo "Build it with: bash cmd-tools-hugo-cli.sh ${PROJECT_NAME} --build   (or build with --install)";
  fi

  if [ "${LAUNCH}" == 'yes' ] ; then
    ddev launch ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name};
}

# A static site has no accounts: there is nothing to add, and nothing to remove.
function add_hugo_users() {
  echo "A generated site is static: it has no accounts, so there are none to add." ;
}

function cancel_hugo_users() {
  echo "A generated site is static: it has no accounts, so there are none to remove." ;
}

# What cmd-tools-hugo-cli.sh does: the first of --run, --build, --sample-content that was asked for; with none of them,
# what the site is.
function hugo_cli_tool() {
  trim_project_name ;
  hugo_enter_project || exit 1 ;

  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ddev start -y < /dev/null || exit 1 ;
  fi

  if [ ! "${RUN}" == '_none_' ] ; then
    # A command of the generator and its arguments (version, list drafts, config …), with its input closed.
    if ! [[ "${RUN}" =~ ^[a-z][a-z0-9-]*([[:space:]]+[A-Za-z0-9=._/:@-]+)*$ ]] ; then
      echo "--run takes a command of the generator and its arguments, like \"version\" or \"list drafts\"." ;
      exit 1 ;
    fi
    hugo_cli ${RUN} < /dev/null ;
    exit $? ;
  fi

  if [ "${SAMPLE_CONTENT}" == 'yes' ] ; then
    hugo_sample || exit 1 ;
    hugo_production_build || exit 1 ;
    echo "The sample content is in the site, built and served at https://${PROJECT_NAME}.ddev.site" ;
  elif [ "${BUILD}" == 'yes' ] ; then
    hugo_production_build || exit 1 ;
    echo "The generator $(hugo_version): the new build is served at https://${PROJECT_NAME}.ddev.site" ;
  else
    echo "${doc_name}/${PROJECT_NAME}: the generator $(hugo_version) at https://${PROJECT_NAME}.ddev.site" ;
    if [ -f site/public/index.html ] ; then
      echo "Build: site/public, $(find site/public -name '*.html' | wc -l) pages, built $(date -r site/public/index.html '+%Y-%m-%d %H:%M')" ;
    else
      echo "Build: none yet; build it with --build" ;
    fi
    echo "Accounts: none (a static site)" ;
  fi
  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The step pack in the testing stack of a Hugo project. The core's testing_configure calls this in the project folder
# once webship-js is scaffolded and before the dependencies are installed; for a project that is not Hugo it changes
# nothing.
#
# It adds the pack to package.json, lists its step definitions in cucumber.js after webship-js's own, gives cucumber.js
# the tags that keep the pack's assertions that must fail out of a normal run, and writes a first feature when the
# project has none of its own. There is no users registry: the site has no accounts. Every part is skipped when it is
# already there, so a second run adds what the first missed and never resets a suite.
function testing_configure_hugo() {
  local project_path="$1";
  hugo_is_project "${project_path}" || return 0 ;
  if [ ! -f "${project_path}/cucumber.js" ] || [ ! -f "${project_path}/package.json" ] ; then
    echo "  Hugo: cucumber.js is not here yet — run the testing setup again once webship-js is scaffolded." ;
    return 1 ;
  fi

  echo "Adding the Hugo step pack (${HUGO_STEPS_PACKAGE} ${HUGO_STEPS_VERSION}).";

  python3 - "${project_path}" "${HUGO_STEPS_PACKAGE}" "${HUGO_STEPS_VERSION}" <<'PYEOF' || return 1
import json, re, sys

project, pack, version = sys.argv[1:4]

pkg_file = project + '/package.json'
pkg = json.load(open(pkg_file))
if pack not in pkg.get('dependencies', {}) and pack not in pkg.get('devDependencies', {}):
    pkg.setdefault('devDependencies', {})[pack] = version
    open(pkg_file, 'w').write(json.dumps(pkg, indent=2) + '\n')
    print('  package.json: %s %s' % (pack, version))

cucumber_file = project + '/cucumber.js'
src = open(cucumber_file).read()
before = src

if ('node_modules/%s/' % pack) not in src:
    line = "'node_modules/%s/tests/step-definitions/**/*.js'," % pack
    core = re.search(r"^([ \t]*)'node_modules/webship-js/tests/step-definitions/[^']*',.*$", src, re.M)
    opening = re.search(r"^([ \t]*)require:[ \t]*\[[ \t]*$", src, re.M)
    if core:
        src = src[:core.end()] + '\n' + core.group(1) + line + src[core.end():]
    elif opening:
        src = src[:opening.end()] + '\n' + opening.group(1) + '  ' + line + src[opening.end():]
    else:
        sys.exit("  cucumber.js has no require list this can add to. Add this line to it:\n    " + line)
    print('  cucumber.js: the step definitions of %s' % pack)

if not re.search(r"^[ \t]*tags:", src, re.M):
    default = re.search(r"^([ \t]*)default:[ \t]*\{[ \t]*$", src, re.M)
    if default:
        pad = default.group(1) + '  '
        src = src[:default.end()] + '\n' + pad + "// The pack's assertions that must fail are no part of a normal run.\n" + pad + "tags: process.env.CUCUMBER_TAGS || 'not @wip and not @must-fail'," + src[default.end():]
        print('  cucumber.js: the tags that keep the assertions that must fail out of a normal run')

if src != before:
    open(cucumber_file, 'w').write(src)
PYEOF

  local feature="${WORKSPACE_SCRIPTS}/plugins/hugo/site.feature" ;
  if [ -f "${feature}" ] && [ ! -f "${project_path}/tests/features/site.feature" ] ; then
    mkdir -p "${project_path}/tests/features" && cp "${feature}" "${project_path}/tests/features/site.feature" \
      && echo "  tests/features/site.feature: a first feature for the site" ;
  fi

  if [ ! -f "${project_path}/site/public/index.html" ] ; then
    echo "  the site has no build yet: build it (cmd-tools-hugo-cli.sh ${PROJECT_NAME} --build) before the suite runs" ;
  fi
}
