# OcuNova Database Setup Guide

This guide explains how to set up the Supabase database for the OcuNova eye disease detection application.

## Prerequisites

1. Create a Supabase project at [supabase.com](https://supabase.com)
2. Note down your project URL and anon key
3. Set up environment variables in your Next.js project:
   ```
   NEXT_PUBLIC_SUPABASE_URL=your_supabase_url
   NEXT_PUBLIC_SUPABASE_ANON_KEY=your_supabase_anon_key
   ```

## Database Schema Overview

The database consists of the following main tables:

- **profiles**: User profiles linked to Supabase Auth
- **detection_history**: Eye disease detection results
- **doctor_profiles**: Additional information for doctors
- **appointments**: Doctor consultation appointments
- **notifications**: User notifications
- **analytics**: Usage analytics (service role only)
- **disease_statistics**: Aggregated disease detection statistics
- **user_activity_log**: User activity tracking

## Setup Instructions

### Option 1: Run Scripts Individually

1. Open your Supabase project dashboard
2. Go to the SQL Editor
3. Run the scripts in this order:

   ```sql
   -- 001_create_profiles.sql
   -- 002_create_detection_history.sql (or 004_enhanced_detection_history.sql)
   -- 003_profile_trigger.sql
   -- 005_user_roles_and_doctors.sql
   -- 006_appointments_and_notifications.sql
   -- 007_analytics_and_statistics.sql
   -- 008_views_and_functions.sql
   ```

### Option 2: Use Master Script

Run `000_master_setup.sql` which includes instructions and sample data.

## Key Features

### Row Level Security (RLS)

All tables have RLS enabled with appropriate policies:
- Users can only access their own data
- Doctors can access patient data for assigned appointments
- Admins have full access

### User Roles

- **patient**: Regular users (default)
- **doctor**: Medical professionals
- **admin**: System administrators

### Enhanced Detection History

The enhanced detection history table includes:
- Confidence scores
- Multiple possible conditions
- Doctor verification status
- Follow-up recommendations
- Image metadata

### Analytics & Statistics

- Automatic disease statistics updates
- User activity logging
- Appointment tracking
- Performance monitoring

## Useful Views

- `user_dashboard`: User statistics and recent activity
- `doctor_dashboard`: Doctor statistics and appointments
- `recent_detections`: Latest detection results with user info

## Functions

- `get_user_detection_stats()`: Get comprehensive user statistics
- `check_appointment_conflict()`: Prevent double-booking
- `create_notification()`: Send notifications to users
- `get_available_slots()`: Find available appointment times
- `log_user_activity()`: Track user actions

## Sample Data

After setup, you can add sample data:

```sql
-- Add disease statistics
INSERT INTO public.disease_statistics (disease_name, total_detections, average_confidence)
VALUES ('Normal', 0, 0.85), ('Cataract', 0, 0.78), ('Glaucoma', 0, 0.82);

-- Create admin user (after creating user in Auth)
UPDATE public.profiles SET role = 'admin' WHERE email = 'admin@ocunova.com';
```

## Monitoring Queries

```sql
-- Total users
SELECT COUNT(*) FROM auth.users;

-- Disease distribution
SELECT detected_condition, COUNT(*)
FROM public.detection_history
GROUP BY detected_condition
ORDER BY COUNT DESC;

-- Recent activity
SELECT dh.detected_condition, dh.created_at, p.full_name
FROM public.detection_history dh
JOIN public.profiles p ON dh.user_id = p.id
ORDER BY dh.created_at DESC
LIMIT 10;
```

## Maintenance

- Clean up old notifications: Delete records older than 30 days
- Archive old analytics: Move data older than 90 days to cold storage
- Update statistics: Run monthly aggregation functions

## Security Notes

- All tables use RLS
- Sensitive operations require service role
- User data is properly isolated
- Audit logging for important actions

## Next Steps

1. Test the database connection in your Next.js app
2. Implement the database queries in your API routes
3. Add user authentication flows
4. Create admin and doctor dashboards
5. Set up monitoring and alerts</content>
<parameter name="filePath">c:\Users\LENOVO\OneDrive\Desktop\OcuNova-main\scripts\README.md