

defmodule EmailAssistantWeb.GmailAuthController do
  use EmailAssistantWeb, :controller

  @doc """
  Initiates the OAuth flow by redirecting to Google's authorization page.
  """
  def authorize(conn, _params) do
    client_id = get_config(:client_id)
    redirect_uri = get_redirect_uri(conn)
    state = generate_state()

    # Store state in session for CSRF protection
    conn =
      conn
      |> put_session(:oauth_state, state)
      |> put_session(:redirect_after_auth, get_in(conn.params, ["redirect_to"]))

    scopes = "https://mail.google.com/"
    auth_url = build_auth_url(client_id, redirect_uri, scopes, state)

    redirect(conn, external: auth_url)
  end

  @doc """
  Handles the OAuth callback from Google.
  """
  def callback(conn, %{"code" => code, "state" => state}) do
    # Verify state matches what we sent
    session_state = get_session(conn, :oauth_state)

    with true <- state == session_state,
         {:ok, tokens} <- exchange_code_for_tokens(code) do
      conn
      |> put_flash(:info, "Successfully authenticated with Gmail!")
      |> clear_session()
      |> put_session(:gmail_refresh_token, tokens["refresh_token"])
      |> put_session(:gmail_access_token, tokens["access_token"])
      |> redirect(to: ~p"/gmail/tokens")
    else
      false ->
        conn
        |> put_flash(:error, "Invalid state parameter. Please try again.")
        |> redirect(to: ~p"/")

      {:error, message} ->
        conn
        |> put_flash(:error, "Authentication failed: #{message}")
        |> redirect(to: ~p"/")
    end
  end

  def callback(conn, %{"error" => error, "error_description" => description}) do
    error_message = case error do
      "access_denied" ->
        "Access denied by Google. Your email is not added as a test user. " <>
        "To fix: Go to Google Cloud Console → APIs & Services → OAuth consent screen → " <>
        "Add your email under 'Test users', then try again. " <>
        "See lib/email_assistant/gmail/TROUBLESHOOTING.md for detailed instructions."
      _ ->
        "#{description}"
    end

    conn
    |> put_flash(:error, error_message)
    |> redirect(to: ~p"/")
  end

  def callback(conn, _params) do
    conn
    |> put_flash(:error, "Missing authorization code. Please try again.")
    |> redirect(to: ~p"/")
  end

  @doc """
  Displays the refresh token for the user to save.
  """
  def tokens(conn, _params) do
    refresh_token = get_session(conn, :gmail_refresh_token)
    access_token = get_session(conn, :gmail_access_token)

    conn
    |> render(:tokens, refresh_token: refresh_token, access_token: access_token)
  end

  defp build_auth_url(client_id, redirect_uri, scopes, state) do
    params = %{
      client_id: client_id,
      redirect_uri: redirect_uri,
      response_type: "code",
      scope: scopes,
      access_type: "offline",
      prompt: "consent",
      state: state
    }

    query_string = URI.encode_query(params)
    "https://accounts.google.com/o/oauth2/v2/auth?#{query_string}"
  end

  defp exchange_code_for_tokens(code) do
    client_id = get_config(:client_id)
    client_secret = get_config(:client_secret)
    redirect_uri = get_default_redirect_uri()

    body = %{
      client_id: client_id,
      client_secret: client_secret,
      code: code,
      grant_type: "authorization_code",
      redirect_uri: redirect_uri
    }

    case Req.post("https://oauth2.googleapis.com/token", json: body) do
      {:ok, %Req.Response{status: 200, body: response}} ->
        {:ok, response}

      {:ok, %Req.Response{status: status, body: body}} ->
        error_message = extract_error_message(body)
        {:error, "Failed to exchange code for tokens. Status: #{status}. #{error_message}"}

      {:error, reason} ->
        {:error, "Network error: #{inspect(reason)}"}
    end
  end

  defp generate_state do
    :crypto.strong_rand_bytes(16)
    |> Base.url_encode64(padding: false)
  end

  defp get_redirect_uri(conn) do
    # In production, you'd want to use the configured URL
    case get_in(conn.params, ["redirect_uri"]) do
      nil -> get_default_redirect_uri()
      uri -> uri
    end
  end

  defp get_default_redirect_uri do
    # You'll need to add this to your Google Cloud Console OAuth credentials
    "http://localhost:4000/auth/gmail/callback"
  end

  defp get_config(key) do
    Application.get_env(:email_assistant, EmailAssistant.Gmail.Client, [])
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
