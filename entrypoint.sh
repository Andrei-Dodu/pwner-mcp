#!/bin/sh
# Activate a Pro licence when one is supplied, then hand the process over to
# the PWNER binary. Without PWNER_LICENSE the server starts in Community mode
# and answers initialize with an empty tools/list, which is the documented
# behaviour rather than a failure.
set -eu

if [ -n "${PWNER_LICENSE:-}" ]; then
    if ! pwner account set "${PWNER_LICENSE}" >/dev/null 2>&1; then
        echo "entrypoint: could not activate PWNER_LICENSE; continuing in Community mode" >&2
    fi
fi

exec pwner "$@"
