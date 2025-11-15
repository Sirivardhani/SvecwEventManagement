import { createClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY;

if (!supabaseUrl || !supabaseAnonKey) {
  throw new Error('Missing Supabase environment variables');
}

export const supabase = createClient(supabaseUrl, supabaseAnonKey);

export type Profile = {
  id: string;
  full_name: string;
  email: string;
  role: 'student' | 'admin';
  branch?: string;
  phone?: string;
  created_at: string;
  updated_at: string;
};

export type Club = {
  id: string;
  name: string;
  description: string;
  leader_name: string;
  leader_phone: string;
  image_url: string;
  created_at: string;
};

export type Event = {
  id: string;
  title: string;
  description: string;
  club_id: string;
  event_date: string;
  event_time: string;
  venue: string;
  image_url: string;
  max_participants: number;
  registration_deadline: string;
  created_by: string;
  created_at: string;
  updated_at: string;
  clubs?: Club;
};

export type EventRegistration = {
  id: string;
  event_id: string;
  user_id: string;
  student_name: string;
  branch: string;
  email: string;
  phone: string;
  additional_info: Record<string, string>;
  registered_at: string;
};

export type Notification = {
  id: string;
  event_id: string;
  message: string;
  created_at: string;
};
