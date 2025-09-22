# Push Notification System for Account Management

## Overview

The PrimeLife360 iOS app now includes a comprehensive push notification system that automatically notifies administrators when new accounts are created and notifies users when their accounts are approved or rejected.

## Features Implemented

### 1. New Account Creation Notifications
- **Trigger**: When a user creates a new account (except b@b.com)
- **Recipients**: All admin users and b@b.com
- **Message**: "New Account Request - [User Name] ([email]) has requested to create a [role] account for [care home]."

### 2. Account Approval Notifications
- **Trigger**: When an admin approves a user account
- **Recipients**: The approved user
- **Message**: "Account Approved - Your account has been approved by [admin name]. You can now access the PrimeLife360 app."

### 3. Account Rejection Notifications
- **Trigger**: When an admin rejects a user account
- **Recipients**: The rejected user
- **Message**: "Account Request Declined - Your account request has been declined by [admin name]. Please contact support for more information."

### 4. Automatic Account Unlocking
- **Trigger**: When an account is approved
- **Action**: User can immediately access the app without needing to sign out and back in
- **Implementation**: The user's profile is refreshed automatically to reflect the new verification status

## Technical Implementation

### Files Modified

1. **NotificationService.swift**
   - Added Firebase push notification methods
   - Implemented admin user discovery
   - Added FCM token management
   - Created notification storage in Firestore

2. **AuthenticationService.swift**
   - Integrated push notifications into sign-up process
   - Added notifications to approval/rejection methods
   - Implemented FCM token setup for users
   - Added automatic profile refresh for approved users

3. **UserModels.swift**
   - Added "Account" notification type
   - Added appropriate icons and colors for account notifications

### Key Methods

#### NotificationService
- `sendNewAccountNotification(userProfile:)` - Notifies admins of new account requests
- `sendAccountApprovedNotification(userProfile:, approvedBy:)` - Notifies user of approval
- `sendAccountRejectedNotification(userProfile:, rejectedBy:)` - Notifies user of rejection
- `storeFCMToken(for:, token:)` - Stores FCM tokens for push notifications

#### AuthenticationService
- `setupFCMToken(for:)` - Sets up FCM token when user signs in
- Enhanced `approveUser()` and `rejectUser()` methods with notifications
- Automatic profile refresh for immediate access after approval

## How It Works

### Account Creation Flow
1. User creates account through ProfessionalSignUpView
2. Account is created with `verificationStatus = .pending`
3. Push notification is sent to all admin users
4. User sees "Verification Pending" screen

### Admin Approval Flow
1. Admin views pending accounts in AccountVerificationView
2. Admin clicks "Approve" or "Reject"
3. User's status is updated in Firestore
4. Push notification is sent to the user
5. If approved, user's local profile is refreshed for immediate access

### FCM Token Management
1. When user signs in, FCM token is automatically generated
2. Token is stored in Firestore linked to user's account
3. Notifications are sent using stored tokens
4. Notifications are also stored in user's Firestore notifications collection

## Admin Interface

The existing `AccountVerificationView` provides a comprehensive admin interface with:
- List of all pending users
- Search and filter functionality
- Approve/Reject buttons
- User detail views
- Family approval management

## Testing

### To Test the System:

1. **Create a new account** (not b@b.com):
   - Go to sign-up screen
   - Fill in details and create account
   - Check that admin receives notification

2. **Approve the account**:
   - Sign in as b@b.com admin
   - Go to Account Verification
   - Find the pending user and click "Approve"
   - Check that user receives approval notification
   - Verify user can access app immediately

3. **Test rejection**:
   - Create another test account
   - Reject it as admin
   - Check that user receives rejection notification

## Security Considerations

- Only admin users can approve/reject accounts
- b@b.com is automatically included in admin notifications
- FCM tokens are securely stored in Firestore
- All notifications include relevant user and admin information

## Current Implementation Notes

### FCM Token Management
- Currently uses placeholder FCM tokens since FirebaseMessaging is not included in the project dependencies
- In a production environment, you would need to add FirebaseMessaging to the project and implement real FCM token generation
- The notification system stores notifications in Firestore for users to see in-app

### Notification Storage
- All notifications are stored in Firestore under each user's `notifications` collection
- This provides a backup mechanism and allows users to view notification history in the app
- Notifications include metadata like type, timestamp, and related entity information

## Future Enhancements

- Add FirebaseMessaging dependency for real push notifications
- Email notifications as backup
- Notification preferences for users
- Push notification history and management UI
- Batch approval/rejection functionality
- Real-time notification updates using Firestore listeners
