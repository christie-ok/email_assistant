defmodule EmailAssistant.Repo do
  use Ecto.Repo,
    otp_app: :email_assistant,
    adapter: Ecto.Adapters.Postgres
end
