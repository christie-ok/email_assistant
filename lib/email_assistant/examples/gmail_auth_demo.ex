defmodule EmailAssistant.Examples.GmailAuthDemo do
  @moduledoc """
  Demonstration of autonomous Gmail API authentication.

  This example shows how the application can authenticate to Gmail
  automatically without any user interaction, once the refresh token
  is configured in the environment variables.
  """

  @doc """
  Demonstrates automatic authentication to Gmail API.

  This function will automatically:
  1. Read the refresh token from environment variables
  2. Exchange it for a fresh access token
  3. Return an authenticated client

  No browser, no OAuth flow, no user interaction required!
  """
  @spec demonstrate_autonomous_auth() :: {:ok, map()} | {:error, String.t()}
  def demonstrate_autonomous_auth do
    # Check if credentials are configured
    if EmailAssistant.Gmail.configured?() do
      IO.puts("✓ Gmail credentials are configured")

      # Authenticate automatically (no user interaction needed!)
      case EmailAssistant.Gmail.client() do
        {:ok, client} ->
          IO.puts("✓ Successfully authenticated to Gmail API")
          IO.puts("✓ Access token obtained automatically")
          IO.puts("✓ No user interaction required!")

          # Show that we have a valid token (truncated for security)
          token_preview = String.slice(client.access_token, 0, 20) <> "..."
          IO.puts("  Token preview: #{token_preview}")

          {:ok, client}

        {:error, reason} ->
          IO.puts("✗ Authentication failed: #{reason}")
          {:error, reason}
      end
    else
      IO.puts("✗ Gmail credentials not configured")
      IO.puts("")
      IO.puts("Please ensure you have set the following environment variables:")
      IO.puts("  - GMAIL_CLIENT_ID")
      IO.puts("  - GMAIL_CLIENT_SECRET")
      IO.puts("  - GMAIL_REFRESH_TOKEN")
      {:error, "Credentials not configured"}
    end
  end

  @doc """
  Shows how to use the authenticated client in your application code.

  Once you have an authenticated client, you can use it to make
  Gmail API calls without any additional authentication steps.
  """
  @spec show_client_usage() :: :ok
  def show_client_usage do
    case EmailAssistant.Gmail.client() do
      {:ok, _client} ->
        IO.puts("Authenticated client ready to use:")
        IO.puts("  - client.access_token: Fresh access token")
        IO.puts("  - client.base_url: Gmail API base URL")
        IO.puts("")
        IO.puts("Example usage:")
        IO.puts("  {:ok, client} = EmailAssistant.Gmail.client()")
        IO.puts("  # Now you can use 'client.access_token' in your API calls")
        :ok

      {:error, reason} ->
        IO.puts("Could not create client: #{reason}")
        :error
    end
  end
end
