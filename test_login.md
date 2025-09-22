# Login Test Instructions

## What was fixed:

1. **Admin Account Creation**: Modified `createInitialAdminAccount()` to handle cases where Firebase Auth user exists but Firestore document is missing
2. **Recovery Mechanism**: Added `recoverMissingUserDocument()` to automatically create missing user documents during login
3. **Debug Tools**: Added `forceRecreateAdminAccount()` method and debug button in login view
4. **Pre-filled Email**: Login form now pre-fills with admin email for easier testing

## Test Steps:

1. **Launch the app** - The app should now be running on iPhone 16 simulator
2. **Check Login Screen** - Email should be pre-filled with "bradleylmansell@gmail.com"
3. **Enter Password** - Use "password" as the password
4. **Click Sign In** - Should either:
   - Successfully log in (if admin account exists)
   - Show "User profile not found" error with "Fix Admin Account" button
5. **If Error Occurs** - Click "Fix Admin Account" button to recreate the admin account
6. **Retry Login** - After clicking fix button, try signing in again

## Expected Behavior:

- **First Run**: May show "User profile not found" error, but "Fix Admin Account" button should appear
- **After Fix**: Should successfully log in and access the main app
- **Subsequent Logins**: Should work normally without errors

## Console Logs to Watch For:

- "Firebase Auth user already exists, creating missing Firestore document"
- "Recovering missing admin user document"
- "Initial admin account created successfully!"
- "Admin account already exists in Firestore"

## Troubleshooting:

If login still fails:
1. Check network connectivity
2. Verify Firebase configuration
3. Check console logs for specific error messages
4. Try the "Fix Admin Account" button multiple times if needed

The fixes address the core issue where Firebase Authentication succeeds but the Firestore user document is missing, which was causing the "User profile not found" error.
