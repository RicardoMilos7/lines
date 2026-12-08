# AGENTS.md

Guidelines for AI agents working on `lines`.

## Project Overview

`lines` is a fast CLI code counter written in [Burdin](https://github.com/RicardoMilos7/burdin).

- `src/main.bd` — CLI argument parsing (`Cli`), directory traversal (`collect_files`, symlink following, `--max-depth`, `--exclude`), file filters (`--lang`, `--include-ext`, `--exclude-ext`), binary filtering (`has_nul`), and the `main` orchestration.
- `src/report.bd` — Per-language summaries (`summarize`), sorting (`sort_rows`), `--top`, percentages and sizes, and every output format (`render`: table, json, csv, markdown, compact).
- `src/lang.bd` — Language specifications (`LangSpec`) and detection by filename, extension, and shebang (`detect_language_from_path`, `detect_by_shebang`, `detect_language`).
- `src/counter.bd` — Line classification (`count_lines`): total lines, code, comments (single-line, block, and nested block comments), and blanks.
- `src/ignore.bd` — Gitignore-style rules (`.gitignore`, `.ignore`, `.linesignore`, git's global excludes) and glob matching.

Burdin notes: string literals treat `{` and `}` as interpolation, so write `{{` and `}}` for literal braces. Burdin 0.6.0 leaks map keys discarded by `for (_, v) in map.into_iter()`; iterate with `.iter()` instead (see [burdin#1286](https://github.com/RicardoMilos7/burdin/issues/1286)). `VERSION` in `src/main.bd` must match `burdin.toml` by hand.

## Commands

```sh
# Type-check and borrow-check
burdin check

# Run unit tests
burdin test

# Build release binary (outputs ./lines)
burdin build --release

# Run on a directory
./lines .
./lines ~/Projects/some-repo -f

# Profile with perf
perf stat ./lines ~/Projects
perf record -F 9999 -o /tmp/lines_perf.data -- ./lines ~/Projects
perf report -i /tmp/lines_perf.data --stdio -n --percent-limit 1
```

## Reporting Burdin Compiler & Stdlib Issues

If while developing, testing, or profiling `lines` you encounter a bug, panic, miscompilation, missing/broken standard library behavior, or compiler/stdlib issue in **Burdin** or **`std`** (for example, `std.text` panics, `read_to_string` UTF-8 handling, or compiler diagnostics):

1. Reproduce it with a minimal test case.
2. Open an issue in the upstream Burdin GitHub repository:
   ```sh
   gh issue create -R RicardoMilos7/burdin --title "<concise summary>" --body "<minimal repro, expected vs actual, burdin --version>"
   ```
3. Document any temporary workaround in `lines` with a comment referencing the upstream issue URL.

## Coding Conventions

- Keep `burdin check` and `burdin test` passing before committing.
- Never pass unvalidated bytes to `str` methods (`trim`, `get`, `find`, `lines`) without ensuring valid UTF-8 and no NUL bytes.
- Add unit tests in the relevant `src/*.bd` file for every bug fix or new language/feature.
