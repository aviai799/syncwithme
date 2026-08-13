# SyncWithMe 🎵💬

> **Your music. Your friends. Together.**

SyncWithMe is a production-ready, Android-first mobile application built with Flutter and Supabase. It allows users to play locally stored music files on their device while synchronizing playback state, queue, and metadata with friends in real-time, along with private text messaging and voice notes.

---

## 1. Project Overview

SyncWithMe follows a strict privacy-first architecture:
* **Audio files never leave the user's device.**
* The backend synchronizes only metadata, deterministic song hashes, playback state (position, play/pause state), user profiles, messages, and listening sessions.

---

## 2. Requirements

* **Flutter SDK**: `>= 3.0.0`
* **Dart SDK**: `>= 3.0.0`
* **Android SDK**: API Level 21+ (Android 5.0+), Target SDK 34 (Android 14)
* **Supabase Project**: Supabase URL and Anon Key for backend integration

---

## 3. Flutter & Environment Installation

1. Install Flutter SDK from [flutter.dev](https://flutter.dev/docs/get-started/install).
2. Verify Flutter installation:
   ```bash
   flutter doctor
   ```
3. Clone the repository and navigate into the directory:
   ```bash
   cd sync_with_me
   ```
4. Install package dependencies:
   ```bash
   flutter pub get
   ```

---

## 4. Android Setup

The application is configured for Android background audio playback, lock screen media notifications, and storage permissions:
* Audio permission: `android.permission.READ_MEDIA_AUDIO` / `READ_EXTERNAL_STORAGE`
* Background service: `com.ryanheise.audioservice.AudioService` with `foregroundServiceType="mediaPlayback"`
* Permissions for wake lock, internet, and microphone recording are defined in `android/app/src/main/AndroidManifest.xml`.

---

## 5. Supabase Setup & Configuration

1. Create a project at [supabase.com](https://supabase.com).
2. Copy `.env.example` to `.env`:
   ```bash
   cp .env.example .env
   ```
3. Fill in your project credentials:
   ```env
   SUPABASE_URL=https://your-project.supabase.co
   SUPABASE_ANON_KEY=your-anon-key
   ```

---

## 6. Database Migrations

Run the SQL migration script in your Supabase SQL Editor to construct all database tables:

```sql
-- Profiles Table
CREATE TABLE profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username TEXT UNIQUE NOT NULL,
  display_name TEXT NOT NULL,
  avatar_url TEXT,
  bio TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  last_seen TIMESTAMPTZ DEFAULT NOW(),
  online_status BOOLEAN DEFAULT TRUE,
  privacy_settings JSONB DEFAULT '{}'::jsonb
);

-- Devices Registry
CREATE TABLE devices (
  id TEXT PRIMARY KEY,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  device_name TEXT NOT NULL,
  platform TEXT NOT NULL,
  last_seen TIMESTAMPTZ DEFAULT NOW(),
  is_online BOOLEAN DEFAULT TRUE,
  current_track_id TEXT,
  current_position_ms INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Playlists Table
CREATE TABLE playlists (
  id TEXT PRIMARY KEY,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  description TEXT,
  artwork_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Playlist Songs Table
CREATE TABLE playlist_songs (
  playlist_id TEXT REFERENCES playlists(id) ON DELETE CASCADE,
  local_song_id TEXT NOT NULL,
  position INT NOT NULL,
  PRIMARY KEY (playlist_id, local_song_id)
);

-- Friendships Table
CREATE TABLE friendships (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  requester_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  recipient_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  status TEXT NOT NULL, -- 'pending', 'accepted', 'blocked'
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Conversations Table
CREATE TABLE conversations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE conversation_members (
  conversation_id UUID REFERENCES conversations(id) ON DELETE CASCADE,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  PRIMARY KEY (conversation_id, user_id)
);

-- Messages Table
CREATE TABLE messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  conversation_id UUID REFERENCES conversations(id) ON DELETE CASCADE,
  sender_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  message_type TEXT NOT NULL, -- 'text', 'voice'
  text TEXT,
  voice_storage_path TEXT,
  voice_duration INT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  delivered_at TIMESTAMPTZ,
  read_at TIMESTAMPTZ,
  deleted_at TIMESTAMPTZ
);

-- Listening Sessions Table
CREATE TABLE listening_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  host_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  current_track_id TEXT,
  current_position_ms INT DEFAULT 0,
  is_playing BOOLEAN DEFAULT FALSE,
  server_timestamp BIGINT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  ended_at TIMESTAMPTZ
);

CREATE TABLE listening_session_members (
  session_id UUID REFERENCES listening_sessions(id) ON DELETE CASCADE,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  role TEXT DEFAULT 'guest',
  joined_at TIMESTAMPTZ DEFAULT NOW(),
  PRIMARY KEY (session_id, user_id)
);
```

---

## 7. Row Level Security (RLS) Configuration

Enable RLS on tables to ensure users only access authorized data:

```sql
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE devices ENABLE ROW LEVEL SECURITY;
ALTER TABLE playlists ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE listening_sessions ENABLE ROW LEVEL SECURITY;

-- Profiles Policy
CREATE POLICY "Public profiles visible" ON profiles FOR SELECT USING (true);
CREATE POLICY "Users can update own profile" ON profiles FOR UPDATE USING (auth.uid() = id);

-- Messages Policy
CREATE POLICY "Users access own messages" ON messages FOR ALL USING (
  EXISTS (
    SELECT 1 FROM conversation_members
    WHERE conversation_members.conversation_id = messages.conversation_id
    AND conversation_members.user_id = auth.uid()
  )
);
```

---

## 8. Storage Configuration

1. In Supabase Storage, create a bucket named `voice_messages` (Private).
2. Set bucket size limit to `10MB` and allowed MIME types to `audio/m4a`, `audio/mp3`, `audio/aac`.

---

## 9. Push Notification Configuration

Firebase Cloud Messaging (FCM) is used for background notifications:
1. Register Android app `com.syncwithme.app` in Firebase Console.
2. Download `google-services.json` into `android/app/`.

---

## 10. Environment Variables

* `SUPABASE_URL`: Supabase project API endpoint.
* `SUPABASE_ANON_KEY`: Supabase anon/public API key.
* `DEMO_MODE`: Enable sample audio fallback mode for testing without local audio files.

---

## 11. Running Locally

To run the application on an Android device or emulator:
```bash
flutter run
```

---

## 12. Running Unit Tests

Run unit tests for song matching, hash generation, and playback drift synchronization:
```bash
flutter test
```

---

## 13. Building Debug APK

```bash
flutter build apk --debug
```

---

## 14. Building Release Version

```bash
flutter build apk --release
```

---

## 15. Troubleshooting

* **Permission Denied for Audio**: Ensure `READ_MEDIA_AUDIO` is granted on Android 13+ or `READ_EXTERNAL_STORAGE` on older versions.
* **Song Unavailable on Device**: This indicates guest does not have a matching song file locally. Use "Choose Another Song" or "Skip".
* **Mock Fallback Mode Active**: If Supabase credentials are missing or unconfigured, the app operates in dev fallback mode using local storage.
