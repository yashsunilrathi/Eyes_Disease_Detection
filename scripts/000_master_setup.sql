-- Master SQL script to set up the complete OcuNova database
-- Run this script in Supabase SQL Editor to set up the entire database

-- Note: Run these scripts in order:
-- 1. 001_create_profiles.sql
-- 2. 002_create_detection_history.sql (or use 004_enhanced_detection_history.sql for enhanced version)
-- 3. 003_profile_trigger.sql
-- 4. 005_user_roles_and_doctors.sql
-- 5. 006_appointments_and_notifications.sql
-- 6. 007_analytics_and_statistics.sql
-- 7. 008_views_and_functions.sql

-- You can also run them individually in Supabase

-- After running all scripts, you may want to create some initial data:

-- Insert some sample disease statistics
insert into public.disease_statistics (disease_name, total_detections, average_confidence)
values
  ('Normal', 0, 0.85),
  ('Cataract', 0, 0.78),
  ('Glaucoma', 0, 0.82),
  ('Diabetic Retinopathy', 0, 0.75),
  ('Age-related Macular Degeneration', 0, 0.80)
on conflict (disease_name) do nothing;

-- Create a sample admin user (you'll need to create this user through Supabase Auth first)
-- Then update their profile:
-- update public.profiles set role = 'admin' where email = 'admin@ocunova.com';

-- Create a sample doctor profile (after creating the user)
-- insert into public.doctor_profiles (id, license_number, license_expiry, specialization, years_experience)
-- values ('user-uuid-here', 'DOC001', '2026-12-31', '{"Ophthalmology", "Retina Specialist"}', 10);

-- Useful queries for monitoring:

-- Get total users
-- select count(*) as total_users from auth.users;

-- Get total detections
-- select count(*) as total_detections from public.detection_history;

-- Get disease distribution
-- select detected_condition, count(*) as count
-- from public.detection_history
-- group by detected_condition
-- order by count desc;

-- Get recent activity
-- select
--   dh.detected_condition,
--   dh.created_at,
--   p.full_name as patient_name
-- from public.detection_history dh
-- join public.profiles p on dh.user_id = p.id
-- order by dh.created_at desc
-- limit 10;

-- Get appointment statistics
-- select
--   status,
--   count(*) as count
-- from public.appointments
-- group by status;

-- Database maintenance queries:

-- Clean up old notifications (older than 30 days)
-- delete from public.notifications
-- where created_at < now() - interval '30 days';

-- Clean up old analytics data (older than 90 days)
-- delete from public.analytics
-- where created_at < now() - interval '90 days';

-- Update disease statistics monthly (run this as a cron job)
-- This would be better as a Supabase Edge Function or cron job
-- update public.disease_statistics
-- set monthly_stats = (
--   select jsonb_agg(
--     jsonb_build_object(
--       'month', date_trunc('month', created_at),
--       'count', count(*)
--     )
--   )
--   from public.detection_history
--   where detected_condition = disease_statistics.disease_name
--   and created_at >= now() - interval '12 months'
--   group by date_trunc('month', created_at)
-- );</content>
<parameter name="filePath">c:\Users\LENOVO\OneDrive\Desktop\OcuNova-main\scripts\000_master_setup.sql