# AGENTS.md

Guidelines for AI agents working on `lines`.

## Project Overview

`lines` is a fast CLI code counter written in [Carrot](https://github.com/RicardoMilos7/carrot).

- `src/main.ct` — CLI argument parsing (`Cli`), directory traversal (`collect_files`, symlink following, `--max-depth`, `--exclude`), file filters (`--lang`, `--include-ext`, `--exclude-ext`), binary filtering (`has_nul`), and the `main` orchestration.
- `src/report.ct` — Per-language summaries (`summarize`), sorting (`sort_rows`), `--top`, percentages and sizes, and every output format (`render`: table, json, csv, markdown, compact).
- `src/lang.ct` — Language specifications (`LangSpec`) and detection by filename, extension, and shebang (`detect_language_from_path`, `detect_by_shebang`, `detect_language`).
- `src/counter.ct` — Line classification (`count_lines`): total lines, code, comments (single-line, block, and nested block comments), and blanks.
- `src/ignore.ct` — Gitignore-style rules (`.gitignore`, `.ignore`, `.linesignore`, git's global excludes) and glob matching.
- `tests/e2e.ps1` — End-to-end tests that run a release build of `lines` as a child process (exit codes, flags, binary-file skipping, symlinks).

Carrot notes: string literals treat `{` and `}` as interpolation, so write `{{` and `}}` for literal braces. Carrot 0.6.0 leaks map keys discarded by `for (_, v) in map.into_iter()`; iterate with `.iter()` instead (see [carrot#1286](https://github.com/RicardoMilos7/carrot/issues/1286)). `VERSION` in `src/main.ct` must match `carrot.toml` by hand.

## Commands

```sh
# Type-check and borrow-check
carrot check

# Run unit tests
carrot test

# Run benchmarks (the `bench` blocks in src/counter.ct and src/lang.ct)
carrot bench .

# Run end-to-end tests against the release build (run `carrot build --release` first; needs pwsh 7+)
pwsh -File tests/e2e.ps1 -Binary ./lines

# Build release binary (outputs ./lines)
carrot build --release

# Run on a directory
./lines .
./lines ~/Projects/some-repo -f

# Profile with perf
perf stat ./lines ~/Projects
perf record -F 9999 -o /tmp/lines_perf.data -- ./lines ~/Projects
perf report -i /tmp/lines_perf.data --stdio -n --percent-limit 1
```

## Reporting Carrot Compiler & Stdlib Issues

If while developing, testing, or profiling `lines` you encounter a bug, panic, miscompilation, missing/broken standard library behavior, or compiler/stdlib issue in **Carrot** or **`std`** (for example, `std.text` panics, `read_to_string` UTF-8 handling, or compiler diagnostics):

1. Reproduce it with a minimal test case.
2. Open an issue in the upstream Carrot GitHub repository:
   ```sh
   gh issue create -R RicardoMilos7/carrot --title "<concise summary>" --body "<minimal repro, expected vs actual, carrot --version>"
   ```
3. Document any temporary workaround in `lines` with a comment referencing the upstream issue URL.

## Coding Conventions

- Keep `carrot check` and `carrot test` passing before committing.
- Never pass unvalidated bytes to `str` methods (`trim`, `get`, `find`, `lines`) without ensuring valid UTF-8 and no NUL bytes.
- Add unit tests in the relevant `src/*.ct` file for every bug fix or new language/feature.
- Add an end-to-end case to `tests/e2e.ps1` for every user-visible CLI change (flags, exit codes, output).
- Carrot test bodies do not see custom environment variables and run in a temp working directory, so `carrot test` cannot reach the built binary; that is why the end-to-end cases live in `tests/e2e.ps1`.
- Symlink cases are skipped on Windows until [carrot#1289](https://github.com/RicardoMilos7/carrot/issues/1289) (`fs.canonicalize`/`metadata` do not resolve symlinks there) is fixed; remove the skip in `tests/e2e.ps1` then.
