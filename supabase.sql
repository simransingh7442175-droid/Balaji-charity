-- BALAJI CHARITY &™ — Supabase setup. Run in SQL Editor.
create extension if not exists pgcrypto;
create table if not exists public.donations(
 id uuid primary key default gen_random_uuid(),name text,amount numeric(12,2) not null check(amount>0 and amount<=1000000),
 message text,is_anonymous boolean not null default false,created_at timestamptz not null default now(),
 is_hidden boolean not null default false,payment_status text not null default 'pending' check(payment_status in('pending','verified','rejected'))
);
create table if not exists public.proofs(id uuid primary key default gen_random_uuid(),title text not null,category text not null,media_url text not null,media_type text not null check(media_type in('image','video')),created_at timestamptz not null default now());
create table if not exists public.faculties(id uuid primary key default gen_random_uuid(),name text not null,role text not null,photo_url text,bio text,social_link text,created_at timestamptz not null default now());
create table if not exists public.social_links(id uuid primary key default gen_random_uuid(),platform text not null,url text not null,created_at timestamptz not null default now());
create table if not exists public.site_settings(id uuid primary key default gen_random_uuid(),key text not null unique,value text not null default '',updated_at timestamptz not null default now());
create table if not exists public.admin_users(user_id uuid primary key references auth.users(id) on delete cascade,created_at timestamptz not null default now());

alter table public.admin_users enable row level security;
revoke all on public.admin_users from anon,authenticated;
grant select on public.admin_users to authenticated;
drop policy if exists "Admin can read own allowlist row" on public.admin_users;
create policy "Admin can read own allowlist row" on public.admin_users for select to authenticated using(user_id=auth.uid());
create or replace function public.is_charity_admin() returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.admin_users where user_id=auth.uid()); $$;
revoke all on function public.is_charity_admin() from public;
grant execute on function public.is_charity_admin() to authenticated;

alter table public.donations enable row level security;
alter table public.proofs enable row level security;
alter table public.faculties enable row level security;
alter table public.social_links enable row level security;
alter table public.site_settings enable row level security;

drop policy if exists "Public read verified donations" on public.donations;
create policy "Public read verified donations" on public.donations for select to anon,authenticated using(is_hidden=false and payment_status='verified');
drop policy if exists "Public submit pending donations" on public.donations;
create policy "Public submit pending donations" on public.donations for insert to anon,authenticated with check(payment_status='pending' and is_hidden=false and amount>0 and amount<=1000000);
drop policy if exists "Admin manage donations" on public.donations;
create policy "Admin manage donations" on public.donations for all to authenticated using(public.is_charity_admin()) with check(public.is_charity_admin());

do $$ declare t text;begin foreach t in array array['proofs','faculties','social_links','site_settings'] loop
 execute format('drop policy if exists %I on public.%I','Public read '||t,t);
 execute format('create policy %I on public.%I for select to anon,authenticated using(true)','Public read '||t,t);
 execute format('drop policy if exists %I on public.%I','Admin manage '||t,t);
 execute format('create policy %I on public.%I for all to authenticated using(public.is_charity_admin()) with check(public.is_charity_admin())','Admin manage '||t,t);
end loop;end $$;

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values
('proofs','proofs',true,52428800,array['image/jpeg','image/png','image/webp','image/gif','video/mp4','video/webm','video/quicktime']),
('site-assets','site-assets',true,10485760,array['image/jpeg','image/png','image/webp','image/gif'])
on conflict(id) do nothing;
drop policy if exists "Public read charity assets" on storage.objects;
create policy "Public read charity assets" on storage.objects for select to anon,authenticated using(bucket_id in('proofs','site-assets'));
drop policy if exists "Admin upload charity assets" on storage.objects;
create policy "Admin upload charity assets" on storage.objects for insert to authenticated with check(bucket_id in('proofs','site-assets') and public.is_charity_admin());
drop policy if exists "Admin update charity assets" on storage.objects;
create policy "Admin update charity assets" on storage.objects for update to authenticated using(bucket_id in('proofs','site-assets') and public.is_charity_admin()) with check(bucket_id in('proofs','site-assets') and public.is_charity_admin());
drop policy if exists "Admin delete charity assets" on storage.objects;
create policy "Admin delete charity assets" on storage.objects for delete to authenticated using(bucket_id in('proofs','site-assets') and public.is_charity_admin());

do $$ begin alter publication supabase_realtime add table public.donations;
exception when duplicate_object then null;when undefined_object then raise notice 'Enable donations in Database > Publications > supabase_realtime';end $$;

insert into public.social_links(platform,url) values
('Telegram','https://t.me/slayersatish'),
('Instagram','https://www.instagram.com/slayersatish?fqnt=czF0Z2xvZHJmZ3Jh'),
('Discord','https://discord.gg/kNKqCcmwD'),
('YouTube','https://youtube.com/@satish_yt_live?si=Yf_JqIryCsf96VGg'),
('X','https://x.com/Satishkuma510'),
('Facebook','https://www.facebook.com/share/1E7rWyUQRs/')
on conflict do nothing;
insert into public.site_settings(key,value) values
('charity_name','Balaji Charity &™'),('hero_title','Small acts. Big change.'),
('hero_subtitle','Together, we can bring care, food and hope to people and animals who need it most.'),
('payment_note','Scan the QR code to pay. Payment claims are manually checked.'),
('thank_you_message','Thank you for your kindness! Your payment will appear after verification.'),
('footer_line','Small acts. Big change.')
on conflict(key) do nothing;

-- Create an admin in Authentication > Users first.
-- Then paste that user's UUID here and run this separately:
-- insert into public.admin_users(user_id) values ('YOUR-AUTH-USER-UUID');
