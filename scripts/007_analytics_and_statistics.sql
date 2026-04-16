-- Create analytics table for tracking app usage and disease statistics
create table if not exists public.analytics (
  id uuid primary key default gen_random_uuid(),
  event_type text not null,
  event_data jsonb,
  user_id uuid references auth.users(id) on delete set null,
  session_id text,
  user_agent text,
  ip_address inet,
  created_at timestamp with time zone default now()
);

-- Indexes for analytics
create index if not exists idx_analytics_event_type on public.analytics(event_type);
create index if not exists idx_analytics_user_id on public.analytics(user_id);
create index if not exists idx_analytics_created_at on public.analytics(created_at desc);
create index if not exists idx_analytics_session_id on public.analytics(session_id);

-- Enable RLS (but allow service role to insert)
alter table public.analytics enable row level security;

-- Only service role can insert analytics data
create policy "Service role can insert analytics"
  on public.analytics for insert
  with check (auth.role() = 'service_role');

-- Users cannot view analytics data (privacy)
create policy "No one can view analytics"
  on public.analytics for select
  using (false);

-- Create disease_statistics table for aggregated data
create table if not exists public.disease_statistics (
  id uuid primary key default gen_random_uuid(),
  disease_name text not null unique,
  total_detections integer default 0,
  average_confidence decimal(3,2),
  detection_trend text, -- 'increasing', 'decreasing', 'stable'
  last_updated timestamp with time zone default now(),
  monthly_stats jsonb, -- Store monthly detection counts
  age_distribution jsonb, -- Age group statistics
  gender_distribution jsonb -- Gender statistics if available
);

-- Enable RLS for disease_statistics
alter table public.disease_statistics enable row level security;

-- Allow all authenticated users to view statistics
create policy "Authenticated users can view disease statistics"
  on public.disease_statistics for select
  using (auth.role() = 'authenticated');

-- Function to update disease statistics
create or replace function update_disease_statistics()
returns trigger
language plpgsql
security definer
as $$
begin
  -- Insert or update disease statistics
  insert into public.disease_statistics (disease_name, total_detections, average_confidence, last_updated)
  values (
    new.detected_condition,
    1,
    new.confidence_score,
    now()
  )
  on conflict (disease_name) do update set
    total_detections = disease_statistics.total_detections + 1,
    average_confidence = (
      (disease_statistics.average_confidence * disease_statistics.total_detections) + new.confidence_score
    ) / (disease_statistics.total_detections + 1),
    last_updated = now();

  return new;
end;
$$;

-- Trigger to update statistics when new detection is added
create trigger update_disease_stats_on_detection
  after insert on public.detection_history
  for each row
  execute function update_disease_statistics();

-- Create user_activity_log for tracking user engagement
create table if not exists public.user_activity_log (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  activity_type text not null, -- 'login', 'detection', 'appointment_booked', 'profile_updated', etc.
  activity_details jsonb,
  ip_address inet,
  user_agent text,
  created_at timestamp with time zone default now()
);

-- Indexes for user activity
create index if not exists idx_user_activity_user_id on public.user_activity_log(user_id);
create index if not exists idx_user_activity_type on public.user_activity_log(activity_type);
create index if not exists idx_user_activity_created_at on public.user_activity_log(created_at desc);

-- Enable RLS
alter table public.user_activity_log enable row level security;

-- Users can only view their own activity
create policy "Users can view their own activity"
  on public.user_activity_log for select
  using (auth.uid() = user_id);

-- Function to log user activity
create or replace function log_user_activity(
  p_user_id uuid,
  p_activity_type text,
  p_activity_details jsonb default null,
  p_ip_address inet default null,
  p_user_agent text default null
)
returns void
language plpgsql
security definer
as $$
begin
  insert into public.user_activity_log (user_id, activity_type, activity_details, ip_address, user_agent)
  values (p_user_id, p_activity_type, p_activity_details, p_ip_address, p_user_agent);
end;
$$;</content>
<parameter name="filePath">c:\Users\LENOVO\OneDrive\Desktop\OcuNova-main\scripts\007_analytics_and_statistics.sql