defmodule Cinepulse.Repo do
  use Ecto.Repo,
    otp_app: :cinepulse,
    adapter: Ecto.Adapters.Postgres
end
