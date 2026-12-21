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

### Startup Configuration

To reset specific files at <ins>startup</ins>, simply list their log levels
under the `:levels` key in your config file:

```elixir
import Config

# Reset only :debug and :info log files.
config :log_reset, levels: [:debug, :info]

# Or pass a single level.
config :log_reset, levels: :info
```

Supported `:levels` values:

- `:all` (default)
- `:none`
- [`level`](https://hexdocs.pm/logger/Logger.html#module-levels)
- [`[level]`](https://hexdocs.pm/logger/Logger.html#module-levels)

### Runtime Reset

After startup, call `Log.Reset.reset_logs/1` to reset log files on demand:

```elixir
alias Log.Reset

# Reset all configured log files
Reset.reset_logs(:all)

# Reset log files configured for :info
Reset.reset_logs(:info)

# Reset log files configured for :error and :info
Reset.reset_logs([:error, :info])
```
