# lines

A fast command-line code counter across programming languages (including [Burdin](https://github.com/RicardoMilos7/burdin)), written in Burdin.

## Features

- Counts files, total lines, code lines, comment lines, and blank lines per language
- Supports single-line comments, block comments, and nested block comments (e.g. Burdin, Rust)
- Detects languages by filename, file extension, and shebang (`#!`)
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
