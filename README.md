# Log Reset

Truncates and resets configured log files in Elixir apps.

## Installation

Add `log_reset` to your list of dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:log_reset, "~> 0.1"}
  ]
end
```

## Usage

As a dependency, this app will (by default) reset <ins>all</ins> log files
configured in the parent app at <ins>startup</ins>.

To reset specific files at <ins>startup</ins>, simply list their log levels
under the `:levels` key in your config file.

For example, to only reset log files of levels `:debug` and `:info`:

```elixir
import Config

config :log_reset, levels: [:debug, :info]
```

As a convenience, `:levels` also accepts a single log level:

```elixir
import Config

config :log_reset, levels: :info
```

The log levels of the files to be reset can be:

- :all (default)
- :none
- [level](https://hexdocs.pm/logger/Logger.html#module-levels)
- [[level]](https://hexdocs.pm/logger/Logger.html#module-levels)

After startup, log reset can be performed selectively or globally:

#### Example 1

```elixir
alias Log.Reset

# Resets configured log files of levels :error and :info.
Reset.reset_logs([:error, :info])
```

#### Example 2

```elixir
alias Log.Reset

# Resets all configured log files.
Reset.reset_logs(:all)
```

#### Example 3

```elixir
alias Log.Reset

# Resets configured log file of level :info.
Reset.reset_logs(:info)
```
