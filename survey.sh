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
        mkdir -p data || exit 1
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

    clean)
        if [ ! -s data/raw.tsv ]; then
            echo "run ./survey.sh sync first" >&2
            exit 1
        fi

        # keep tabs between columns even when awk changes a year
        awk -F '\t' '
            BEGIN { OFS = "\t" }

            # replace the long form questions with short names for json keys
            NR == 1 {
                print "timestamp", "name", "camp", "school", "start_year", "end_year",
                    "school_memories", "outside_memories", "favorite_location", "other", "contact"
                next
            }

            # remove the extra carriage return google sometimes puts at the end of a line
            { sub(/\r$/, "") }

            # skip blank rows and clear years that arent four digits
            NF {
                if ($5 !~ /^[0-9][0-9][0-9][0-9]$/) $5 = ""
                if ($6 !~ /^[0-9][0-9][0-9][0-9]$/) $6 = ""
                print
            }
        ' data/raw.tsv > data/cleaned.tsv || exit 1
        echo "success, saved data/cleaned.tsv"
        ;;

    list)
        cat data/cleaned.tsv
        ;;

    find)
        # drop "find" so the first filter is now $1
        shift
        if [ "$#" -eq 0 ]; then
            echo "usage: ./survey.sh find FILTER VALUE ..." >&2
            exit 1
        fi

        # each filter takes two arguments, like --camp "Camp A"
        name= camp= school= year= start= end=
        while [ "$#" -gt 0 ]; do
            if [[ -z $2 || $2 == --* ]]; then
                echo "missing value for $1" >&2
                exit 1
            fi
            case "$1" in
                --name) name="$2" ;;
                --camp|--campus) camp="$2" ;;
                --school) school="$2" ;;
                --year) year="$2" ;;
                --start-year) start="$2" ;;
                --end-year) end="$2" ;;
                *) echo "unknown filter: $1" >&2; exit 1 ;;
            esac

            # move past the flag and its value to get to the next pair
            shift 2 || exit 1
        done

        # -v passes the filter values from bash into awk
        awk -F '\t' -v name="$name" -v camp="$camp" -v school="$school" \
            -v year="$year" -v start="$start" -v end="$end" '

            NR == 1 ||
            ((name == "" || tolower($2) == tolower(name)) &&
             (camp == "" || tolower($3) == tolower(camp)) &&
             (school == "" || tolower($4) == tolower(school)) &&
             (start == "" || $5 == start) &&
             (end == "" || $6 == end) &&
             (year == "" || ($5 != "" && $6 != "" && $5 <= year && year <= $6)))
        ' data/cleaned.tsv
        ;;

    export)
        if [[ -n $2 && $2 != --private ]]; then
            echo "usage: ./survey.sh export [--private]" >&2
            exit 1
        fi

        # pair each column name with its answer to make one json object per row
        jq -Rn --arg option "$2" '
            (input | split("\t")) as $headers |
            [inputs | [$headers, split("\t")] | transpose |
                map({key: .[0], value: (.[1] // "")}) | from_entries |
                # remove contact from the json object when private export was requested
                if $option == "--private" then del(.contact) else . end]
        ' < data/cleaned.tsv
        ;;

    *)
        echo "usage: ./survey.sh set-url URL | sync | clean | list | find FILTER VALUE ... | export [--private]"
        echo "filters: --name, --camp, --school, --year, --start-year, --end-year"
        ;;
esac
