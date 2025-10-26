# EmailAssistant

To start your Phoenix server:

  * Run `mix setup` to install and setup dependencies
  * Start Phoenix endpoint with `mix phx.server` or inside IEx with `iex -S mix phx.server`

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.

## Gmail API Integration

This application includes Gmail API integration using OAuth2 authentication.

### Quick Start

1. Create a `.env` file in the root directory with your Gmail API credentials:
   ```bash
   GMAIL_CLIENT_ID=your-client-id
   GMAIL_CLIENT_SECRET=your-client-secret
   GMAIL_REFRESH_TOKEN=your-refresh-token
   ```
   
   Then run `direnv allow` if you have direnv installed, or manually load the variables.
   
   **Note:** Once the refresh token is configured, the app will automatically authenticate to Gmail **without any user interaction**.

2. See `lib/email_assistant/gmail/README.md` for detailed setup instructions.

3. Test the connection in IEx:
   ```elixir
   iex -S mix
   
   # Create an authenticated client
   {:ok, client} = EmailAssistant.Gmail.client()
   
   # Check the access token
   client.access_token
   ```

### Learn more

  * Official website: https://www.phoenixframework.org/
  * Guides: https://hexdocs.pm/phoenix/overview.html
  * Docs: https://hexdocs.pm/phoenix
  * Forum: https://elixirforum.com/c/phoenix-forum
  * Source: https://github.com/phoenixframework/phoenix
