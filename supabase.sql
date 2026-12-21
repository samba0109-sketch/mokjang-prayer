-- 목장 기도노트: Supabase SQL Editor에 통째로 붙여넣고 Run 하세요.
-- 맨 아래 '여기에-목장-암호' 를 실제 암호로 바꾼 뒤 실행합니다. (다시 실행해도 안전합니다)

create extension if not exists pgcrypto with schema extensions;

-- 기도제목 표
create table if not exists public.prayers (
  id          text primary key,
  name        text not null,
  text        text not null,
  date        date not null,                       -- 모임 날짜
  status      text not null default 'praying'
              check (status in ('praying','answered','changed','ended')),
  note        text not null default '',            -- 응답 내용 / 바뀐 제목 / 메모
  status_date date,                                -- 응답·변경·마친 날
  from_id     text not null default '',            -- '제목 변경'으로 이어진 원래 제목
  history     jsonb not null default '[]'::jsonb,  -- 상태 변경 기록
  created     bigint not null default 0,
  updated     timestamptz not null default now()
);
create index if not exists prayers_date_idx on public.prayers (date);

-- 목장 암호 (해시로만 저장)
create table if not exists public.app_secret (k text primary key, v text not null);

-- 표는 바깥에서 직접 못 읽고 못 씀: 정책(policy)을 하나도 두지 않음
alter table public.prayers   enable row level security;
alter table public.app_secret enable row level security;
revoke all on public.prayers, public.app_secret from anon, authenticated;

-- 암호 확인 (틀리면 1초 지연: 마구 대입하기 어렵게)
create or replace function public._ok(p text) returns boolean
language plpgsql security definer set search_path = '' as $$
begin
  if exists (select 1 from public.app_secret where k = 'passcode' and v = extensions.crypt(coalesce(p,''), v)) then
    return true;
  end if;
  perform pg_sleep(1);
  return false;
end $$;

-- 앱이 쓰는 기능은 아래 4개뿐이고, 모두 암호가 맞아야 동작
create or replace function public.get_items(p text) returns setof public.prayers
language plpgsql security definer set search_path = '' as $$
begin
  if not public._ok(p) then raise exception 'bad passcode'; end if;
  return query select * from public.prayers order by date, created;
end $$;

create or replace function public.upsert_items(p text, items jsonb) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not public._ok(p) then raise exception 'bad passcode'; end if;
  if jsonb_typeof(items) <> 'array' or jsonb_array_length(items) > 300 then raise exception 'bad items'; end if;
  insert into public.prayers (id, name, text, date, status, note, status_date, from_id, history, created, updated)
  select left(x->>'id', 40),
         left(btrim(x->>'name'), 30),
         left(btrim(x->>'text'), 2000),
         (x->>'date')::date,
         case when x->>'status' in ('praying','answered','changed','ended') then x->>'status' else 'praying' end,
         left(coalesce(x->>'note', ''), 2000),
         nullif(x->>'statusDate', '')::date,
         left(coalesce(x->>'from', ''), 40),
         case when jsonb_typeof(x->'history') = 'array' then x->'history' else '[]'::jsonb end,
         coalesce((x->>'created')::bigint, 0),
         now()
  from jsonb_array_elements(items) as x
  where coalesce(x->>'id','') <> '' and btrim(coalesce(x->>'name','')) <> '' and btrim(coalesce(x->>'text','')) <> ''
  on conflict (id) do update set
    name = excluded.name, text = excluded.text, date = excluded.date, status = excluded.status,
    note = excluded.note, status_date = excluded.status_date, from_id = excluded.from_id,
    history = excluded.history, updated = now();
end $$;

create or replace function public.delete_item(p text, item_id text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not public._ok(p) then raise exception 'bad passcode'; end if;
  delete from public.prayers where id = item_id;
end $$;

-- 무료 프로젝트가 쉬지 않도록 깨우는 용도 (데이터는 돌려주지 않음)
create or replace function public.ping() returns text
language sql security definer set search_path = '' as $$ select 'ok'::text $$;

revoke all on function public._ok(text) from public, anon, authenticated;
revoke all on function public.get_items(text), public.upsert_items(text, jsonb), public.delete_item(text, text), public.ping() from public;
grant execute on function public.get_items(text), public.upsert_items(text, jsonb), public.delete_item(text, text), public.ping() to anon, authenticated;

-- ▼ 목장 암호 설정 / 변경 (작은따옴표 안을 바꾸세요. 8자 이상 권장)
insert into public.app_secret (k, v)
values ('passcode', extensions.crypt('여기에-목장-암호', extensions.gen_salt('bf')))
on conflict (k) do update set v = excluded.v;
