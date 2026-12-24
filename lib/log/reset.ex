defmodule Log.Reset do
  @moduledoc """
  Truncates and resets configured log files on startup or on demand.

  Provides functions to inspect configured log paths, refresh path mappings,
  and truncate log files globally (`:all`) or selectively by log level.
  """

  alias __MODULE__.LogPaths.Server
  alias __MODULE__.LogPaths

  @typedoc "Log levels"
  @type levels :: :all | :none | :logger.level() | [:logger.level()]

  @doc """
  Returns a map of configured log paths keyed by log level.

  ## Examples

      iex> alias Log.Reset
      iex> Reset.log_paths()
      # Alphabetical list of absolute paths...
      %{
        debug: "#{File.cwd!()}/log/debug.log",
        error: "#{File.cwd!()}/log/error.log",
        info: "#{File.cwd!()}/log/info.log",
        warning: "#{File.cwd!()}/log/warning.log"
      }
  """
  @spec log_paths :: LogPaths.t()
  def log_paths, do: GenServer.call(Server, :log_paths)

  @doc """
  Reloads and updates the cached map of configured log file paths.
  """
  @spec refresh_log_paths :: LogPaths.t()
  def refresh_log_paths, do: GenServer.call(Server, :refresh)

  @doc """
  Truncates and resets the configured log files matching the given `levels`.

  Accepts `:all`, `:none`, a single log level atom (e.g. `:error`),
  or a list of log levels (e.g. `[:debug, :info]`).

  Any level without a configured log path is ignored.

  ## Examples

      iex> alias Log.Reset
      iex> # Any level without a configured log path is ignored...
      iex> Reset.reset_logs([:alert, :notice])
      :ok
  """
  @spec reset_logs(levels) :: :ok
  def reset_logs(levels \\ :all) do
    GenServer.call(Server, {:reset_logs, levels})
  end
end
