defmodule Log.Reset.Log do
  use File.Only.Logger

  require Logger

  debug :log_reset, {log_path, env} do
    """
    \nLog file reset successfully...
    • Path: #{inspect(log_path) |> maybe_break(8)}
    #{from(env, __MODULE__)}\
    """
  end

  error :log_not_reset, {log_path, reason, env} do
    """
    \nCould not reset log file...
    • Path: #{inspect(log_path) |> maybe_break(8)}
    • Reason: #{"'#{:file.format_error(reason)}'" |> maybe_break(10)}
    #{from(env, __MODULE__)}\
    """
  end

  # Log to both log files and console...

  @spec error(atom, tuple) :: :ok
  def error(:startup_error, {reason, env}) do
    Logger.error("""
    \nFailed to start a supervisor...
    • Function invoked: 'Supervisor.start_link/2'
    • Reason: #{inspect(reason) |> maybe_break(10)}
    #{from(env, __MODULE__)}\
    """)
  end
end
