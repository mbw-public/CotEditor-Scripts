#!/usr/bin/env bash
# Used to format JavaScript files in CotEditor

# Config search order:
#   1. ESLINT_CONFIG env var (explicit override; apps launched from the
#      Finder or Dock only see it if set with `launchctl setenv`)
#   2. This repo's eslint.config.mjs, filled in by installScripts when the
#      repo's npm dependencies are installed
#   3. eslint.config.mjs in ~/Projects (found by searching two levels deep)
# If none found, show an error dialog and exit.
repo_config="@@repo_eslint_config@@"
if [[ -n ${ESLINT_CONFIG:-} ]]; then
    config="$ESLINT_CONFIG"
elif [[ -n $repo_config && -f $repo_config ]]; then
    config="$repo_config"
else
    # find (not fd): CotEditor's minimal PATH only includes /usr/bin etc.
    config=$(find "$HOME/Projects" -maxdepth 2 -type f -name 'eslint.config.mjs' 2>/dev/null | head -1)
fi

if [[ -z $config ]]; then
    osascript -e '
    tell application "CotEditor"
        display alert "ESLint config not found" message "Run npm install in the CotEditor Scripts repo, then run ./installScripts again. See the README for other options."
    end tell' >/dev/null
    exit 1
fi

# ESLint ignores files outside its current directory ("outside of base
# path"), so run it from the file's own directory
cd "$(dirname "$1")" || exit 1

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
