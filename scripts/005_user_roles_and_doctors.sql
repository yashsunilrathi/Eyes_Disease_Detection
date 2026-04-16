-- Add role column to profiles table
alter table public.profiles
add column if not exists role text default 'patient' check (role in ('patient', 'doctor', 'admin'));

alter table public.profiles
add column if not exists phone text;

alter table public.profiles
add column if not exists date_of_birth date;

alter table public.profiles
add column if not exists medical_license text; -- For doctors

alter table public.profiles
add column if not exists specialization text; -- For doctors

alter table public.profiles
add column if not exists years_experience integer; -- For doctors

alter table public.profiles
add column if not exists updated_at timestamp with time zone default now();

-- Update the trigger function to handle the new fields
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, email, full_name, role)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name', null),
    coalesce(new.raw_user_meta_data ->> 'role', 'patient')
  )
  on conflict (id) do update set
    email = excluded.email,
    full_name = coalesce(excluded.full_name, profiles.full_name),
    role = coalesce(excluded.role, profiles.role);

  return new;
end;
$$;

-- Create doctor_profiles table for additional doctor information
create table if not exists public.doctor_profiles (
  id uuid primary key references public.profiles(id) on delete cascade,
  license_number text not null unique,
  license_expiry date not null,
  specialization text[] not null default '{}',
  hospital_affiliation text,
  years_experience integer not null check (years_experience >= 0),
  consultation_fee decimal(10,2),
  available_for_consultation boolean default true,
  rating decimal(3,2) check (rating >= 0 and rating <= 5),
  total_reviews integer default 0,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

-- Enable RLS for doctor_profiles
alter table public.doctor_profiles enable row level security;

-- RLS Policies for doctor_profiles
create policy "Doctors can view their own profile"
  on public.doctor_profiles for select
  using (auth.uid() = id);

create policy "Doctors can update their own profile"
  on public.doctor_profiles for update
  using (auth.uid() = id);

create policy "Patients can view doctor profiles"
  on public.doctor_profiles for select
  using (true); -- Allow all authenticated users to view doctor info

-- Trigger for doctor_profiles updated_at
create trigger update_doctor_profiles_updated_at
  before update on public.doctor_profiles
  for each row
  execute function update_updated_at_column();</content>
<parameter name="filePath">c:\Users\LENOVO\OneDrive\Desktop\OcuNova-main\scripts\005_user_roles_and_doctors.sql