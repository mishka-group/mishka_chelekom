defmodule MishkaChelekom.Application do
  @moduledoc false
  use Application

  @doc """
  Starts the MCP server process with its transport.

  The transport is overridable through the app env, so `mix mishka.mcp.server --transport stdio` can swap in `:stdio`
  before the app boots. The default keeps the HTTP behaviour (the Phoenix-integrated route and the standalone Bandit
  server).

  The server process does not start an HTTP server of its own:

    * Phoenix integration: the router forward handles HTTP.
    * Standalone HTTP: `MCP.Supervisor` starts Bandit.
    * Stdio: the Anubis stdio transport reads JSON-RPC from stdin and stdout.
  """
  @impl true
  def start(_type, _args) do
    transport =
      Application.get_env(:mishka_chelekom, :mcp_transport, {:streamable_http, start: true})

    children = [
      {MishkaChelekom.MCP.Server, transport: transport}
    ]

    opts = [strategy: :one_for_one, name: MishkaChelekom.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
