#!/usr/bin/env bash
# Used to prose-wrap markdown files to 70 characters

"@@prettier@@" --prose-wrap always \
    --print-width 70 --write "$1"
