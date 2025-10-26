# Troubleshooting: 403 access_denied Error

## Problem

When clicking "Connect with Gmail", you see:
```
Error 403: access_denied
```

## Root Cause

This error occurs when your email address is not added as a test user in the Google Cloud OAuth consent screen, OR the consent screen hasn't been saved properly.

## Solution - Step by Step

### 1. Access OAuth Consent Screen

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select your project
3. Navigate to: **APIs & Services** → **OAuth consent screen**
4. Make sure you're in the correct project

### 2. Add Your Email as a Test User

1. Scroll down to the **"Test users"** section
2. Click the **"+ ADD USERS"** button
3. Enter your **exact Google email address** that you'll use to authenticate
   - Example: `youremail@gmail.com`
4. Click **"ADD"**
5. Verify your email appears in the list

### 3. Verify Settings

Make sure:
- ✅ App name is filled in
- ✅ User support email is set
- ✅ Scopes include `https://mail.google.com/`
- ✅ Your email is in the Test users list
- ✅ You clicked "SAVE AND CONTINUE" after adding the test user

### 4. Save Everything

1. Click **"SAVE AND CONTINUE"** on each page
2. Go through ALL the steps until you're back at the dashboard
3. Make sure you see "Published" status (or at least no error messages)

### 5. Clear Your Browser and Try Again

1. Clear your browser cache or use an incognito window
2. Go back to `http://localhost:4000`
3. Click "Connect with Gmail"
4. Make sure you're signing in with the EXACT email you added as a test user

## Common Mistakes

❌ **Adding the wrong email** - Add the exact email you'll use to sign in
❌ **Not saving** - You must click "SAVE AND CONTINUE" on all pages
❌ **Skipping steps** - Complete the entire OAuth consent screen setup
❌ **Using a different Google account** - Use the exact email you added

## Alternative: Use OAuth Playground

If the in-app flow still doesn't work, you can get a refresh token using the OAuth Playground:

1. Go to https://developers.google.com/oauthplayground/
2. Click the gear icon (⚙️) in the top right
3. Check "Use your own OAuth credentials"
4. Enter your Client ID and Client Secret
5. In the left panel, expand "Gmail API v1"
6. Select `https://mail.google.com/` scope
7. Click "Authorize APIs"
8. Sign in with your Google account
9. Click "Exchange authorization code for tokens"
10. Copy the refresh token
11. Add it to your `.env` file

## Still Having Issues?

If you've followed all these steps and still get the error:

1. Double-check you're using the exact email address that appears in "Test users"
2. Make sure your OAuth client ID and secret in `.env` match what's in Google Cloud Console
3. Verify the redirect URI `http://localhost:4000/auth/gmail/callback` is in your OAuth credentials
4. Try clearing your browser cookies and cache
