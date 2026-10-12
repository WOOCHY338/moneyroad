-- 머니로드 유저 시스템 (친구 / 귓속말 / 송금)
-- Supabase → SQL Editor 에 통째로 붙여넣고 Run 하세요.
--
-- 아이디와 비밀번호는 서버에 저장하지 않습니다. 계정은 지금처럼 브라우저 안에만
-- 있고, 서버에는 "누가 누구에게 무엇을 보냈는지"만 기록됩니다.
-- 사용자 검색은 이미 만들어 둔 players 테이블(랭킹용)을 그대로 씁니다.

create table if not exists friends (
  user_lc    text not null,
  friend_lc  text not null,
  friend_name text not null,
  created_at timestamptz default now(),
  primary key (user_lc, friend_lc)
);

create table if not exists whispers (
  id         bigint generated always as identity primary key,
  from_lc    text not null,
  from_name  text not null,
  to_lc      text not null,
  body       text not null,
  created_at timestamptz default now()
);

create table if not exists transfers (
  id         bigint generated always as identity primary key,
  from_lc    text not null,
  from_name  text not null,
  to_lc      text not null,
  amount     numeric not null,
  claimed    boolean default false,
  created_at timestamptz default now()
);

alter table friends   enable row level security;
alter table whispers  enable row level security;
alter table transfers enable row level security;

create policy "f_read"   on friends   for select using (true);
create policy "f_write"  on friends   for insert with check (true);
create policy "f_del"    on friends   for delete using (true);

create policy "w_read"   on whispers  for select using (true);
create policy "w_write"  on whispers  for insert with check (true);

create policy "t_read"   on transfers for select using (true);
create policy "t_write"  on transfers for insert with check (true);
create policy "t_claim"  on transfers for update using (true) with check (true);

-- ── 계정 삭제 시 귓속말·송금 기록까지 지우려면 아래 두 줄이 필요합니다 (선택) ──
-- 주의: 이 키는 사이트에 공개돼 있습니다. 삭제를 열면 누구나 남의 귓속말과
--       송금 기록을 지울 수 있게 됩니다. 그래도 괜찮다고 판단될 때만 켜세요.
--       켜지 않으면 계정 삭제 시 랭킹과 친구 목록만 정리되고,
--       귓속말·송금 기록은 서버에 남습니다(게임 화면에는 더 이상 보이지 않습니다).
-- create policy "w_del" on whispers  for delete using (true);
-- create policy "t_del" on transfers for delete using (true);

create index if not exists whispers_to_idx   on whispers(to_lc, id desc);
create index if not exists whispers_from_idx on whispers(from_lc, id desc);
create index if not exists transfers_to_idx  on transfers(to_lc, claimed);
