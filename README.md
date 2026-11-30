# Survey Parser

A Bash command-line tool that downloads Google Form responses and lets you search, list, and export them.

(For the sake of privacy, all info in this project repository is anonymized as a general "Survey Parser" rather than my intended "(Redacted) Alumni Archive" name to hide personal details.)

## The Problem

Though I was born in the U.S., my childhood was spent overseas as an expat, where I attended an international school for roughly 10 years. Now that I've grown up, all of my old friends have scattered, living their own lives spread throughout many different countries across the world. I wish I had an easy way to collect and browse everyone's information, such as where and when they lived there, favorite memories, notable experiences, how to reach them again, etc.

## How It Works

This tool pulls responses from a Google Sheet (connected to a Google Form), formats the information nicely, and saves it in a local TSV file. You can then browse and search that file with simple commands, find certain people or categories, and export everything as a JSON.

For my personal use, I sent a Google Form to all of my old friends with questions and short-answer responses to gather their input. This project is an easy way for me to parse through the data and export it if I eventually decide to host everything on a website for us to share.

![System diagram](docs/system-diagram.png)

## Tech Stack

- **Language:** Bash
- **External tools:** curl, awk, jq
- **Data:** Google Form connected to a Google Sheet, stored as a TSV

## Setup

This project uses Git, Bash, `curl`, `awk`, and `jq`. If `jq` is missing, run `brew install jq` on macOS with Homebrew or `sudo apt install jq` on Debian or Ubuntu.

```bash
git clone https://github.com/hudsoncote/survey-parser
cd survey-parser
chmod +x survey.sh
```

## Usage

| Command | What it does |
| --- | --- |
| `./survey.sh set-url "Sheet URL"` | Saves the Google Sheets link. |
| `./survey.sh sync` | Downloads the sheet as a TSV file. |
| `./survey.sh clean` | Renames the columns and blanks out years that aren’t four digits. |
| `./survey.sh list` | Prints the cleaned TSV. |
| `./survey.sh find --camp "Camp C" --year 2015` | Prints responses that match both filters. |
| `./survey.sh export` | Prints the cleaned responses as JSON. |
| `./survey.sh export --private` | Prints JSON with the contact field removed. |

## Example Run

Run these commands with the fake demo sheet:

```bash
./survey.sh set-url "https://docs.google.com/spreadsheets/d/1bxEPCMjzX4n6OIU3PZ9S_ujLcZ6MI84uvVc4mwIzRic/edit?gid=159651172"
./survey.sh sync
./survey.sh clean
./survey.sh list
./survey.sh find --camp "Camp C" --year 2015
./survey.sh export
./survey.sh export --private
./survey.sh export > responses.json
```

`sync` downloads the sheet to `data/raw.tsv`. `clean` cleans the data and creates `data/cleaned.tsv`. The demo’s `list` command prints the responses as displayed in the Google Sheet. The `find` command prints the TSV header and Camp C responses whose years included 2015.

`find` filters are `--name`, `--camp`, `--school`, `--year`, `--start-year`, and `--end-year`.

`export` prints JSON in the terminal. Adding `> responses.json` as in `export > responses.json` saves that output to a file in the project folder, if needed. Replace "responses" with another file name if preferred.

The sheet must be set to "Anyone with the link can view." Use the same column order as in the demo sheet. Make sure to run `sync` and `clean` again after the sheet changes to ensure that the data is updated, or set a new sheet entirely with `set-url`. The `--private` flag removes the contact field from the JSON export only.

## Roadmap

- [x] Save the sheet link and download responses as TSV
- [x] Clean and list responses
- [x] Search by name, camp, school, or year
- [x] Export responses as JSON

Scheduled features:

- [x] `--private` export that hides contact info
- [ ] CSV export
- [ ] Website for sharing the directory

## Demo

https://www.youtube.com/watch?v=1zI-MZS6jlo

## Author

Hudson Cote, github.com/hudsoncote
