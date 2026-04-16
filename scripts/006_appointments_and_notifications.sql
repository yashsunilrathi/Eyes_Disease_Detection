-- Create appointments table for doctor consultations
create table if not exists public.appointments (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references auth.users(id) on delete cascade,
  doctor_id uuid not null references auth.users(id) on delete cascade,
  detection_history_id uuid references public.detection_history(id) on delete set null,
  appointment_date timestamp with time zone not null,
  duration_minutes integer not null default 30,
  appointment_type text not null default 'consultation' check (appointment_type in ('consultation', 'follow_up', 'emergency')),
  status text not null default 'scheduled' check (status in ('scheduled', 'confirmed', 'completed', 'cancelled', 'no_show')),
  symptoms text,
  notes text,
  prescription text,
  follow_up_required boolean default false,
  follow_up_date timestamp with time zone,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),

  -- Ensure appointment doesn't conflict with itself
  constraint no_self_appointment check (patient_id != doctor_id),

  -- Ensure appointment is in the future
  constraint future_appointment check (appointment_date > now())
);

-- Create indexes
create index if not exists idx_appointments_patient_id on public.appointments(patient_id);
create index if not exists idx_appointments_doctor_id on public.appointments(doctor_id);
create index if not exists idx_appointments_date on public.appointments(appointment_date);
create index if not exists idx_appointments_status on public.appointments(status);

-- Enable RLS
alter table public.appointments enable row level security;

-- RLS Policies
create policy "Patients can view their own appointments"
  on public.appointments for select
  using (auth.uid() = patient_id);

create policy "Doctors can view appointments assigned to them"
  on public.appointments for select
  using (auth.uid() = doctor_id);

create policy "Patients can create appointments"
  on public.appointments for insert
  with check (auth.uid() = patient_id);

create policy "Doctors can update appointments assigned to them"
  on public.appointments for update
  using (auth.uid() = doctor_id);

create policy "Admins can manage all appointments"
  on public.appointments for all
  using (
    exists (
      select 1 from public.profiles
      where id = auth.uid() and role = 'admin'
    )
  );

-- Trigger for updated_at
create trigger update_appointments_updated_at
  before update on public.appointments
  for each row
  execute function update_updated_at_column();

-- Create notifications table for appointment reminders and updates
create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  message text not null,
  type text not null default 'info' check (type in ('info', 'warning', 'success', 'error')),
  read boolean default false,
  related_appointment_id uuid references public.appointments(id) on delete cascade,
  related_detection_id uuid references public.detection_history(id) on delete cascade,
  created_at timestamp with time zone default now()
);

-- Indexes for notifications
create index if not exists idx_notifications_user_id on public.notifications(user_id);
create index if not exists idx_notifications_read on public.notifications(read);
create index if not exists idx_notifications_created_at on public.notifications(created_at desc);

-- Enable RLS for notifications
alter table public.notifications enable row level security;

-- RLS Policies for notifications
create policy "Users can view their own notifications"
  on public.notifications for select
  using (auth.uid() = user_id);

create policy "Users can update their own notifications"
  on public.notifications for update
  using (auth.uid() = user_id);

create policy "System can insert notifications"
  on public.notifications for insert
  with check (true); -- Allow inserts from service role</content>
<parameter name="filePath">c:\Users\LENOVO\OneDrive\Desktop\OcuNova-main\scripts\006_appointments_and_notifications.sql