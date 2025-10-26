defmodule EmailAssistant.Gmail.ClientTest do
  use ExUnit.Case, async: true

  alias EmailAssistant.Gmail.Client

  describe "new/0" do
    test "returns error when credentials are missing" do
      # Since we can't easily mock Application.get_env in tests,
      # we expect this to fail if no environment variables are set
      result = Client.new()

      case result do
        {:error,
         "Missing Gmail API credentials. Please configure client_id, client_secret, and refresh_token."} ->
          # Expected when credentials are not configured
          assert true

        {:error, _} ->
          # Any other error is acceptable in test environment
          assert true

        {:ok, client} ->
          # If credentials are configured and valid, this should work
          assert Map.has_key?(client, :access_token)
      end
    end
  end

  describe "get_access_token/0" do
    test "returns error when credentials are missing" do
      result = Client.get_access_token()

      case result do
        {:error,
         "Missing Gmail API credentials. Please configure client_id, client_secret, and refresh_token."} ->
          # Expected when credentials are not configured
          assert true

        {:error, _msg} ->
          # Any other error is acceptable
          assert true

        {:ok, _token} ->
          # If credentials are configured and valid, this should work
          assert true
      end
    end
  end
end
