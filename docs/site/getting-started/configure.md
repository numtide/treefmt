# Configure

`treefmt`'s behaviour can be influenced in one of three ways:

1. Process flags and arguments
2. Environment variables
3. A [TOML] based config file

There is an order of precedence between these mechanisms as listed above, with process flags having the highest
precedence and values in the configuration file having the lowest.

!!!note

    Some options can **only be configured as process flags**,
    others may support **process flags and environment variables**,
    and others still may support **all three mechanisms**.

## Config File

The `treefmt` configuration file is a mixture of global options and formatter sections.

Treefmt will look for its config in following places (files higher in the list override those lower down):

1. `treefmt.toml`
2. `.treefmt.toml`
3. `.config/treefmt.toml`

When executing `treefmt` within a subdirectory, `treefmt` will search upwards in the directory structure, looking for its config.

You can change this behaviour using the [config-file](#config-file_1) options

!!! tip

    When starting a new project you can generate an initial config file using `treefmt --init`

```nix title="treefmt.toml"
--8<-- "cmd/init/init.toml"
```

## Global Options

### `allow-missing-formatter`

Do not exit with error if a configured formatter is missing.

=== "Flag"

    ```console
    treefmt --allow-missing-formatter true
    ```

=== "Env"

    ```console
    TREEFMT_ALLOW_MISSING_FORMATTER=true treefmt
    ```

=== "Config"

    ```toml
    allow-missing-formatter = true
    ```

### `ci`

Runs treefmt in a CI mode, enabling [no-cache](#no-cache), [fail-on-change](#fail-on-change) and adjusting some other settings best suited to a
continuous integration environment.

=== "Flag"

    ```console
    treefmt --ci
    ```

=== "Env"

    ```console
    TREEFMT_CI=true treefmt
    ```

### `clear-cache`

Reset the evaluation cache. Use in case the cache is not precise enough.

=== "Flag"

    ```console
    treefmt -c
    treefmt --clear-cache
    ```

=== "Env"

    ```console
    TREEFMT_CLEAR_CACHE=true treefmt
    ```

### `config-file`

=== "Flag"

    ```console
    treefmt --config-file /tmp/treefmt.toml
    ```

=== "Env"

    ```console
    TREEFMT_CONFIG=/tmp/treefmt.toml treefmt
    ```

### `cpu-profile`

The file into which a [pprof](https://github.com/google/pprof) cpu profile will be written.

=== "Flag"

    ```console
    treefmt --cpu-profile ./cpu.pprof
    ```

=== "Env"

    ```console
    TREEFMT_CPU_PROFILE=./cpu.pprof treefmt
    ```

=== "Config"

    ```toml
    cpu-profile = "./cpu.pprof"
    ```

### `excludes`

An optional list of [glob patterns](#glob-patterns-format) used to exclude files from all formatters.

=== "Flag"

    ```console
    treefmt --excludes *.toml,*.php,README
    ```

=== "Env"

    ```console
    TREEFMT_EXCLUDES="*.toml,*.php,README" treefmt
    ```

=== "Config"

    ```toml
    excludes = ["*.toml", "*.php", "README"]
    ```

### `fail-on-change`

Exit with error if any changes were made during execution.

=== "Flag"

    ```console
    treefmt --fail-on-change true
    ```

=== "Env"

    ```console
    TREEFMT_FAIL_ON_CHANGE=true treefmt
    ```

=== "Config"

    ```toml
    fail-on-change = true
    ```

### `formatters`

A list of formatters to apply.
Defaults to all configured formatters.

=== "Flag"

    ```console
    treefmt -f go,toml,haskell
    treefmt --formatters go,toml,haskell
    ```

=== "Env"

    ```console
    TREEFMT_FORMATTERS=go,toml,haskell treefmt
    ```

=== "Config"

    ```toml
    formatters = ["go", "toml", "haskell"]

    [formatter.go]
    ...

    [formatter.toml]
    ...

    [formatter.haskell]
    ...

    [formatter.ruby]
    ...

    [formatter.shellcheck]
    ...
    ```

### `no-cache`

Ignore the evaluation cache entirely. Useful for CI.

=== "Flag"

    ```console
    treefmt --no-cache
    ```

=== "Env"

    ```console
    TREEFMT_NO_CACHE=true treefmt
    ```

### `on-unmatched`

Log paths that did not match any formatters at the specified log level.
Possible values are `<debug|info|warn|error|fatal>`.

!!! warning

    If you select `fatal`, the process will exit immediately with a non-zero exit.

=== "Flag"

    ```console
    treefmt -u debug
    treefmt --on-unmatched debug
    ```

=== "Env"

    ```console
    TREEFMT_ON_UNMATCHED=info treefmt
    ```

=== "Config"

    ```toml
    on-unmatched = "debug"
    ```

### `quiet`

Suppress all output except for errors.

=== "Flag"

    ```console
    treefmt --quiet
    ```

=== "Env"

    ```console
    TREEFMT_QUIET=true treefmt
    ```

### `stdin`

Format the context passed in via stdin.

!!! note
You must provide a single path argument, the value of which is used to match against the configured formatters.

=== "Flag"

    ```console
    cat ../test.go | treefmt --stdin foo.go
    ```

### `tree-root`

The root directory from which treefmt will start walking the filesystem.
Defaults to the directory containing the config file.

=== "Flag"

    ```console
    treefmt --tree-root /tmp/foo
    ```

=== "Env"

    ```console
    TREEFMT_TREE_ROOT=/tmp/foo treefmt
    ```

=== "Config"

    ```toml
    tree-root = "/tmp/foo"
    ```

### `tree-root-cmd`

Command to run to find the tree root.
It is parsed using [shlex](https://github.com/google/shlex/tree/master), to allow quoting arguments that contain whitespace.
If you wish to pass arguments containing quotes, you should use nested quotes e.g. `"'"` or `'"'`.

!!!note

    If [walk](#walk) is set to `git` and no tree root option has been defined, `tree-root-cmd` will be defaulted to
    `git rev-parse --show-toplevel`.

    If [walk](#walk) is set to `jujutsu` and no tree root option has been defined, `tree-root-cmd` will be defaulted to
    `jj workspace root`.

    if [walk](#walk) is set to `auto` (the default), `treefmt` will check if the [working directory](#working-dir) is
    inside a jujutsu worktree. If it is, `tree-root-cmd` will be defaulted as described above for `jujutsu`. If the
    [working directory](#working-dir) is inside a git worktree the `tree-root-cmd` will be defaulted as described above
    for `git`. Jujutsu is checked first so that colocated jujutsu / git repositories are treated as jujutsu repositories.

=== "Flag"

    ```console
    treefmt --tree-root-cmd "git rev-parse --show-toplevel"
    ```

=== "Env"

    ```console
    TREEFMT_TREE_ROOT_CMD="git rev-parse --show-toplevel" treefmt
    ```

=== "Config"

    ```toml
    tree-root-cmd = "git rev-parse --show-toplevel"
    ```

### `tree-root-file`

File to search for to find the tree root (if `tree-root` is not set)

=== "Flag"

    ```console
    treefmt --tree-root-file .git/config
    ```

=== "Env"

    ```console
    TREEFMT_TREE_ROOT_FILE=.git/config treefmt
    ```

=== "Config"

    ```toml
    tree-root-file = ".git/config"
    ```

### `verbose`

Set the verbosity level of logs:

- `0` => `warn`
- `1` => `info`
- `2` => `debug`

=== "Flag"

    The number of `v`'s passed matches the level set.

    ```console
    treefmt -vv
    ```

=== "Env"

    ```console
    TREEFMT_VERBOSE=1 treefmt
    ```

=== "Config"

    ```toml
    verbose = 2
    ```

### `walk`

The method used to traverse the files within the tree root.
Built-in values are `auto`, `git`, `jujutsu`, and `filesystem`.
You can also set this to the name of a configured [custom walker](#walker-options).

Paths containing newlines are unsupported.

=== "Flag"

    ```console
    treefmt --walk filesystem
    ```

=== "Env"

    ```console
    TREEFMT_WALK=filesystem treefmt
    ```

=== "Config"

    ```toml
    walk = "filesystem"
    ```

    ```toml
    walk = "mywalker"

    [walker.mywalker]
    command = "command-to-run"
    options = []
    ```

### `working-dir`

Run as if `treefmt` was started in the specified working directory instead of the current working directory.

=== "Flag"

    ```console
    treefmt -C /tmp/foo
    treefmt --working-dir /tmp/foo
    ```

=== "Env"

    ```console
    TREEFMT_WORKING_DIR=/tmp/foo treefmt
    ```

## Walker Options

Custom walkers are configured using a [table](https://toml.io/en/v1.0.0#table) entry in `treefmt.toml` of the form
`[walker.<name>]`.
To use a custom walker, set the global [`walk`](#walk) option to the same name:

```toml
walk = "mywalker"

[walker.mywalker]
command = "command-to-run"
options = []
```

### `command`

The command to invoke when walking the tree.
`treefmt` runs the command from the tree root.

When you pass file or directory paths to `treefmt`, `treefmt` passes those paths to the walker command as positional
arguments relative to the tree root.
A custom walker should use those arguments to reduce the paths it emits.
This improves performance when you format a subtree in a large repository.

`treefmt` still filters the command output to the requested paths.

The command must write path records to `stdout`.
Records may be separated by newlines or NUL bytes.
Each path must be relative to the tree root or an absolute path inside the tree root.
Paths containing newlines are unsupported.

### `options`

An optional list of args to be passed to `command`.
`treefmt` passes these args before any positional path filters.

## Formatter Options

Formatters are configured using a [table](https://toml.io/en/v1.0.0#table) entry in `treefmt.toml` of the form
`[formatter.<name>]`:

```toml
[formatter.alejandra]
command = "alejandra"
includes = ["*.nix"]
excludes = ["examples/nix/sources.nix"]
priority = 1

[formatter.deadnix]
command = "deadnix"
options = ["-e"]
includes = ["*.nix"]
priority = 2
```

### `command`

The command to invoke when applying the formatter.

### `options`

An optional list of args to be passed to `command`.

### `stdin-options`

An optional list of args used to invoke the formatter in [Stdin Mode] (where it
reads the buffer to format from stdin rather than a file). Any occurrences of
`$path` will be replaced with the "advisory path" of the "virtual file" being
formatted.

This is useful for formatters whose behavior depend on the path of the file being
formatted.

See the [Stdin Spec] for more details.

Examples:

```toml
[formatter.nixfmt]
command = "nixfmt"
includes = ["*.nix"]
stdin-options = ["--stdin-filepath", "$path"]

[formatter.buildifier]
command = "buildifier"
includes = ["BUILD", "*.bzl"]
stdin-options = ["-path", "$path"]

[formatter.ruff]
command = "ruff"
includes = ["BUILD", "*.bzl"]
options = ["format"]
stdin-options = ["format", "-"]
```

### `includes`

A list of [glob patterns](#glob-patterns-format) used to determine whether the formatter should be applied against a given path.

### `excludes`

An optional list of [glob patterns](#glob-patterns-format) used to exclude certain files from this formatter.

### `priority`

Influences the order of execution. Greater precedence is given to lower numbers, with the default being `0`.

### `no-positional-arg-support`

If `true`, `treefmt` will invoke the formatter with no more than 1 file at a time.

Enable this if the formatter can only format 1 file at a time (a violation of
[rule 1 of the Formatter Spec]).

## Same file, multiple formatters?

For each file, `treefmt` determines a list of formatters based on the configured `includes` / `excludes` rules. This list is
then sorted, first by priority (lower the value, higher the precedence) and secondly by formatter name (lexicographically).

The resultant sequence of formatters is used to create a batch key, and similarly matched files get added to that batch
until it is full, at which point the files are passed to each formatter in turn.

This means that `treefmt` **guarantees only one formatter will be operating on a given file at any point in time**.
Another consequence is that formatting is deterministic for a given file and a given `treefmt` configuration.

By setting the priority fields appropriately, you can control the order in which those formatters are applied for any
files they _both happen to match on_.

## Glob patterns format

Glob patterns support wildcards such as `*` and `?` and match the entire path relative to the [tree root](#tree-root).
`*` can match directory separators, and a literal `/` in a pattern must also appear in the path.

### Examples

- `*.go` - match all files in the project that end with a ".go" file extension.
- `vendor/*` - match all files under the vendor folder, recursively.
- `LICENSE` - match the file named `LICENSE` at the tree root.
- `*/LICENSE` or `**/LICENSE` - match `src/LICENSE` and `src/lib/LICENSE`. Both patterns require a directory before `LICENSE`.

This setting excludes files named `LICENSE` at every depth, including the tree root.

```toml
excludes = ["LICENSE", "*/LICENSE"]
```

## Supported Formatters

Any formatter that follows the [Formatter Spec] is supported out of the box.

Already 60+ formatters are supported.

To find examples, take a look at <https://github.com/numtide/treefmt-nix/tree/main/examples>.

If you are a Nix user, you might also like <https://github.com/numtide/treefmt-nix>, which uses Nix to pull in the right formatter package and seamlessly integrates both together.

[Formatter Spec]: ../reference/formatter-spec.md
[rule 1 of the Formatter Spec]: ../reference/formatter-spec.md#1-files-passed-as-arguments
[Stdin Spec]: ../reference/stdin-spec.md
[Stdin mode]: ../reference/stdin-spec.md#2-stdin-mode
[TOML]: https://toml.io
