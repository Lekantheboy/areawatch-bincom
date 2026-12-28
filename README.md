# AreaWatch

A small Cordova Android app for reporting and browsing community incidents. Created for the Bincom Mobile App Intern assessment.

## What it does

Users can register, sign in, publish incidents with a category, description, coordinates and a photo, browse the shared feed, filter by category, receive in-app updates while the app is open, and see their own reports. Location permission fills in the coordinates, which can be edited for reports elsewhere.

This is an assessment demo. The seeded incident is clearly labelled as a test. It is not an emergency dispatch service. The build does not support background push notifications.

## Architecture

`www/` contains the Cordova app. `worker/index.js` provides a free Cloudflare Worker API. D1 holds accounts, sessions, incidents and per-user notifications. KV stores uploaded photos. The app polls every 30 seconds while open. The Worker validates all writes, hashes passwords, and limits photos to 5 MB. The app re-encodes selected images before uploading to discard camera metadata.

The Worker and storage are independent of the election results app and all other existing projects.

## Build

`npm ci --ignore-scripts` then `npm run build:android` with Android SDK and JDK 17. The GitHub Actions workflow produces a debug APK using free standard runners. The APK contains the `www/` files and points at the live Worker through `www/config.js`.

## Testing

Verified with two independent test accounts. An incident from one account appeared in the shared feed and the other account's notifications, while the reporter had no self-notification. Photo upload and retrieval passed. The Cordova APK built successfully. Physical-device permission handling and background notifications have not been verified.

## Files

- `config.xml` Cordova app configuration
- `www/` app interface and logic
- `worker/index.js` API
- `worker-schema.sql` D1 schema
- `wrangler.toml` isolated Worker bindings
