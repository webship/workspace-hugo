#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The name of the project: its folder, its project in containers and its host name.')
parser.add_argument('-i', '--install',
                    action='store_true',
                    default=False,
                    help='Build the site for the project\'s address and serve the build. Without it the site is made and left to build.')
parser.add_argument('-s', '--sample-content',
                    action='store_true',
                    default=False,
                    help='Put the step pack\'s test site in the site: seven posts (a draft and a future one among them), tags and categories, English and French, an old address, a figure and highlighted code.')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='A generated site is static and has no accounts: nothing is added.')
parser.add_argument('-l', '--launch',
                    action='store_true',
                    default=False,
                    help='Open the site in a browser when it is ready.')
ARGEOF
