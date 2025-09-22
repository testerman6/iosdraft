# B@B.com Admin Account Setup

## Overview

The email address `b@b.com` has been configured as a special admin account that bypasses the normal admin verification process. This allows you to create the first admin account without needing an existing admin to verify it.

## How It Works

When you sign up with the email `b@b.com`, the system automatically:

1. **Sets the role to Admin** - Regardless of what role you select during signup
2. **Auto-approves the account** - Sets `verificationStatus` to `approved`
3. **Bypasses family approval** - Sets `familyApprovalStatus` to `notRequired`
4. **Grants immediate access** - The account can access the app immediately without waiting for verification

## Usage Instructions

### Creating the Admin Account

1. **Open the app** and go to the authentication screen
2. **Click "Create Account"** (not "Create Admin Account")
3. **Fill in the form** with:
   - **Email**: `b@b.com` (case insensitive)
   - **Password**: Choose a secure password
   - **First Name**: Your first name
   - **Last Name**: Your last name
   - **Role**: Any role (will be overridden to Admin)
   - **Care Home**: Select your care home
4. **Submit the form** - The account will be created as an admin automatically

### Logging In

1. **Use the regular sign-in process**
2. **Enter email**: `b@b.com`
3. **Enter password**: The password you set during account creation
4. **Sign in** - You'll have immediate access to all admin features

## Technical Details

### Code Changes Made

The following changes were implemented in `AuthenticationService.swift`:

1. **Sign-up Method**: Added special handling for `b@b.com` email
2. **Access Control**: Updated `canAccessApp` to always allow `b@b.com`
3. **Admin Check**: Updated `isAdmin` to always return true for `b@b.com`
4. **Verification Check**: Updated `isVerified` to always return true for `b@b.com`

### Security Considerations

- The `b@b.com` email is hardcoded in the application
- This is intended for initial setup only
- In production, consider using a more secure method for the initial admin account
- The email is case-insensitive for user convenience

## Testing

A unit test has been added to verify the special email handling:

```swift
@Test func testSpecialAdminEmailHandling() async throws {
    let authService = await AuthenticationService.shared
    
    // Test case sensitivity
    #expect(authService.isSpecialAdminEmail("b@b.com"))
    #expect(authService.isSpecialAdminEmail("B@B.COM"))
    #expect(authService.isSpecialAdminEmail("B@b.Com"))
    
    // Test that other emails are not special
    #expect(!authService.isSpecialAdminEmail("admin@example.com"))
    #expect(!authService.isSpecialAdminEmail("user@b.com"))
    #expect(!authService.isSpecialAdminEmail("b@b.co.uk"))
}
```

## Troubleshooting

If you encounter issues:

1. **Check email spelling** - Make sure it's exactly `b@b.com`
2. **Case sensitivity** - The email is case-insensitive, so `B@B.COM` works too
3. **Network connectivity** - Ensure you have internet connection for Firebase
4. **Firebase configuration** - Verify Firebase is properly configured

## Next Steps

After creating your admin account with `b@b.com`:

1. **Create additional admin accounts** using the "Create Admin Account" feature
2. **Set up your care home** with proper staff and residents
3. **Configure system settings** as needed
4. **Remove or secure the b@b.com account** if desired (though it can remain as a backup admin)

---

**Note**: This special handling is designed to solve the chicken-and-egg problem of needing an admin to verify the first admin account. Once you have other admin accounts set up, you can use the normal admin verification process for all future accounts.
