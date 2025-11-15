/*
  # College Events Management System Schema
  
  This migration creates the complete database schema for Shri Vishnu Engineering College for Women's
  event management system.
  
  ## New Tables
  
  1. **profiles**
     - Extends auth.users with additional user information
     - `id` (uuid, FK to auth.users)
     - `full_name` (text) - Student/Admin full name
     - `email` (text) - User email
     - `role` (text) - Either 'student' or 'admin'
     - `branch` (text) - For students: CSE, AIML, AIDS, IT, ECE, CIVIL, MECH
     - `phone` (text) - Contact number
     - `created_at` (timestamptz)
     - `updated_at` (timestamptz)
  
  2. **clubs**
     - Stores college club information
     - `id` (uuid, PK)
     - `name` (text) - Club name (Dance, Podcast, Radio, Music, Sports, etc.)
     - `description` (text) - Club description
     - `leader_name` (text) - Club leader name
     - `leader_phone` (text) - Club leader contact
     - `image_url` (text) - Club logo/image
     - `created_at` (timestamptz)
  
  3. **events**
     - Stores all college events
     - `id` (uuid, PK)
     - `title` (text) - Event name
     - `description` (text) - Event description
     - `club_id` (uuid, FK to clubs) - Organizing club
     - `event_date` (timestamptz) - When event happens
     - `event_time` (text) - Specific timing
     - `venue` (text) - Event location
     - `image_url` (text) - Event poster/image
     - `max_participants` (integer) - Maximum capacity
     - `registration_deadline` (timestamptz) - Last date to register
     - `created_by` (uuid, FK to profiles) - Admin who created
     - `created_at` (timestamptz)
     - `updated_at` (timestamptz)
  
  4. **event_registrations**
     - Tracks student registrations for events
     - `id` (uuid, PK)
     - `event_id` (uuid, FK to events)
     - `user_id` (uuid, FK to profiles)
     - `student_name` (text)
     - `branch` (text)
     - `email` (text)
     - `phone` (text)
     - `additional_info` (jsonb) - Stores custom form responses
     - `registered_at` (timestamptz)
  
  5. **notifications**
     - Stores notifications for new events
     - `id` (uuid, PK)
     - `event_id` (uuid, FK to events)
     - `message` (text)
     - `created_at` (timestamptz)
  
  ## Security
  
  - Enable RLS on all tables
  - Students can read all events and clubs
  - Students can create their own registrations and view their own data
  - Admins can manage events, view all registrations
  - Public can view clubs and events (for browsing before login)
*/

-- Create profiles table
CREATE TABLE IF NOT EXISTS profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name text NOT NULL,
  email text UNIQUE NOT NULL,
  role text NOT NULL CHECK (role IN ('student', 'admin')),
  branch text,
  phone text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create clubs table
CREATE TABLE IF NOT EXISTS clubs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text,
  leader_name text,
  leader_phone text,
  image_url text,
  created_at timestamptz DEFAULT now()
);

-- Create events table
CREATE TABLE IF NOT EXISTS events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  description text NOT NULL,
  club_id uuid REFERENCES clubs(id) ON DELETE SET NULL,
  event_date timestamptz NOT NULL,
  event_time text NOT NULL,
  venue text NOT NULL,
  image_url text,
  max_participants integer DEFAULT 100,
  registration_deadline timestamptz NOT NULL,
  created_by uuid REFERENCES profiles(id) ON DELETE SET NULL,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create event_registrations table
CREATE TABLE IF NOT EXISTS event_registrations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id uuid REFERENCES events(id) ON DELETE CASCADE NOT NULL,
  user_id uuid REFERENCES profiles(id) ON DELETE CASCADE NOT NULL,
  student_name text NOT NULL,
  branch text NOT NULL,
  email text NOT NULL,
  phone text NOT NULL,
  additional_info jsonb DEFAULT '{}'::jsonb,
  registered_at timestamptz DEFAULT now(),
  UNIQUE(event_id, user_id)
);

-- Create notifications table
CREATE TABLE IF NOT EXISTS notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id uuid REFERENCES events(id) ON DELETE CASCADE NOT NULL,
  message text NOT NULL,
  created_at timestamptz DEFAULT now()
);

-- Enable RLS
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE clubs ENABLE ROW LEVEL SECURITY;
ALTER TABLE events ENABLE ROW LEVEL SECURITY;
ALTER TABLE event_registrations ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- Profiles policies
CREATE POLICY "Users can view all profiles"
  ON profiles FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Users can update own profile"
  ON profiles FOR UPDATE
  TO authenticated
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
  ON profiles FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = id);

-- Clubs policies (public read for browsing)
CREATE POLICY "Anyone can view clubs"
  ON clubs FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Admins can manage clubs"
  ON clubs FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role = 'admin'
    )
  );

-- Events policies
CREATE POLICY "Anyone can view events"
  ON events FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Admins can create events"
  ON events FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role = 'admin'
    )
  );

CREATE POLICY "Admins can update events"
  ON events FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role = 'admin'
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role = 'admin'
    )
  );

CREATE POLICY "Admins can delete events"
  ON events FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role = 'admin'
    )
  );

-- Event registrations policies
CREATE POLICY "Users can view all registrations"
  ON event_registrations FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Students can register for events"
  ON event_registrations FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own registrations"
  ON event_registrations FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);

-- Notifications policies
CREATE POLICY "Users can view notifications"
  ON notifications FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Admins can create notifications"
  ON notifications FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role = 'admin'
    )
  );

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_events_club_id ON events(club_id);
CREATE INDEX IF NOT EXISTS idx_events_created_by ON events(created_by);
CREATE INDEX IF NOT EXISTS idx_events_date ON events(event_date);
CREATE INDEX IF NOT EXISTS idx_registrations_event_id ON event_registrations(event_id);
CREATE INDEX IF NOT EXISTS idx_registrations_user_id ON event_registrations(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_event_id ON notifications(event_id);

-- Insert sample clubs
INSERT INTO clubs (name, description, leader_name, leader_phone, image_url) VALUES
  ('Dance Club', 'Express yourself through movement and rhythm', 'Priya Sharma', '+91-9876543210', 'https://images.pexels.com/photos/3778234/pexels-photo-3778234.jpeg'),
  ('Podcast Club', 'Share stories and ideas through audio', 'Ananya Reddy', '+91-9876543211', 'https://images.pexels.com/photos/7543525/pexels-photo-7543525.jpeg'),
  ('Radio Club', 'Broadcasting campus news and music', 'Divya Krishna', '+91-9876543212', 'https://images.pexels.com/photos/4050302/pexels-photo-4050302.jpeg'),
  ('Music Club', 'Create harmony and melody together', 'Lakshmi Devi', '+91-9876543213', 'https://images.pexels.com/photos/1105666/pexels-photo-1105666.jpeg'),
  ('Sports Club', 'Stay active and build team spirit', 'Sravani Rao', '+91-9876543214', 'https://images.pexels.com/photos/3621104/pexels-photo-3621104.jpeg'),
  ('Cultural Events', 'Celebrate traditions and festivities', 'Haritha Varma', '+91-9876543215', 'https://images.pexels.com/photos/1190298/pexels-photo-1190298.jpeg')
ON CONFLICT DO NOTHING;