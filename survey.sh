#!/bin/bash

# use the data folder next to the script even if you run it from another folder
cd "$(dirname "$0")" || exit 1

# these three commands all need the cleaned file
case "$1" in
 list|find|export)
   if [ ! -s data/cleaned.tsv ]; then
     echo "run ./survey.sh sync and ./survey.sh clean first" >&2
     exit 1
   fi
   ;;
esac