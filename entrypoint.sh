#!/bin/sh
# Activate a Pro licence when one is supplied, then hand the process over to
# the Hugin binary. Without HUGIN_LICENSE the server starts in Community mode
# and answers initialize with an empty tools/list, which is the documented
# behaviour rather than a failure.
set -eu

if [ -n "${HUGIN_LICENSE:-}" ]; then
    if ! hugin account set "${HUGIN_LICENSE}" >/dev/null 2>&1; then
        echo "entrypoint: could not activate HUGIN_LICENSE; continuing in Community mode" >&2
    fi
fi

exec hugin "$@"
