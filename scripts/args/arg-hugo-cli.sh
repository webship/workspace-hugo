#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The name of the Hugo project in this folder.')
parser.add_argument('-r', '--run',
                    dest='RUN',
                    default="_none_",
                    help='Run a command of the generator in the folder of the site, in the web container. Example: --run "list drafts"')
parser.add_argument('-b', '--build',
                    action='store_true',
                    default=False,
                    help='Build the site again for the project\'s address; the web server serves the new build at once.')
parser.add_argument('-s', '--sample-content',
                    action='store_true',
                    default=False,
                    help='Put the step pack\'s test site in the site, and build it.')
ARGEOF
