defmodule EmailAssistant.Gmail.Client.Behaviour do
  @moduledoc """
  Behaviour for Gmail API client implementations.

  This allows for different implementations of the Gmail client
  and makes testing easier through mocking.
  """

  @doc """
  Creates a new authenticated client.
  """
  @callback new() :: {:ok, map()} | {:error, String.t()}

  @doc """
  Gets an access token from Google OAuth2.
  """
  @callback get_access_token() :: {:ok, String.t()} | {:error, String.t()}
end
