defmodule EmailAssistant.Gmail do
  @moduledoc """
  Gmail API integration for EmailAssistant.

  This module provides a high-level interface for interacting with the Gmail API.

  ## Configuration

  Set the following environment variables in your `.env` file:

      GMAIL_CLIENT_ID=your-client-id
      GMAIL_CLIENT_SECRET=your-client-secret
      GMAIL_REFRESH_TOKEN=your-refresh-token

  See `EmailAssistant.Gmail.Client` for more details.

  ## Automatic Authentication

  Once you have a refresh token, the client will automatically authenticate
  without requiring your intervention. The refresh token is long-lived and
  can be used to get new access tokens as needed.

  ## Examples

      # Create an authenticated client (automatically uses refresh token)
      {:ok, client} = EmailAssistant.Gmail.client()

      # The access token is refreshed automatically
      client.access_token  # Fresh access token

  """

  @doc """
  Creates a new authenticated Gmail client.

  This function automatically authenticates using the refresh token stored
  in your environment variables. No user interaction is required once the
  refresh token is configured.

  Returns `{:ok, client}` on success, or `{:error, reason}` on failure.
  """
  @spec client() :: {:ok, map()} | {:error, String.t()}
  def client do
    EmailAssistant.Gmail.Client.new()
  end

  @doc """
  Gets an access token from Google OAuth2.

  This uses the refresh token stored in your environment variables to
  get a new access token. This happens automatically and doesn't require
  any user interaction.
  """
  @spec get_access_token() :: {:ok, String.t()} | {:error, String.t()}
  def get_access_token do
    EmailAssistant.Gmail.Client.get_access_token()
  end

  @doc """
  Checks if Gmail API credentials are configured.

  Returns `true` if all required credentials are present, `false` otherwise.
  """
  @spec configured?() :: boolean()
  def configured? do
    client_id = Application.get_env(:email_assistant, EmailAssistant.Gmail.Client, [])
                |> Keyword.get(:client_id)

    client_secret = Application.get_env(:email_assistant, EmailAssistant.Gmail.Client, [])
                    |> Keyword.get(:client_secret)

    refresh_token = Application.get_env(:email_assistant, EmailAssistant.Gmail.Client, [])
                    |> Keyword.get(:refresh_token)

    !!(client_id && client_secret && refresh_token)
  end
end
