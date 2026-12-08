# lines

A fast command-line code counter across programming languages (including [Burdin](https://github.com/RicardoMilos7/burdin)), written in Burdin.

## Features

- Counts files, total lines, code lines, comment lines, and blank lines per language
- Supports single-line comments, block comments, and nested block comments (e.g. Burdin, Rust)
- Tracks strings that span lines: Rust raw strings (`r#"..."#`), multi-line string literals (JS/TS/Go template and raw strings, Python `'''`, Kotlin/Scala/Swift `"""`), and strings continued with a trailing backslash
- Counts doc comments (`///`, `//!`, `/** */`, Python docstrings) and shows them in their own column with `--docs`
- Detects languages by filename, file extension, and shebang (`#!`)
- Respects `.gitignore`, `.ignore`, and `.linesignore` rules in every directory it walks. Inside a git repository it also applies the rules of the enclosing directories, `.git/info/exclude`, and the global ignore file (`core.excludesFile`, or git's default `~/.config/git/ignore`)
- Safely skips binary files (any file containing a NUL byte) and common ignored/build directories (`.git`, `target`, `node_modules`, etc.)

## Installation

### Prebuilt Binary (Linux & macOS)

```sh
curl -fsSL https://raw.githubusercontent.com/RicardoMilos7/lines/main/install.sh | sh
```

### Prebuilt Binary (Windows PowerShell)

```powershell
irm https://raw.githubusercontent.com/RicardoMilos7/lines/main/install.ps1 | iex
```

### From Source

Requires the [Burdin](https://github.com/RicardoMilos7/burdin) toolchain:

```sh
git clone https://github.com/RicardoMilos7/lines.git
cd lines
```

Or install straight from GitHub with the Burdin toolchain, without cloning (builds in release mode into `$BURDIN_HOME/bin` and adds it to your `PATH`):

```sh
burdin install --git https://github.com/RicardoMilos7/lines.git
```

To install from a local checkout instead:

```sh
burdin install --path .
```

Or build the binary and copy it yourself:

```sh
burdin build --release
install -m 755 ./lines ~/.local/bin/lines
```

### Development Workflow

Before committing, check and test the code, then install and publish the change:

```sh
burdin check
burdin test
burdin install --path . --force   # reinstall the local build
git add -A
git commit -m "Describe the change"
git push
```

## Usage

```sh
lines [PATH] [OPTIONS]
```

### Options

Output:

- `-f`, `--files`: Show the files of each language, in an aligned table under the language's section
- `--docs`: Show doc comments in a separate column (they are still counted as comments)
- `--format <table|json|csv|markdown|compact>`: Choose the output format (default `table`). `--json`, `--csv` and `--md` are shorthands; give only one format
- `-s`, `--sort <code|lines|comments|blanks|files|name>`: Sort by this column (default `code`). Ties go to lines, then name
- `-r`, `--reverse`: Reverse the sort order
- `--top <N>`: Show only the top N languages (with `-f`, also the top N files per language). The total still covers everything
- `--no-total`: Hide the total row
- `-q`, `--quiet`: Print only the rows (no header, rules or total)
- `--percent`: Show each language's share of the total code lines
- `--bytes`, `--size`: Show the total size of each language's files
- `--no-color`: Turn off colors. The table is colored only when stdout is a terminal and `NO_COLOR` is not set

Selecting files:

- `-a`, `--all`, `--hidden`: Include ignored files and directories (`.gitignore` / `.ignore` / `.linesignore` rules, plus `target`, `.git`, `node_modules`, etc.)
- `PATH...`: Count several paths at once; files reached twice are counted once
- `--stdin`: Also read paths from stdin, one per line (e.g. `git ls-files | lines --stdin`)
- `-l`, `--lang <LIST>`: Count only these languages, case-insensitive, comma-separated or repeated (e.g. `--lang rust,burdin`)
- `-e`, `--exclude <PATTERN>`: Skip files and directories matching a gitignore-style pattern, relative to each target (repeatable)
- `--include-ext <LIST>` / `--exclude-ext <LIST>`: Keep or skip files with these extensions (e.g. `--include-ext rs,py`)
- `--max-depth <N>`: List at most N directory levels below each target (the target's own files are level 1)
- `-L`, `--follow`: Follow symbolic links. Each directory and file is counted once, so cycles are safe

Other:

- `-V`, `--version`: Print the version
- `-h`, `--help`: Print the help message

Exit status is `1` if a path does not exist (the rest is still counted), and `2` for invalid options.

### Output formats

- `table` (default): aligned columns with rules, colored in a terminal
- `json`: `{"languages": [...], "total": {...}}`, with a `file_list` per language when `-f` is set
- `csv`: one row per language (with `-f`, a `kind` column adds `language`, `file` and `total` rows)
- `markdown`: a Markdown table (with `-f`, a file table under each language heading)
- `compact`: one `key=value` line per language (with `-f`, indented file lines)

### Examples

```sh
# Count lines in the current directory
lines

# Count lines in a specific project with per-file breakdown
lines ~/Projects/my-app -f

# Machine-readable summary of two directories, largest languages first
lines src tests --json --top 5

# Rust and Burdin only, skipping generated code, as a Markdown table with percentages
lines . --lang rust,burdin --exclude 'generated/**' --md --percent

# Only the files git tracks
git ls-files | lines --stdin --csv
```

## License

This project is licensed under the [MIT License](LICENSE).
