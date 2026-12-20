#!/usr/bin/env bash
# Used to format JavaScript files in CotEditor

# Config search order:
#   1. ESLINT_CONFIG env var (explicit user override)
#   2. eslint.config.mjs in ~/Projects (found by searching two levels deep)
# If none found, show an error dialog and exit.
if [[ -n ${ESLINT_CONFIG:-} ]]; then
    config="$ESLINT_CONFIG"
else
    # find (not fd): CotEditor's minimal PATH only includes /usr/bin etc.
    config=$(find "$HOME/Projects" -maxdepth 2 -type f -name 'eslint.config.mjs' 2>/dev/null | head -1)
fi

if [[ -z $config ]]; then
    osascript -e '
    tell application "CotEditor"
        display alert "ESLint config not found" message "Clone the CotEditor Scripts repo into ~/Projects and run npm install, or set ESLINT_CONFIG in your environment."
    end tell' >/dev/null
    exit 1
fi

eslint_output=$("@@eslint@@" --fix --config "$config" "$1" 2>&1)
eslint_exit=$?

if [[ $eslint_exit -ne 0 ]]; then
    printf "ESLint error (exit %s):\n" "$eslint_exit" >&2
    printf "%s\n" "$eslint_output" >&2
    osascript -e '
    tell application "CotEditor"
        display alert "ESLint failed" message "See Console for details"
    end tell' >/dev/null
    exit 0
fi

"@@prettier@@" --write "$1"
