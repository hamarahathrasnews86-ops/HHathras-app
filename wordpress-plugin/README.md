# WordPress news push setup

This small plugin sends one FCM notification when a WordPress `post` first becomes public. Editing an already published post does not send another alert. The mobile app subscribes to the `hamara_hathras_news` topic when readers enable notifications.

## Configure securely

1. In Firebase, enable the Firebase Cloud Messaging API and create a service account with permission to send Firebase Cloud Messaging messages.
2. Put the service-account JSON file **outside the public web root** on the WordPress server. Do not put it in the plugin folder, Git, or the mobile app.
3. Add this to `wp-config.php`, pointing to that protected server-side file:

   ```php
   define( 'HH_FIREBASE_SERVICE_ACCOUNT_FILE', '/secure/path/firebase-service-account.json' );
   ```

4. Upload the `hamara-hathras-news-push` folder (the folder containing `hamara-hathras-news-push.php`) to `wp-content/plugins/`, then activate **Hamara Hathras News Push Notifications** in WordPress → Plugins.
5. In the app, open Settings and turn on news notifications. Allow notification permission on the device.
6. Publish a brand-new post. The plugin does not send another alert when an already-published post is edited.
7. If no alert arrives, check `wp-content/debug.log` on the server if `WP_DEBUG` is enabled. The log now includes Firebase's error message for rejected sends. It never logs the private key or access token.

The Android and iOS client app configurations must use the same Firebase project as the service-account JSON. For iOS, an APNs authentication key must be uploaded to Firebase and Push Notifications enabled for the Apple app identifier. The app code cannot send WordPress publish alerts unless the plugin is installed and its server credential is readable.
