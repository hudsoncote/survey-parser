#!/bin/bash

# use the data folder next to the script, even if you run it from another folder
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

  sync)
    if [ ! -s data/sheet-url ]; then
      echo "run ./survey.sh set-url first" >&2
      exit 1
    fi
    url=$(cat data/sheet-url)

    # google needs the sheet id and the tab id to download the right tab
    id=${url#*/spreadsheets/d/}
    id=${id%%[/?#]*}

    # use the default tab if the link has no gid
    gid=0
    if [[ $url =~ [?\&#]gid=([0-9]+) ]]; then
      gid=${BASH_REMATCH[1]}
    fi

    # download the tsv directly so i don't need to manually export it from google sheets
    if ! curl -fLsS --max-time 30 "https://docs.google.com/spreadsheets/d/$id/export?format=tsv&gid=$gid" -o data/raw.tsv; then
      echo "sync failed, try checking your connection or the sheet's visibility settings" >&2
      exit 1
    fi
    echo "success, downloaded data/raw.tsv. run ./survey.sh clean next"
    ;;
esac