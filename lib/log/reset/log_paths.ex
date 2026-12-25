defmodule Log.Reset.LogPaths do
  @moduledoc """
  A map of configured log paths keyed by log level, along with functions
  to inspect and manage them.
  """

  use PersistConfig

  # Must be in that order given the common 'Log' part...
  alias Log.Reset
  alias Log.Reset.Log

  @typedoc "A map pairing each log level to its configured log path"
  @type t :: %{optional(:logger.level()) => Path.t()}

  @doc """
  Creates a map pairing each log level to its configured log path.

  ## Examples

      iex> alias Log.Reset.LogPaths
      iex> %{debug: debug_path, info: info_path} = LogPaths.new()
      iex> debug_path =~ "log/debug.log" and info_path =~ "log/info.log"
      true
  """
  @spec new :: t
  def new do
    # Silently ignores handlers :default and :ssl_handler, and (if present)
    # Logger backend Logger.Backends.JsonRpc without raising a MatchError.
    for %{config: %{file: path}, level: level} <- :logger.get_handler_config(),
        into: %{} do
      {level, to_string(path)}
    end
  end

  @doc """
  Truncates and resets the configured log files matching the given `levels`.

  Accepts `:all`, `:none`, a single log level atom (e.g. `:error`),
  or a list of log levels (e.g. `[:debug, :info]`).

  Any level without a configured log path is ignored.

  ## Examples

      iex> alias Log.Reset.LogPaths
      iex> LogPaths.reset_logs(%{}, :all)
      :ok

      iex> alias Log.Reset.LogPaths
      iex> LogPaths.reset_logs(%{}, [:info, :error])
      :ok

      iex> alias Log.Reset.LogPaths
      iex> LogPaths.reset_logs(%{}, [:emergency, :alert])
      :ok

      iex> alias Log.Reset.LogPaths
      iex> LogPaths.reset_logs(%{}, :info)
      :ok
  """
  @spec reset_logs(t, Reset.levels()) :: :ok
  def reset_logs(log_paths, :all) when is_map(log_paths) do
    log_paths |> Map.values() |> reset_logs()
  end

  def reset_logs(_log_paths, :none) do
    :ok
  end

  def reset_logs(log_paths, levels)
      when is_map(log_paths) and is_list(levels) do
    for {level, log_path} <- log_paths, level in levels do
      log_path
    end
    |> reset_logs()
  end

  def reset_logs(log_paths, level) when is_map(log_paths) do
    reset_logs(log_paths, [level])
  end

  def reset_logs(_log_paths, _levels), do: :ok

  ## Private functions

  @spec reset_logs([Path.t()]) :: :ok
  defp reset_logs(log_paths) do
    log_paths
    # Truncate log files first...
    |> Enum.map(&Task.async(fn -> reset_log(&1) end))
    |> Enum.map(&Task.await/1)
    # Log reset results second...
    |> log_results()
  end

  @spec log_results([tuple]) :: :ok
  defp log_results(results) do
    for result <- results, reduce: :ok do
      :ok ->
        case result do
          {:ok, log_path} ->
            :ok = Log.debug(:log_reset, {log_path, __ENV__})

          {:error, reason, log_path} ->
            :ok = Log.error(:log_not_reset, {log_path, reason, __ENV__})
        end
    end
  end

  @spec reset_log(Path.t()) ::
          {:ok, Path.t()} | {:error, File.posix(), Path.t()}
  defp reset_log(log_path) do
    log_path = Path.expand(log_path)

    # `File.rm/1` would prevent logging results when file_check > 0.
    case File.write(log_path, "") do
      :ok -> {:ok, log_path}
      {:error, :enoent} -> {:ok, log_path}
      {:error, reason} -> {:error, reason, log_path}
    end
  end
end
