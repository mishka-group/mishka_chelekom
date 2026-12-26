defmodule Mix.Tasks.Mishka.Mcp.ServerTest do
  use ExUnit.Case, async: false

  @moduletag :mcp_server

  alias Mix.Tasks.Mishka.Mcp.Server, as: ServerTask
  alias MishkaChelekom.MCP.Supervisor, as: MCPSupervisor

  describe "MCP Server" do
    setup do
      Application.ensure_all_started(:inets)
      Application.ensure_all_started(:plug_cowboy)

      stop_supervisor = fn ->
        case Process.whereis(MCPSupervisor) do
          nil ->
            :ok

          pid ->
            try do
              Supervisor.stop(pid, :normal, 2000)
            catch
              :exit, _ -> :ok
            end
        end
      end

      stop_supervisor.()

      {:ok, socket} = :gen_tcp.listen(0, [])
      {:ok, port} = :inet.port(socket)
      :ok = :gen_tcp.close(socket)
      on_exit(stop_supervisor)

      {:ok, port: port}
    end

    test "supervisor starts successfully", %{port: port} do
      assert {:ok, pid} = MCPSupervisor.start_link(port: port)
      assert is_pid(pid)
      assert Process.alive?(pid)

      # Clean stop
      Supervisor.stop(pid, :normal, 1000)
    end

    test "listens on loopback unless told otherwise", %{port: port} do
      {:ok, pid} = MCPSupervisor.start_link(port: port)
      [{_id, listener, _type, _modules}] = Supervisor.which_children(pid)

      assert {:ok, {{127, 0, 0, 1}, ^port}} = ThousandIsland.listener_info(listener)

      Supervisor.stop(pid, :normal, 1000)
    end

    test "listens on the address it is given", %{port: port} do
      {:ok, pid} = MCPSupervisor.start_link(port: port, ip: {0, 0, 0, 0})
      [{_id, listener, _type, _modules}] = Supervisor.which_children(pid)

      assert {:ok, {{0, 0, 0, 0}, ^port}} = ThousandIsland.listener_info(listener)

      Supervisor.stop(pid, :normal, 1000)
    end

    test "HTTP server responds on root endpoint", %{port: port} do
      {:ok, pid} = MCPSupervisor.start_link(port: port)

      await_server(port)

      # Test root endpoint
      {:ok, response} = :httpc.request(:get, {~c"http://localhost:#{port}/", []}, [], [])
      {{_, status_code, _}, _headers, body} = response

      assert status_code == 200
      assert body |> to_string() =~ "Mishka Chelekom MCP Server"
      assert body |> to_string() =~ "/mcp"

      Supervisor.stop(pid, :normal, 1000)
    end

    test "HTTP server returns 404 for unknown routes", %{port: port} do
      {:ok, pid} = MCPSupervisor.start_link(port: port)
      await_server(port)

      {:ok, response} = :httpc.request(:get, {~c"http://localhost:#{port}/unknown", []}, [], [])
      {{_, status_code, _}, _headers, body} = response

      assert status_code == 404
      assert body |> to_string() =~ "Not found"

      Supervisor.stop(pid, :normal, 1000)
    end

    test "MCP endpoint accepts POST requests with correct headers", %{port: port} do
      {:ok, pid} = MCPSupervisor.start_link(port: port)
      await_server(port)

      # Send an MCP initialize request with proper MCP headers
      body =
        Jason.encode!(%{
          jsonrpc: "2.0",
          method: "initialize",
          id: 1,
          params: %{
            protocolVersion: "2024-11-05",
            capabilities: %{},
            clientInfo: %{name: "test", version: "1.0"}
          }
        })

      request = {
        ~c"http://localhost:#{port}/mcp",
        [
          {~c"content-type", ~c"application/json"},
          {~c"accept", ~c"application/json"}
        ],
        ~c"application/json",
        body
      }

      {:ok, response} = :httpc.request(:post, request, [{:timeout, 5000}], [])
      {{_, status_code, _}, _headers, _response_body} = response

      # MCP endpoint should respond with 200, 202, or 406 depending on protocol version
      assert status_code in [200, 202, 406]

      Supervisor.stop(pid, :normal, 1000)
    end

    test "MCP endpoint responds to requests", %{port: port} do
      {:ok, pid} = MCPSupervisor.start_link(port: port)
      await_server(port)

      # Test that the endpoint exists and responds
      body = Jason.encode!(%{jsonrpc: "2.0", method: "ping", id: 1, params: %{}})

      request = {
        ~c"http://localhost:#{port}/mcp",
        [
          {~c"content-type", ~c"application/json"},
          {~c"accept", ~c"*/*"}
        ],
        ~c"application/json",
        body
      }

      {:ok, response} = :httpc.request(:post, request, [], [])
      {{_, status_code, _}, _headers, _response_body} = response

      # The endpoint should respond (not timeout or 500)
      assert status_code in [200, 202, 400, 406]

      Supervisor.stop(pid, :normal, 1000)
    end
  end

  describe "Server module" do
    test "server module defines expected components" do
      # Check that the server module has the expected tools and resources
      components = MishkaChelekom.MCP.Server.__components__()

      assert [_ | _] = components

      handlers = Enum.map(components, & &1.handler)

      assert MishkaChelekom.MCP.Tools.GenerateComponent in handlers
      assert MishkaChelekom.MCP.Resources.ListComponents in handlers
    end

    test "server module has tools" do
      tools = MishkaChelekom.MCP.Server.__components__(:tool)

      assert [_ | _] = tools

      # Check for expected tools - components return structs with handler field
      tool_handlers = Enum.map(tools, fn tool -> tool.handler end)

      assert MishkaChelekom.MCP.Tools.GenerateComponent in tool_handlers
      assert MishkaChelekom.MCP.Tools.GetComponentInfo in tool_handlers
      assert MishkaChelekom.MCP.Tools.GetExample in tool_handlers
      assert MishkaChelekom.MCP.Tools.SearchComponents in tool_handlers
    end

    test "server module has resources" do
      resources = MishkaChelekom.MCP.Server.__components__(:resource)

      assert [_ | _] = resources

      # Check for expected resources - components return structs with handler field
      resource_handlers = Enum.map(resources, fn resource -> resource.handler end)

      assert MishkaChelekom.MCP.Resources.ListComponents in resource_handlers
      assert MishkaChelekom.MCP.Resources.ListColors in resource_handlers
      assert MishkaChelekom.MCP.Resources.ListVariants in resource_handlers
      assert MishkaChelekom.MCP.Resources.ListSizes in resource_handlers
    end
  end

  describe "Router" do
    test "router serves the landing page at /" do
      conn =
        :get
        |> Plug.Test.conn("/")
        |> MishkaChelekom.MCP.Router.call(MishkaChelekom.MCP.Router.init([]))

      assert conn.status == 200
      assert conn.resp_body =~ "Mishka Chelekom MCP Server"
      assert conn.resp_body =~ "http://localhost:4003/mcp"
    end
  end

  describe "parse_args/1 (transport selection)" do
    test "defaults to http on port 4003 when no args" do
      assert {:ok, {:http, [port: 4003, ip: {127, 0, 0, 1}]}} = ServerTask.parse_args([])
    end

    test "--port overrides default http port" do
      assert {:ok, {:http, [port: 5000, ip: {127, 0, 0, 1}]}} =
               ServerTask.parse_args(["--port", "5000"])

      assert {:ok, {:http, [port: 5000, ip: {127, 0, 0, 1}]}} =
               ServerTask.parse_args(["-p", "5000"])
    end

    test "--transport http is equivalent to default" do
      assert {:ok, {:http, [port: 4003, ip: {127, 0, 0, 1}]}} =
               ServerTask.parse_args(["--transport", "http"])

      assert {:ok, {:http, [port: 5000, ip: {127, 0, 0, 1}]}} =
               ServerTask.parse_args(["--transport", "http", "--port", "5000"])
    end

    test "--transport stdio selects stdio mode" do
      assert {:ok, :stdio} = ServerTask.parse_args(["--transport", "stdio"])
      assert {:ok, :stdio} = ServerTask.parse_args(["-t", "stdio"])
    end

    test "--port is ignored under stdio (stdio has no port)" do
      # Not strictly enforced — but the parser must still return :stdio
      assert {:ok, :stdio} = ServerTask.parse_args(["--transport", "stdio", "--port", "9999"])
    end

    test "--ip overrides the loopback default, and a bad one is an error" do
      assert {:ok, {:http, [port: 4003, ip: {0, 0, 0, 0}]}} =
               ServerTask.parse_args(["--ip", "0.0.0.0"])

      assert {:ok, {:http, [port: 4003, ip: {0, 0, 0, 0, 0, 0, 0, 1}]}} =
               ServerTask.parse_args(["--ip", "::1"])

      assert {:error, msg} = ServerTask.parse_args(["--ip", "not-an-address"])
      assert msg =~ "Invalid --ip"
    end

    test "unknown transport returns an error" do
      assert {:error, msg} = ServerTask.parse_args(["--transport", "tcp"])
      assert msg =~ "Unknown --transport"
      assert msg =~ "http"
      assert msg =~ "stdio"
    end
  end

  describe "Application transport override" do
    setup do
      original = Application.fetch_env(:mishka_chelekom, :mcp_transport)

      on_exit(fn ->
        Application.stop(:mishka_chelekom)

        case original do
          {:ok, val} -> Application.put_env(:mishka_chelekom, :mcp_transport, val)
          :error -> Application.delete_env(:mishka_chelekom, :mcp_transport)
        end

        {:ok, _} = Application.ensure_all_started(:mishka_chelekom)
      end)

      Application.stop(:mishka_chelekom)
      :ok
    end

    test "Application.start chooses the streamable HTTP transport when :mcp_transport is unset" do
      Application.delete_env(:mishka_chelekom, :mcp_transport)
      {:ok, sup} = MishkaChelekom.Application.start(:normal, [])

      try do
        assert [{MishkaChelekom.MCP.Server, server, :supervisor, _}] =
                 Supervisor.which_children(sup)

        transports = for {id, _pid, _type, _modules} <- Supervisor.which_children(server), do: id

        assert Anubis.Server.Transport.StreamableHTTP in transports
      after
        Supervisor.stop(sup)
      end
    end

    test "Application.start reads :mcp_transport from app env" do
      Application.put_env(:mishka_chelekom, :mcp_transport, {:streamable_http, start: false})
      {:ok, sup} = MishkaChelekom.Application.start(:normal, [])

      try do
        # With `start: false` the transport is left to the host application, so the MCP server
        # supervisor does not come up at all.
        assert [{MishkaChelekom.MCP.Server, :undefined, :supervisor, _}] =
                 Supervisor.which_children(sup)
      after
        Supervisor.stop(sup)
      end
    end
  end

  # `start_link/1` returns as soon as the supervisor is up, which is not the same moment the
  # listener accepts connections. Sleeping a fixed 100ms guesses at that gap; on a loaded machine
  # the guess can be short, and the request then fails for a reason that has nothing to do with
  # what the test is checking. Wait for the port to actually answer instead.
  defp await_server(port, deadline \\ 2_000) do
    started = System.monotonic_time(:millisecond)

    Stream.repeatedly(fn ->
      case :httpc.request(:get, {~c"http://localhost:#{port}/", []}, [{:timeout, 250}], []) do
        {:ok, _} -> :ready
        {:error, _} -> :not_yet
      end
    end)
    |> Enum.find(fn
      :ready -> true
      :not_yet -> System.monotonic_time(:millisecond) - started > deadline
    end)
    |> case do
      :ready -> :ok
      _ -> flunk("MCP server on port #{port} did not accept a connection within #{deadline}ms")
    end
  end
end
