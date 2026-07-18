# aspect-cli coverage info reproduction

Minimal reproduction for an Aspect CLI bug where `aspect test --coverage` successfully runs Bazel coverage, then exits with an error while looking up Bazel info and does not copy the requested coverage report.

## Prerequisites

- [Bazelisk](https://github.com/bazelbuild/bazelisk) available as `bazel`
- [Aspect CLI](https://github.com/aspect-build/aspect-cli) available as `aspect`

The repository pins:

- Bazel `9.2.0` in `.bazelversion`
- Aspect CLI `2026.28.13` in `.aspect/version.axl`

## Control: Bazel coverage succeeds

```sh
bazel coverage --combined_report=lcov //:passing_test
test -f bazel-out/_coverage/_coverage_report.dat
```

The test passes, the command exits with status 0, and Bazel creates the combined LCOV report. The report is empty because this dependency-free test has no instrumented source files; that is expected and is not part of the bug.

## Reproduction: Aspect coverage fails

```sh
aspect test --coverage \
  --coverage-report=coverage-report.lcov \
  //:passing_test
```

The test itself passes, but Aspect exits with status 1 and does not create `coverage-report.lcov`.

## Underlying failure

This repository uses an isolated module extension, which requires the common Bazel flag in `.bazelrc`:

```text
common --experimental_isolated_extension_usages
```

The equivalent `bazel info` invocation without rc files reproduces the post-test failure:

```sh
bazel --ignore_all_rc_files info
```

It exits with status 2 because `MODULE.bazel` uses `use_extension(..., isolate = True)` without receiving `--experimental_isolated_extension_usages`:

```text
parameter 'isolate' is experimental and thus unavailable with the current flags.
```

Aspect's coverage path calls `ctx.bazel.info()` after coverage completes. That info invocation preserves startup flags but does not replay common command flags expanded from `.bazelrc`, so module resolution fails before Aspect can copy Bazel's combined report to `coverage-report.lcov`.
