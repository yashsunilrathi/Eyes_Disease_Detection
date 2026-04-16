-- Enhanced detection_history table with additional fields
-- This replaces the basic version in 002_create_detection_history.sql

create table if not exists public.detection_history (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  image_url text not null,
  image_name text,
  image_size_bytes integer,
  detected_condition text not null,
  confidence_score decimal(3,2) not null check (confidence_score >= 0 and confidence_score <= 1),
  models_used text[] not null,
  prediction_source text not null default 'external_api', -- 'external_api', 'local_fallback', 'manual'
  secondary_conditions jsonb, -- Store multiple possible conditions with scores
  doctor_verified boolean default false,
  doctor_notes text,
  verified_by uuid references auth.users(id),
  verified_at timestamp with time zone,
  follow_up_recommended boolean default false,
  follow_up_notes text,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

-- Create indexes for better performance
create index if not exists idx_detection_history_user_id on public.detection_history(user_id);
create index if not exists idx_detection_history_created_at on public.detection_history(created_at desc);
create index if not exists idx_detection_history_condition on public.detection_history(detected_condition);
create index if not exists idx_detection_history_verified on public.detection_history(doctor_verified);

-- Enable Row Level Security
alter table public.detection_history enable row level security;

-- RLS Policies for detection_history
create policy "Users can view their own detection history"
  on public.detection_history for select
  using (auth.uid() = user_id);

create policy "Users can insert their own detection history"
  on public.detection_history for insert
  with check (auth.uid() = user_id);

create policy "Users can update their own detection history"
  on public.detection_history for update
  using (auth.uid() = user_id);

create policy "Users can delete their own detection history"
  on public.detection_history for delete
  using (auth.uid() = user_id);

-- Policy for doctors to view all records (if we add doctor roles later)
create policy "Doctors can view all detection history"
  on public.detection_history for select
  using (
    exists (
      select 1 from public.profiles
      where id = auth.uid()
      and (profiles.role = 'doctor' or profiles.role = 'admin')
    )
  );

-- Function to update updated_at timestamp
create or replace function update_updated_at_column()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

-- Trigger to automatically update updated_at
create trigger update_detection_history_updated_at
  before update on public.detection_history
  for each row
  execute function update_updated_at_column();</content>
<parameter name="filePath">c:\Users\LENOVO\OneDrive\Desktop\OcuNova-main\scripts\004_enhanced_detection_history.sql