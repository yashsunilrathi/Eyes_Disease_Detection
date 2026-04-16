-- Create useful views for the application

-- View for user dashboard data
create or replace view public.user_dashboard as
select
  p.id,
  p.email,
  p.full_name,
  p.role,
  p.created_at as profile_created_at,
  count(dh.id) as total_detections,
  count(distinct dh.detected_condition) as unique_conditions_detected,
  max(dh.created_at) as last_detection_date,
  count(a.id) filter (where a.status = 'scheduled') as upcoming_appointments,
  count(n.id) filter (where n.read = false) as unread_notifications
from public.profiles p
left join public.detection_history dh on p.id = dh.user_id
left join public.appointments a on p.id = a.patient_id and a.appointment_date > now() and a.status = 'scheduled'
left join public.notifications n on p.id = n.user_id and n.read = false
group by p.id, p.email, p.full_name, p.role, p.created_at;

-- View for doctor dashboard data
create or replace view public.doctor_dashboard as
select
  p.id,
  p.email,
  p.full_name,
  dp.specialization,
  dp.rating,
  dp.total_reviews,
  count(a.id) filter (where a.status = 'scheduled' and a.appointment_date > now()) as upcoming_appointments,
  count(a.id) filter (where a.status = 'completed') as completed_appointments,
  avg(a.rating) filter (where a.rating is not null) as average_appointment_rating,
  count(dh.id) filter (where dh.doctor_verified = true) as verified_detections
from public.profiles p
left join public.doctor_profiles dp on p.id = dp.id
left join public.appointments a on p.id = a.doctor_id
left join public.detection_history dh on p.id = dh.verified_by
where p.role = 'doctor'
group by p.id, p.email, p.full_name, dp.specialization, dp.rating, dp.total_reviews;

-- View for recent detections with user info
create or replace view public.recent_detections as
select
  dh.id,
  dh.detected_condition,
  dh.confidence_score,
  dh.prediction_source,
  dh.doctor_verified,
  dh.created_at,
  p.full_name as patient_name,
  p.email as patient_email
from public.detection_history dh
join public.profiles p on dh.user_id = p.id
order by dh.created_at desc
limit 100;

-- Function to get user's detection statistics
create or replace function get_user_detection_stats(p_user_id uuid)
returns table (
  total_detections bigint,
  most_common_condition text,
  average_confidence decimal,
  last_detection_date timestamp with time zone,
  conditions_detected json
)
language plpgsql
security definer
as $$
begin
  return query
  select
    count(*)::bigint as total_detections,
    (
      select detected_condition
      from public.detection_history
      where user_id = p_user_id
      group by detected_condition
      order by count(*) desc
      limit 1
    ) as most_common_condition,
    round(avg(confidence_score)::decimal, 3) as average_confidence,
    max(created_at) as last_detection_date,
    json_agg(
      json_build_object(
        'condition', detected_condition,
        'count', condition_count,
        'avg_confidence', avg_confidence
      )
    ) as conditions_detected
  from public.detection_history
  where user_id = p_user_id
  cross join (
    select
      detected_condition,
      count(*) as condition_count,
      round(avg(confidence_score)::decimal, 3) as avg_confidence
    from public.detection_history
    where user_id = p_user_id
    group by detected_condition
  ) conditions;
end;
$$;

-- Function to check for appointment conflicts
create or replace function check_appointment_conflict(
  p_doctor_id uuid,
  p_appointment_date timestamp with time zone,
  p_duration_minutes integer,
  p_exclude_appointment_id uuid default null
)
returns boolean
language plpgsql
security definer
as $$
declare
  conflict_count integer;
begin
  select count(*)
  into conflict_count
  from public.appointments
  where doctor_id = p_doctor_id
    and status in ('scheduled', 'confirmed')
    and (
      (appointment_date, appointment_date + (duration_minutes || ' minutes')::interval) overlaps
      (p_appointment_date, p_appointment_date + (p_duration_minutes || ' minutes')::interval)
    )
    and (p_exclude_appointment_id is null or id != p_exclude_appointment_id);

  return conflict_count > 0;
end;
$$;

-- Function to create notification
create or replace function create_notification(
  p_user_id uuid,
  p_title text,
  p_message text,
  p_type text default 'info',
  p_related_appointment_id uuid default null,
  p_related_detection_id uuid default null
)
returns uuid
language plpgsql
security definer
as $$
declare
  notification_id uuid;
begin
  insert into public.notifications (
    user_id,
    title,
    message,
    type,
    related_appointment_id,
    related_detection_id
  )
  values (
    p_user_id,
    p_title,
    p_message,
    p_type,
    p_related_appointment_id,
    p_related_detection_id
  )
  returning id into notification_id;

  return notification_id;
end;
$$;

-- Function to get available time slots for a doctor on a specific date
create or replace function get_available_slots(
  p_doctor_id uuid,
  p_date date,
  p_duration_minutes integer default 30
)
returns table (available_time time)
language plpgsql
security definer
as $$
declare
  start_time time := '09:00:00';
  end_time time := '17:00:00';
  current_time time := start_time;
begin
  -- Loop through time slots
  while current_time < end_time loop
    -- Check if this slot conflicts with existing appointments
    if not check_appointment_conflict(
      p_doctor_id,
      (p_date || ' ' || current_time)::timestamp with time zone,
      p_duration_minutes
    ) then
      return query select current_time;
    end if;

    -- Move to next slot (30-minute intervals)
    current_time := current_time + interval '30 minutes';
  end loop;

  return;
end;
$$;</content>
<parameter name="filePath">c:\Users\LENOVO\OneDrive\Desktop\OcuNova-main\scripts\008_views_and_functions.sql