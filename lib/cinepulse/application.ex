defmodule Cinepulse.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      CinepulseWeb.Telemetry,
      Cinepulse.Repo,
      {DNSCluster, query: Application.get_env(:cinepulse, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Cinepulse.PubSub},
      # Start a worker by calling: Cinepulse.Worker.start_link(arg)
      # {Cinepulse.Worker, arg},
      # Start to serve requests, typically the last entry
      CinepulseWeb.Endpoint
    ]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Cinepulse.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    CinepulseWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
