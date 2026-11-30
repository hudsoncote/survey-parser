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

```bash
git clone https://github.com/hudsoncote/survey-parser
cd survey-parser
chmod +x survey.sh
```

## Usage

```
./survey.sh set-url "Sheet URL"                           # saves the Google Sheet URL
./survey.sh sync                                          # downloads the Sheet as a TSV
./survey.sh clean                                         # formats messy data nicely
./survey.sh list                                          # lists all data in a table
./survey.sh find --camp "Camp C" --year 2015              # searches data by certain tags
./survey.sh export                                        # exports data as a JSON
```

## Demo

Run these commands with the fake demo sheet:

```bash
./survey.sh set-url "https://docs.google.com/spreadsheets/d/1bxEPCMjzX4n6OIU3PZ9S_ujLcZ6MI84uvVc4mwIzRic/edit?gid=159651172"
./survey.sh sync
./survey.sh clean
./survey.sh list
./survey.sh find --camp "Camp C" --year 2015
./survey.sh export
./survey.sh export --private
```

This demo downloads the fake Google Sheet as a TSV file and runs through all the commands. The "find" commands prints the TSV header and responses that include both "Camp C" and the year 2015.

`find` filters are `--name`, `--camp`, `--school`, `--year`, `--start-year`, and `--end-year`.

The sheet must be set to "Anyone with the link can view." Use the column order of the demo sheet. Make sure to run `sync` and `clean` again after the sheet changes, or reset it entirely with `set-url`. The `--private` flag removes the contact field from the JSON export only.

## Roadmap

Scheduled features:

- [x] "--private" export that hides contact info
- [ ] CSV export
- [ ] Website for sharing the directory

## Demo

Video walkthrough in progress.

## Author

Hudson Cote, github.com/hudsoncote
