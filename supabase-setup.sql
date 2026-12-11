-- ============================================================
-- Second Brain · Supabase 建表脚本
-- 用法：在 Supabase 控制台左侧 SQL Editor → New query → 粘贴全文 → Run
-- 可重复执行（幂等），不会破坏已有数据。
-- ============================================================

-- 1) items 表：每条记录用 data(jsonb) 整体存储，user_id 关联登录用户
create table if not exists public.items (
  user_id uuid not null references auth.users(id) on delete cascade,
  id text not null,
  data jsonb not null,
  updated bigint not null default 0,
  primary key (user_id, id)
);

create index if not exists items_user_id_idx on public.items(user_id);

-- 2) reviews 表：每周回顾状态，一个用户一行
create table if not exists public.reviews (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null
);

-- 3) 开启行级安全（RLS）：用户只能读自己的数据
alter table public.items   enable row level security;
alter table public.reviews enable row level security;

-- 4) 安全策略：按 auth.uid() 隔离，A 用户绝对看不到 B 用户的数据
drop policy if exists "items_select_own" on public.items;
drop policy if exists "items_insert_own" on public.items;
drop policy if exists "items_update_own" on public.items;
drop policy if exists "items_delete_own" on public.items;

create policy "items_select_own" on public.items
  for select using (auth.uid() = user_id);
create policy "items_insert_own" on public.items
  for insert with check (auth.uid() = user_id);
create policy "items_update_own" on public.items
  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "items_delete_own" on public.items
  for delete using (auth.uid() = user_id);

drop policy if exists "reviews_select_own" on public.reviews;
drop policy if exists "reviews_insert_own" on public.reviews;
drop policy if exists "reviews_update_own" on public.reviews;

create policy "reviews_select_own" on public.reviews
  for select using (auth.uid() = user_id);
create policy "reviews_insert_own" on public.reviews
  for insert with check (auth.uid() = user_id);
create policy "reviews_update_own" on public.reviews
  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- 完成。回到应用：点左下角「云同步设置」，填入 Project URL 和 anon key 即可。
