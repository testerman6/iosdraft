# Firebase In-App Messaging Fix

## Issue
The app is showing Firebase In-App Messaging API 403 errors because the service is not enabled in the Firebase console, but it's not being used in the app.

## Solution
Remove the FirebaseInAppMessaging-Beta dependency from the project since it's not being used.

## Steps to Fix

### Option 1: Remove Dependency (Recommended)
1. Open the project in Xcode
2. Select the project in the navigator
3. Go to the target's "Frameworks, Libraries, and Embedded Content" section
4. Find "FirebaseInAppMessaging-Beta" and remove it
5. Clean and rebuild the project

### Option 2: Enable API in Firebase Console
1. Go to [Google Cloud Console](https://console.developers.google.com/apis/api/firebaseinappmessaging.googleapis.com/overview?project=479041760853)
2. Enable the Firebase In-App Messaging API
3. Wait a few minutes for changes to propagate

## Recommendation
Since In-App Messaging is not being used in the app, removing the dependency (Option 1) is the best approach as it will eliminate the error and reduce the app size.
