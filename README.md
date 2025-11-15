# SVECW Events Management System

A modern, student-friendly event management platform for **Shri Vishnu Engineering College for Women**.

## Features

### For Students
- Browse upcoming campus events from various clubs (Dance, Podcast, Radio, Music, Sports, Cultural Events)
- View detailed event information including date, time, venue, and organizer contact
- Easy registration with custom forms
- Real-time notifications for new events
- Responsive design for mobile and desktop

### For Admins
- Create, edit, and delete events
- Manage multiple clubs and their events
- View all registrations for each event
- Export registration data as CSV
- Real-time updates when students register
- Track participant counts and capacity

## Tech Stack

- **Frontend**: React + TypeScript + Vite
- **Styling**: Tailwind CSS
- **Backend**: Supabase (PostgreSQL)
- **Authentication**: Supabase Auth
- **Real-time**: Supabase Realtime
- **Icons**: Lucide React

## Getting Started

### Prerequisites
- Node.js 18+
- A Supabase account

### Installation

1. Install dependencies:
```bash
npm install
```

2. The Supabase credentials are already configured in the `.env` file

3. Start the development server:
```bash
npm run dev
```

4. Build for production:
```bash
npm run build
```

## Usage

### First-Time Setup

1. **Register as Admin**:
   - Visit the registration page
   - Select "Admin" role
   - Complete the registration form

2. **Register as Student**:
   - Visit the registration page
   - Select "Student" role
   - Choose your branch (CSE, AIML, AIDS, IT, ECE, CIVIL, MECH)
   - Complete the registration form

3. **Login**:
   - Use your registered email and password
   - You'll be redirected to your role-specific dashboard

### Student Workflow

1. View all upcoming events on the dashboard
2. Click on any event to see detailed information
3. Fill out the registration form with your details
4. Receive confirmation and notifications for new events

### Admin Workflow

1. Click "Create Event" to add a new event
2. Fill in event details (title, description, club, date, time, venue, etc.)
3. Click on any event to view registered participants
4. Export registrations as CSV for offline use
5. Edit or delete events as needed

## Database Schema

The system uses the following main tables:

- **profiles**: User information (students and admins)
- **clubs**: College clubs and organizations
- **events**: Event details and metadata
- **event_registrations**: Student registrations for events
- **notifications**: Real-time event notifications

All tables have Row Level Security (RLS) enabled for data protection.

## Design Philosophy

- **Student-Friendly**: Clean, modern interface with intuitive navigation
- **Responsive**: Works seamlessly on mobile and desktop devices
- **Colorful**: Vibrant gradients using pink and orange tones
- **Fast**: Built with performance in mind using Vite and React
- **Secure**: Role-based access control and RLS policies

## Security Features

- Email/password authentication
- Role-based access control (Student vs Admin)
- Row Level Security on all database tables
- Protected API endpoints
- Input validation and sanitization

## Support

For issues or questions, contact the development team or raise an issue in the repository.

---

Built with care for SVECW students and administrators.
