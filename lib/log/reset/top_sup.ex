defmodule Log.Reset.TopSup do
  use Application
  use PersistConfig

  alias __MODULE__
  alias Log.Reset.LogPaths.Server
  alias Log.Reset
  alias Log.Reset.Log

  @spec start(Application.start_type(), term) :: {:ok, pid}
  def start(_start_type, _start_args = :ok) do
    [
      # Child spec relying on `use GenServer`...
      {Server, :ok}
    ]
    |> Supervisor.start_link(name: TopSup, strategy: :one_for_one)
    # Sends a request to the server immediately after starting it...
    |> tap(&startup_reset/1)
  end

  ## Private functions

  @spec startup_reset(tuple) :: :ok
  defp startup_reset({:ok, _pid}) do
    get_env(:levels, :all) |> Reset.reset_logs()
  end

  defp startup_reset({:error, reason}) do
    Log.error(:startup_error, {reason, __ENV__})
  end
end
