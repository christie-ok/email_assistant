# Gmail API Setup Guide

This guide will walk you through setting up Gmail API authentication for sending emails programmatically.

**Important:** Once configured with a refresh token, the application will automatically authenticate to the Gmail API **without requiring your involvement**. The OAuth flow you see in the application is only needed to initially obtain the refresh token.

## Prerequisites

- A Google account
- Access to Google Cloud Console

## Step 1: Create a Google Cloud Project

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Click "Select a project" → "New Project"
3. Name your project (e.g., "Email Assistant")
4. Click "Create"

## Step 2: Enable Gmail API

1. In your project, go to "APIs & Services" → "Library"
2. Search for "Gmail API"
3. Click on "Gmail API" and click "Enable"

## Step 3: Configure OAuth Consent Screen

**This is the most common cause of errors!** You must configure the OAuth consent screen BEFORE creating credentials:

1. Go to "APIs & Services" → "OAuth consent screen"
2. Choose "External" user type
3. Fill in the required fields:
   - App name: "Email Assistant"
   - User support email: Your email
   - Developer contact information: Your email
4. Click "Save and Continue"
5. On the Scopes page, click "Add or Remove Scopes"
6. Find and add this scope: `https://mail.google.com/`
7. Click "Save and Continue"
8. **CRITICAL:** On the Test users page, click "+ ADD USERS"
9. **Add your Gmail email address** (the exact one you'll use to authenticate)
10. Click "Add"
11. Click "Save and Continue"
12. Review and go back to the dashboard

**Important:** Without adding your email as a test user, you'll get an "access_denied" error when trying to authenticate!

## Step 4: Create OAuth 2.0 Credentials

1. Go to "APIs & Services" → "Credentials"
2. Click "Create Credentials" → "OAuth client ID"
3. Select the OAuth consent screen you configured above
4. Create the OAuth client ID:
   - Application type: "Web application"
   - Name: "Email Assistant"
   - Authorized redirect URIs: Add `http://localhost:4000/auth/gmail/callback`
   - Click "Create"
5. Save the **Client ID** and **Client Secret**

## Step 5: Generate a Refresh Token

### Option 1: Using the Built-in OAuth Flow (Recommended)

This application includes a built-in OAuth flow that makes it easy to get your refresh token:

1. Start your application: `mix phx.server`
2. Navigate to `http://localhost:4000`
3. Click the "Connect with Gmail" button
4. Sign in with your Google account and grant permissions
5. After successful authentication, the refresh token will be shown on the tokens page
6. Copy the refresh token to your `.env` file

The refresh token will be available for 6 months (or until revoked).

### Option 2: Using OAuth 2.0 Playground

1. Go to [OAuth 2.0 Playground](https://developers.google.com/oauthplayground/)
2. Click the gear icon (⚙️) in the top right
3. Check "Use your own OAuth credentials"
4. Enter your Client ID and Client Secret
5. In the left panel, find "Gmail API v1"
6. Select the scopes you need (at minimum: `https://mail.google.com/`)
7. Click "Authorize APIs"
8. Sign in with your Google account and grant permissions
9. Click "Exchange authorization code for tokens"
10. Copy the **Refresh token** from the response

## Step 6: Configure Your Application

Create a `.env` file in the root of the project:

```bash
# Gmail API Configuration
GMAIL_CLIENT_ID=your-client-id-here
GMAIL_CLIENT_SECRET=your-client-secret-here
GMAIL_REFRESH_TOKEN=your-refresh-token-here
```

Then load the environment variables. If you have `direnv` installed:

```bash
direnv allow
```

Otherwise, you can manually source the variables:

```bash
export $(cat .env | grep -v '^#' | xargs)
```

## Step 7: Test the Connection

Start an IEx session and test the authentication:

```elixir
iex -S mix

# Create a new client (this happens automatically, no user interaction needed)
{:ok, client} = EmailAssistant.Gmail.Client.new()

# Check that you have an access token
client.access_token
```

If successful, you should see an access token string.

## Automatic Authentication

Once you have your refresh token configured in `.env`, the application will **automatically authenticate** to the Gmail API whenever you need it:

- No browser interaction required
- No manual OAuth steps needed
- Access tokens are automatically refreshed when they expire
- The refresh token is long-lived (typically 6 months)

This means your application can run fully autonomously and interact with Gmail without any human intervention.

## Troubleshooting

### "Missing Gmail API credentials"
Make sure all three environment variables are set correctly.

### "Failed to get access token"
- Check that your Client ID and Client Secret are correct
- Verify that your refresh token hasn't expired
- Make sure Gmail API is enabled in your Google Cloud project

### Error 403: access_denied
**This is the most common error!** It means:
1. Your email is not added as a test user in the OAuth consent screen
2. Go to Google Cloud Console → APIs & Services → OAuth consent screen
3. Add your email address under "Test users"
4. Try authenticating again

## Next Steps

Once authentication is working, you can implement email sending functionality. The client module is designed to be easily extended with additional Gmail API methods.
