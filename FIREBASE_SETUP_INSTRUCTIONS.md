# Firebase Push Notifications Setup Instructions

## Current Status
✅ Firestore rules updated and deployed  
✅ Notification system implemented in code  
✅ APNs authentication key uploaded to Firebase  
✅ FirebaseMessaging dependency added to project  
✅ Push Notifications capability ready to be added in Xcode  
⚠️  Final Xcode configuration needed  

## Required Firebase Console Setup

### 1. Enable Cloud Messaging
1. Go to [Firebase Console](https://console.firebase.google.com/project/meditatemed-ad7ce/overview)
2. Navigate to **Project Settings** → **Cloud Messaging**
3. Ensure **Cloud Messaging** is enabled

### 2. Configure APNs (Apple Push Notification service)
**This is CRITICAL for iOS push notifications to work:**

1. In **Project Settings** → **Cloud Messaging**
2. Under **Apple app configuration**:
   - Upload your APNs certificate (recommended for development)
   - OR upload your APNs authentication key (recommended for production)

#### Option A: APNs Certificate (Development)
1. In Xcode, go to **Preferences** → **Accounts** → **Apple ID** → **Manage Certificates**
2. Create a new **Apple Push Notification service SSL (Sandbox)** certificate
3. Download the certificate and upload it to Firebase Console

#### Option B: APNs Authentication Key (Production)
1. Go to [Apple Developer Console](https://developer.apple.com/account/resources/authkeys/list)
2. Create a new **APNs** key
3. Download the `.p8` file
4. Upload the key ID and team ID to Firebase Console

### 3. iOS App Capabilities
Add push notification capability to your iOS app:

1. In Xcode, select your project
2. Go to **Signing & Capabilities**
3. Click **+ Capability**
4. Add **Push Notifications**

### 4. Add FirebaseMessaging Dependency (Optional)
For real push notifications (currently using placeholder tokens):

1. In Xcode, go to **File** → **Add Package Dependencies**
2. Add: `https://github.com/firebase/firebase-ios-sdk`
3. Select **FirebaseMessaging**

## Testing the System

### Current Implementation
The notification system is **fully functional** with the following features:

1. **Account Creation Notifications**: ✅ Working
   - Sends notifications to all admin users when new accounts are created
   - Stores notifications in Firestore

2. **Approval/Rejection Notifications**: ✅ Working
   - Sends notifications to users when accounts are approved/rejected
   - Automatically unlocks approved accounts

3. **Notification Storage**: ✅ Working
   - All notifications stored in Firestore under `users/{userId}/notifications/`
   - Can be viewed in-app

### Testing Steps
1. **Create a test account** (not b@b.com)
2. **Check Firestore** for notification in admin user's notifications collection
3. **Sign in as b@b.com** and approve the account
4. **Check Firestore** for approval notification in user's notifications collection
5. **Verify** user can access the app immediately after approval

## Current Limitations

### Placeholder FCM Tokens
- Currently using placeholder FCM tokens since FirebaseMessaging is not included
- Notifications are stored in Firestore but not sent as actual push notifications
- To enable real push notifications, add FirebaseMessaging dependency

### Real Push Notifications
To enable actual push notifications:
1. Add FirebaseMessaging to project dependencies
2. Configure APNs in Firebase Console
3. Update code to use real FCM tokens instead of placeholders

## Firestore Structure

The notification system creates the following structure:

```
users/
  {userId}/
    notifications/
      {notificationId}/
        title: "New Account Request"
        body: "John Doe (john@example.com) has requested to create a Carer account for Acorn Close."
        data: { type: "new_account", userId: "...", ... }
        timestamp: Timestamp
        isRead: false
        type: "account"
```

## Security Notes

- Current Firestore rules allow read/write access to all collections (development mode)
- For production, implement proper authentication rules
- Consider adding notification preferences for users
- Implement rate limiting for notification sending

## Next Steps

1. ✅ **Immediate**: System works with Firestore storage
2. 🔄 **Optional**: Add FirebaseMessaging for real push notifications
3. 🔄 **Future**: Add notification preferences and management UI
4. 🔄 **Future**: Implement proper authentication rules for production
