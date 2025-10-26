defmodule EmailAssistant.Gmail.Client do
  @moduledoc """
  Gmail API client using OAuth2 authentication.

  This module provides functionality to authenticate with the Gmail API
  and send emails programmatically.

  ## Configuration

  Add the following to your `config/runtime.exs`:

      config :email_assistant, EmailAssistant.Gmail.Client,
        client_id: System.get_env("GMAIL_CLIENT_ID"),
        client_secret: System.get_env("GMAIL_CLIENT_SECRET"),
        refresh_token: System.get_env("GMAIL_REFRESH_TOKEN")

  ## Getting Credentials

  1. Go to [Google Cloud Console](https://console.cloud.google.com/)
  2. Create a new project or select existing one
  3. Enable Gmail API
  4. Create OAuth 2.0 credentials
  5. Use the OAuth2 playground to generate a refresh token
  """

  @behaviour EmailAssistant.Gmail.Client.Behaviour

  @base_url "https://gmail.googleapis.com/gmail/v1"

  @doc """
  Creates a new authenticated client using stored credentials.

  This function retrieves an access token using the refresh token
  stored in the configuration.

  ## Examples

      {:ok, client} = EmailAssistant.Gmail.Client.new()
      {:ok, response} = EmailAssistant.Gmail.Client.send_email(client, ...)

  """
  @spec new() :: {:ok, map()} | {:error, String.t()}
  def new do
    with {:ok, access_token} <- get_access_token() do
      {:ok, %{access_token: access_token, base_url: @base_url}}
    end
  end

  @doc """
  Gets an access token using the OAuth2 refresh token flow.

  This is called automatically when creating a new client.
  """
  @spec get_access_token() :: {:ok, String.t()} | {:error, String.t()}
  def get_access_token do
    client_id = get_config(:client_id)
    client_secret = get_config(:client_secret)
    refresh_token = get_config(:refresh_token)

    unless client_id && client_secret && refresh_token do
      {:error,
       "Missing Gmail API credentials. Please configure client_id, client_secret, and refresh_token."}
    else
      request_access_token(client_id, client_secret, refresh_token)
    end
  end

  defp request_access_token(client_id, client_secret, refresh_token) do
    url = "https://oauth2.googleapis.com/token"

    body = %{
      client_id: client_id,
      client_secret: client_secret,
      refresh_token: refresh_token,
      grant_type: "refresh_token"
    }

    case Req.post(url, json: body) do
      {:ok, %Req.Response{status: 200, body: response}} ->
        {:ok, response["access_token"]}

      {:ok, %Req.Response{status: 401, body: body}} ->
        error_message = extract_error_message(body)
        {:error,
         "Invalid refresh token (401). The token may have expired or been revoked. #{error_message}. " <>
           "To fix: Run the OAuth flow at /auth/gmail to get a new refresh token."}

      {:ok, %Req.Response{status: status, body: body}} ->
        error_message = extract_error_message(body)
        {:error, "Failed to get access token. Status: #{status}. #{error_message}"}

      {:error, reason} ->
        {:error, "Network error: #{inspect(reason)}"}
    end
  end

  defp get_config(key) do
    Application.get_env(:email_assistant, __MODULE__, [])
    |> Keyword.get(key)
  end

  defp extract_error_message(body) when is_map(body) do
    body
    |> Map.get("error_description", Map.get(body, "error", "Unknown error"))
    |> to_string()
  end

  defp extract_error_message(body) when is_binary(body), do: body
  defp extract_error_message(_), do: "Unknown error"
end
