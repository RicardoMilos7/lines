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

- `-f`, `--files`: Show per-file line counts
- `--docs`: Show doc comments in a separate column (they are still counted as comments)
- `-a`, `--all`, `--hidden`: Include ignored files and directories (`.gitignore` / `.ignore` / `.linesignore` rules, plus `target`, `.git`, `node_modules`, etc.)
- `-h`, `--help`: Print the help message

### Examples

```sh
# Count lines in the current directory
lines

# Count lines in a specific project with per-file breakdown
lines ~/Projects/my-app -f
```

## License

This project is licensed under the [MIT License](LICENSE).
