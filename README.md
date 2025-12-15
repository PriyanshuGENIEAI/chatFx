# ChatFx

ChatFx is a web-based chat application with built-in video conferencing capabilities. It supports many of the features you'd expect, including:

- Multiple rooms, with access controls
- Direct messages
- File attachments with previews
- Search
- Notifications (via Web Push)
- @mentions
- API, with support for bot integrations
- **Video Conferencing** with Jitsi Meet integration

## Video Conferencing Feature

The video conferencing feature allows users to start and join video calls directly from chat rooms. This feature is integrated using Jitsi Meet, an open-source video conferencing solution.

### Key Components

1. **VideoCallsController**: Handles the creation and management of video call rooms.
2. **Health Check Endpoint**: Added to monitor database connectivity.
3. **Database Connection Management**: Ensures stable database connections.

### Setup and Configuration

1. **Database Configuration**:
   - The application uses SQLite3 as the default database.
   - Database files are stored in `storage/db/`.
   - Production database: `storage/db/production.sqlite3`

2. **Environment Variables**:
   - `DISABLE_SSL`: Set to `true` for development to serve over HTTP.
   - `SECRET_KEY_BASE`: Required for production, generate using `openssl rand -hex 64`.

3. **Health Check Endpoint**:
   - Accessible at `/health` to verify database connectivity.
   - Returns "Database is connected." or "Database is not connected." with an appropriate HTTP status.

### Recent Fixes and Improvements

1. **Database Connection Stability**:
   - Added `ensure_database_connection` before_action in `ApplicationController` to verify and re-establish database connections.
   - Added detailed logging for database connection status in the `VideoCallsController`.

2. **Authentication**:
   - Added `before_action :require_login` to `VideoCallsController` to ensure only authenticated users can access video calls.
   - This prevents "Room not found" errors when users are not logged in.

3. **Error Handling**:
   - Improved error messages and logging for better debugging.
   - Added checks for `nil` room objects to prevent crashes.

### Known Issues

- The video conferencing feature may show a "Database is not connected" error if the database connection is lost. The application will attempt to reconnect automatically.
- Ensure the Jitsi Meet server is properly configured and accessible if using a custom instance.

### Future Enhancements

1. **Jitsi Meet Integration**:
   - Integrate with a local Jitsi Meet instance for better control and customization.
   - Add support for custom Jitsi domains and configurations.

2. **Room Management**:
   - Implement room persistence for recurring meetings.
   - Add participant management and moderation features.

3. **Performance**:
   - Optimize database queries for better performance with large numbers of rooms and users.
   - Implement caching for frequently accessed data.

## Deploying with Docker

ChatFx's Docker image contains everything needed for a fully-functional,
single-machine deployment. This includes the web app, background jobs, caching,
file serving, and SSL.

To persist storage of the database and file attachments, map a volume to `/rails/storage`.

To configure additional features, you can set the following environment variables:

- `SSL_DOMAIN` - enable automatic SSL via Let's Encrypt for the given domain name
- `DISABLE_SSL` - alternatively, set `DISABLE_SSL` to serve over plain HTTP
- `VAPID_PUBLIC_KEY`/`VAPID_PRIVATE_KEY` - set these to a valid keypair to
  allow sending Web Push notifications. You can generate a new keypair by running
  `/script/admin/create-vapid-key`
- `SENTRY_DSN` - to enable error reporting to sentry in production, supply your
  DSN here

For example:

    docker build -t campfire .

    docker run \
      --publish 80:80 --publish 443:443 \
      --restart unless-stopped \
      --volume campfire:/rails/storage \
      --env SECRET_KEY_BASE=$YOUR_SECRET_KEY_BASE \
      --env VAPID_PUBLIC_KEY=$YOUR_PUBLIC_KEY \
      --env VAPID_PRIVATE_KEY=$YOUR_PRIVATE_KEY \
      --env TLS_DOMAIN=chat.example.com \
      campfire

## Running in development

    bin/setup
    bin/rails server

## Worth Noting

When you start ChatFx for the first time, you’ll be guided through
creating an admin account.
The email address of this admin account will be shown on the login page
so that people who forget their password know who to contact for help.
(You can change this email later in the settings)

ChatFx is single-tenant: any rooms designated "public" will be accessible by
all users in the system. To support entirely distinct groups of customers, you
would deploy multiple instances of the application.
