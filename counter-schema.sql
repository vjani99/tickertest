-- Ticker Times: anonymous player counter.
-- Paste this whole file into Supabase > SQL Editor > New query, then press Run. Safe to run again.
-- Stores a random device ID, what happened and where the visit came from. No names, emails or IP addresses.

create table if not exists public.events (
  id      bigint generated always as identity primary key,
  at      timestamptz not null default now(),
  player  uuid not null,
  kind    text not null check (kind in ('visit','start','round','share_open','share')),
  source  text check (char_length(source) <= 40),
  mode    text check (char_length(mode) <= 12),
  day     int,
  detail  text check (char_length(detail) <= 20)
);
create index if not exists events_player_at on public.events (player, at);
create index if not exists events_at on public.events (at);

-- Nobody reads or writes the table directly from the web. Row Level Security on, no policies.
alter table public.events enable row level security;
revoke all on public.events from anon, authenticated;

-- The only way in: log one event. Caps each device at 500 events a day so nobody can flood it.
create or replace function public.log_event(
  p_player uuid, p_kind text, p_source text default null,
  p_mode text default null, p_day int default null, p_detail text default null)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if p_player is null or p_kind not in ('visit','start','round','share_open','share') then return; end if;
  if (select count(*) from public.events e where e.player = p_player and e.at > now() - interval '1 day') >= 500 then return; end if;
  insert into public.events (player, kind, source, mode, day, detail)
  values (p_player, p_kind, left(p_source, 40), left(p_mode, 12), p_day, left(p_detail, 20));
end $$;

-- Public read of totals only (shown on the front page once it passes 100, and on /stats).
create or replace function public.lg_players()
returns bigint language sql stable security definer set search_path = '' as $$
  select count(distinct player) from public.events where kind in ('start','round');
$$;

create or replace function public.lg_stats()
returns json language sql stable security definer set search_path = '' as $$
  select json_build_object(
    'visitors', (select count(distinct player) from public.events),
    'players',  (select count(distinct player) from public.events where kind in ('start','round')),
    'finished', (select count(distinct player) from public.events where kind = 'round'),
    'rounds',   (select count(*) from public.events where kind = 'round'),
    'shares',   (select count(*) from public.events where kind = 'share'),
    'returning',(select count(*) from (select player from public.events where kind = 'round'
                  group by player having count(distinct (at at time zone 'Asia/Kolkata')::date) > 1) r),
    'by_day', (select coalesce(json_agg(d order by d.day desc), '[]'::json) from (
        select (at at time zone 'Asia/Kolkata')::date as day,
               count(distinct player) filter (where kind in ('start','round')) as players,
               count(distinct player) filter (where kind = 'visit') as visitors,
               count(*) filter (where kind = 'round') as rounds
        from public.events group by 1 order by 1 desc limit 45) d),
    'by_source', (select coalesce(json_agg(s order by s.players desc), '[]'::json) from (
        select coalesce(f.source, 'direct') as source, count(*) as visitors,
               count(*) filter (where f.played) as players
        from (select distinct on (e.player) e.player, e.source,
                exists (select 1 from public.events x where x.player = e.player and x.kind in ('start','round')) as played
              from public.events e order by e.player, e.at) f
        group by 1 order by 3 desc limit 25) s),
    'by_channel', (select coalesce(json_agg(c order by c.n desc), '[]'::json) from (
        select detail as channel, count(*) as n from public.events where kind = 'share' group by 1) c)
  );
$$;

revoke all on function public.log_event(uuid,text,text,text,int,text) from public;
revoke all on function public.lg_players() from public;
revoke all on function public.lg_stats() from public;
grant execute on function public.log_event(uuid,text,text,text,int,text) to anon, authenticated;
grant execute on function public.lg_players() to anon, authenticated;
grant execute on function public.lg_stats() to anon, authenticated;
