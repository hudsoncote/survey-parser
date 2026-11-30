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

case "$1" in
 set-url)
   if [[ $2 != https://docs.google.com/spreadsheets/d/* ]]; then
     echo "error with the link. usage: ./survey.sh set-url GOOGLE_SHEETS_URL" >&2
     exit 1
   fi


   # save the link so sync can use it in a later run
   printf '%s\n' "$2" > data/sheet-url || exit 1
   echo "success, saved the sheet link"
   ;;
esac