# lines

A fast command-line code counter across programming languages (including [Burdin](https://github.com/RicardoMilos7/burdin)), written in Burdin.

## Features

- Counts files, total lines, code lines, comment lines, and blank lines per language
- Supports single-line comments, block comments, and nested block comments (e.g. Burdin, Rust)
- Detects languages by filename, file extension, and shebang (`#!`)
- Safely skips binary, non-UTF-8, and common ignored/build directories (`.git`, `target`, `node_modules`, etc.)

## Installation

### Prebuilt Binary (Linux & macOS)

```sh
curl -fsSL https://raw.githubusercontent.com/RicardoMilos7/lines/main/install.sh | sh
```

> **Note:** While this repository is private, pass a GitHub token to download releases (`GITHUB_TOKEN=... curl ...` or `gh release download -R RicardoMilos7/lines`).

### Prebuilt Binary (Windows PowerShell)

```powershell
irm https://raw.githubusercontent.com/RicardoMilos7/lines/main/install.ps1 | iex
```

### From Source

Requires the [Burdin](https://github.com/RicardoMilos7/burdin) toolchain:

```sh
git clone https://github.com/RicardoMilos7/lines.git
cd lines
burdin build --release
install -m 755 ./lines ~/.local/bin/lines
```

## Usage

```sh
lines [PATH] [OPTIONS]
```

### Options

- `-f`, `--files`: Show per-file line counts
- `-a`, `--all`, `--hidden`: Include ignored/hidden directories (`target`, `.git`, `node_modules`, etc.)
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
