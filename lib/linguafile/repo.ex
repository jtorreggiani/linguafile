defmodule Linguafile.Repo do
  use Ecto.Repo,
    otp_app: :linguafile,
    adapter: Ecto.Adapters.Postgres
end
