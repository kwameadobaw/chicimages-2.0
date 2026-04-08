-- ============================================================
--  LUMIÈRE PHOTOGRAPHY — Supabase Database & Storage Setup
--  Run this entire file in your Supabase SQL Editor
-- ============================================================

-- 1. PHOTO CATEGORIES
-- -----------------------------------------------------------
create table if not exists photo_categories (
  id         uuid primary key default gen_random_uuid(),
  name       text not null unique,
  created_at timestamptz default now()
);

-- 2. PORTFOLIO PHOTOS
-- -----------------------------------------------------------
create table if not exists portfolio_photos (
  id           uuid primary key default gen_random_uuid(),
  image_url    text not null,
  storage_path text,                        -- path inside Supabase Storage bucket
  caption      text,
  category     text references photo_categories(name) on update cascade on delete set null,
  created_at   timestamptz default now()
);

-- 3. PERSONALITIES
-- -----------------------------------------------------------
create table if not exists personalities (
  id           uuid primary key default gen_random_uuid(),
  name         text not null,
  role         text,
  image_url    text,
  storage_path text,
  summary      text not null,
  bio          text,
  quote        text,
  detail       text,
  created_at   timestamptz default now()
);

-- 4. BOOKINGS
-- -----------------------------------------------------------
create table if not exists bookings (
  id             uuid primary key default gen_random_uuid(),
  name           text not null,
  email          text not null,
  phone          text,
  service        text not null,
  preferred_date date,
  message        text,
  status         text default 'pending',    -- pending, confirmed
  created_at     timestamptz default now()
);

-- 5. PERSONALITY GALLERY
-- -----------------------------------------------------------
create table if not exists personality_gallery (
  id             uuid primary key default gen_random_uuid(),
  personality_id uuid references personalities(id) on delete cascade,
  image_url      text not null,
  storage_path   text,
  created_at     timestamptz default now()
);

-- ============================================================
--  ROW LEVEL SECURITY
-- ============================================================

alter table photo_categories  enable row level security;
alter table portfolio_photos  enable row level security;
alter table personalities     enable row level security;
alter table bookings          enable row level security;
alter table personality_gallery enable row level security;

-- Drop existing policies first (to allow re-running the script)
-- PHOTO CATEGORIES
drop policy if exists "Public read categories"   on photo_categories;
drop policy if exists "Anon insert categories"   on photo_categories;
drop policy if exists "Anon delete categories"   on photo_categories;

-- PORTFOLIO PHOTOS
drop policy if exists "Public read portfolio"    on portfolio_photos;
drop policy if exists "Anon insert portfolio"    on portfolio_photos;
drop policy if exists "Anon delete portfolio"    on portfolio_photos;

-- PERSONALITIES
drop policy if exists "Public read personalities" on personalities;
drop policy if exists "Anon insert personalities" on personalities;
drop policy if exists "Anon update personalities" on personalities;
drop policy if exists "Anon delete personalities" on personalities;

-- PERSONALITY GALLERY
drop policy if exists "Public read personality_gallery" on personality_gallery;
drop policy if exists "Anon insert gallery"      on personality_gallery;
drop policy if exists "Anon delete gallery"      on personality_gallery;

-- BOOKINGS
drop policy if exists "Anyone can book"          on bookings;
drop policy if exists "Anon read bookings"       on bookings;
drop policy if exists "Anon update bookings"     on bookings;
drop policy if exists "Anon delete bookings"     on bookings;

-- ============================================================
--  CREATE POLICIES
-- ============================================================

-- Public reads
create policy "Public read categories"   on photo_categories  for select using (true);
create policy "Public read portfolio"    on portfolio_photos  for select using (true);
create policy "Public read personalities" on personalities    for select using (true);
create policy "Public read personality_gallery" on personality_gallery for select using (true);

-- Public booking insert (no read)
create policy "Anyone can book"          on bookings for insert with check (true);

-- Admin write policies (anon key — needed for browser-side admin panel)
-- CATEGORIES
create policy "Anon insert categories"   on photo_categories for insert with check (true);
create policy "Anon delete categories"   on photo_categories for delete using (true);

-- PORTFOLIO PHOTOS
create policy "Anon insert portfolio"    on portfolio_photos for insert with check (true);
create policy "Anon delete portfolio"    on portfolio_photos for delete using (true);

-- PERSONALITIES
create policy "Anon insert personalities" on personalities for insert with check (true);
create policy "Anon update personalities" on personalities for update using (true);
create policy "Anon delete personalities" on personalities for delete using (true);

-- PERSONALITY GALLERY
create policy "Anon insert gallery"      on personality_gallery for insert with check (true);
create policy "Anon delete gallery"      on personality_gallery for delete using (true);

-- BOOKINGS (admin reads/updates)
create policy "Anon read bookings"       on bookings for select using (true);
create policy "Anon update bookings"     on bookings for update using (true);
create policy "Anon delete bookings"     on bookings for delete using (true);

-- ============================================================
--  STORAGE BUCKETS
--  Run these separately in Supabase Dashboard → Storage
--  OR uncomment and run here (requires pg_storage extension)
-- ============================================================

-- insert into storage.buckets (id, name, public)
-- values ('portfolio', 'portfolio', true)
-- on conflict do nothing;

-- insert into storage.buckets (id, name, public)
-- values ('personalities', 'personalities', true)
-- on conflict do nothing;

-- Storage policies (run after creating buckets):
-- drop policy if exists "Public read portfolio storage" on storage.objects;
-- drop policy if exists "Anon upload portfolio storage" on storage.objects;
-- drop policy if exists "Anon delete portfolio storage" on storage.objects;
-- drop policy if exists "Public read personalities storage" on storage.objects;
-- drop policy if exists "Anon upload personalities storage" on storage.objects;
-- drop policy if exists "Anon delete personalities storage" on storage.objects;

-- create policy "Public read portfolio storage"
--   on storage.objects for select using (bucket_id = 'portfolio');
-- create policy "Anon upload portfolio storage"
--   on storage.objects for insert with check (bucket_id = 'portfolio');
-- create policy "Anon delete portfolio storage"
--   on storage.objects for delete using (bucket_id = 'portfolio');

-- create policy "Public read personalities storage"
--   on storage.objects for select using (bucket_id = 'personalities');
-- create policy "Anon upload personalities storage"
--   on storage.objects for insert with check (bucket_id = 'personalities');
-- create policy "Anon delete personalities storage"
--   on storage.objects for delete using (bucket_id = 'personalities');

-- ============================================================
--  NOTES
-- ============================================================
-- Storage buckets must be created manually in the Supabase
-- Dashboard under Storage → New Bucket. Create two PUBLIC buckets:
--   • portfolio
--   • personalities
-- Then set their policies to allow public reads and anon uploads.
-- ============================================================
