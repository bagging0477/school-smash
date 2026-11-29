-- 학교 부수기: 맵 버전과 평점을 모든 유저가 공유하기 위한 테이블
-- Supabase 대시보드 → SQL Editor 에 통째로 붙여넣고 Run

create table if not exists maps (
  id uuid primary key default gen_random_uuid(),
  key text not null,
  spec jsonb not null,
  created_at timestamptz not null default now()
);
create index if not exists maps_key_idx on maps(key);

create table if not exists votes (
  map_id uuid not null references maps(id) on delete cascade,
  voter text not null,
  key text not null,
  stars int not null check (stars between 1 and 5),
  primary key (map_id, voter)
);
create index if not exists votes_key_idx on votes(key);

alter table maps enable row level security;
alter table votes enable row level security;

create policy "누구나 맵 읽기" on maps for select using (true);
create policy "누구나 맵 추가" on maps for insert with check (octet_length(spec::text) < 400000);
create policy "누구나 평점 읽기" on votes for select using (true);
create policy "누구나 평점 추가" on votes for insert with check (true);
create policy "누구나 평점 수정" on votes for update using (true);
