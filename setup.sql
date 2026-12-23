-- 눈밭 카드 저장소
-- 순서: ① Authentication > Users 에서 주인 계정을 먼저 만들고 ② 이 파일 전체를 SQL Editor 에서 실행
-- 다시 실행해도 이미 받은 카드는 지워지지 않아요.

-- 주인은 "가장 먼저 만든 계정" 하나로 고정돼요.
create schema if not exists private;
revoke all on schema private from public, anon;

create table if not exists private.owner (
  only_one boolean primary key default true check (only_one),
  user_id  uuid not null references auth.users (id) on delete cascade
);
alter table private.owner enable row level security;

do $$
begin
  if not exists (select 1 from auth.users) then
    raise exception '주인 계정이 아직 없어요. Authentication > Users > Add user 에서 먼저 만들어 주세요.';
  end if;
  insert into private.owner (user_id)
  select id from auth.users order by created_at limit 1
  on conflict (only_one) do nothing;
end $$;

create or replace function private.is_owner() returns boolean
language sql stable security definer set search_path = ''
as $$ select exists (select 1 from private.owner where user_id = (select auth.uid())) $$;

revoke all on function private.is_owner() from public, anon;
grant usage on schema private to authenticated;
grant execute on function private.is_owner() to authenticated;

-- 카드
create table if not exists public.cards (
  id         bigint generated always as identity primary key,
  sender     text        not null default '' check (char_length(sender) <= 20),
  message    text        not null check (char_length(message) between 1 and 500),
  ribbon     smallint    not null default 0 check (ribbon between 0 and 4),
  charm      smallint    not null default 0 check (charm between 0 and 3),
  created_at timestamptz not null default now(),
  read_at    timestamptz
);

-- 방문자(anon)는 카드 테이블에 손댈 수 없고, 로그인한 주인만 읽고 지울 수 있어요.
alter table public.cards enable row level security;
revoke all on public.cards from public, anon, authenticated;
grant select, delete on public.cards to authenticated;
grant update (read_at) on public.cards to authenticated;

drop policy if exists "owner reads"   on public.cards;
drop policy if exists "owner updates" on public.cards;
drop policy if exists "owner deletes" on public.cards;
create policy "owner reads"   on public.cards for select to authenticated using ((select private.is_owner()));
create policy "owner updates" on public.cards for update to authenticated using ((select private.is_owner())) with check ((select private.is_owner()));
create policy "owner deletes" on public.cards for delete to authenticated using ((select private.is_owner()));

-- 방문자가 할 수 있는 일 1: 카드 넣기 (1분에 20장, 전부 3000장까지)
create or replace function public.leave_card(p_sender text, p_message text, p_ribbon int, p_charm int)
returns bigint
language plpgsql security definer set search_path = ''
as $$
declare new_id bigint;
begin
  if (select count(*) from public.cards where created_at > now() - interval '1 minute') >= 20 then
    raise exception 'too_many';
  end if;
  if (select count(*) from public.cards) >= 3000 then
    raise exception 'yard_full';
  end if;
  insert into public.cards (sender, message, ribbon, charm)
  values (btrim(coalesce(p_sender, '')), btrim(p_message), p_ribbon, p_charm)
  returning id into new_id;
  return new_id;
end $$;

-- 방문자가 할 수 있는 일 2: 눈덩이 겉모습(리본, 장식)과 개수 보기. 이름과 내용은 나가지 않아요.
create or replace function public.yard()
returns json
language sql stable security definer set search_path = ''
as $$
  select json_build_object(
    'total', (select count(*) from public.cards),
    'balls', coalesce((select json_agg(b) from (
      select id, ribbon, charm from public.cards order by id desc limit 285
    ) b), '[]'::json)
  )
$$;

revoke all on function public.leave_card(text, text, int, int) from public;
revoke all on function public.yard() from public;
grant execute on function public.leave_card(text, text, int, int) to anon, authenticated;
grant execute on function public.yard() to anon, authenticated;

notify pgrst, 'reload schema';
