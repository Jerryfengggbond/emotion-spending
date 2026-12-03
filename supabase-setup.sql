create table if not exists public.choice_events (
  event_id text primary key,
  total integer not null default 0,
  updated_at timestamptz not null default now()
);

create table if not exists public.choice_counts (
  event_id text not null,
  choice_id integer not null,
  choice_count integer not null default 0,
  primary key (event_id, choice_id)
);

alter table public.choice_events enable row level security;
alter table public.choice_counts enable row level security;

create or replace function public.record_choice(
  p_event_id text,
  p_choice_id integer
)
returns table (
  choice_count integer,
  event_total integer
)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_total integer;
  v_count integer;
begin
  insert into public.choice_events (event_id, total)
  values (p_event_id, 1)
  on conflict (event_id)
  do update set
    total = public.choice_events.total + 1,
    updated_at = now()
  returning total into v_total;

  insert into public.choice_counts (event_id, choice_id, choice_count)
  values (p_event_id, p_choice_id, 1)
  on conflict (event_id, choice_id)
  do update set
    choice_count = public.choice_counts.choice_count + 1
  returning choice_count into v_count;

  return query select v_count, v_total;
end;
$$;

grant execute on function public.record_choice(text, integer) to anon, authenticated;
