-- لبن وقشطوطة: قاعدة بيانات إدارة المنيو
-- نفّذ هذا الملف من Supabase SQL Editor مرة واحدة.

create extension if not exists pgcrypto;

create table if not exists public.menu_products (
  id text primary key,
  name text not null check (char_length(trim(name)) between 2 and 100),
  category text not null check (char_length(trim(category)) between 2 and 50),
  description text not null default '' check (char_length(description) <= 300),
  price integer not null check (price > 0),
  image_url text,
  is_available boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.menu_products enable row level security;

drop policy if exists "Public can read available products" on public.menu_products;
create policy "Public can read available products"
on public.menu_products for select
to anon, authenticated
using (is_available = true);

drop policy if exists "Authenticated admins can read all products" on public.menu_products;
create policy "Authenticated admins can read all products"
on public.menu_products for select
to authenticated
using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Authenticated admins can insert products" on public.menu_products;
create policy "Authenticated admins can insert products"
on public.menu_products for insert
to authenticated
with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Authenticated admins can update products" on public.menu_products;
create policy "Authenticated admins can update products"
on public.menu_products for update
to authenticated
using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Authenticated admins can delete products" on public.menu_products;
create policy "Authenticated admins can delete products"
on public.menu_products for delete
to authenticated
using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

insert into public.menu_products (id, name, category, description, price, is_available, sort_order)
values
('1','قشطوطة مانجو','قشطوطة','كيك وقشطة كريمية مع مانجو طازجة وصوص لبن.',6000,true,1),
('2','قشطوطة كراميل','قشطوطة','قشطة غنية وصوص كراميل ذهبي.',5000,true,2),
('3','رز بلبن لوتس','رز بلبن','رز بلبن كريمي مع لوتس وبسكويت مقرمش.',5500,true,3),
('4','رز بلبن كراميل','رز بلبن','رز بلبن طبيعي بصوص الكراميل.',4500,true,4),
('5','كشري حلو مكس','كشري حلو','طبقات حلوى وفواكه ومكسرات وصوصات.',6500,true,5),
('6','كنافة بالقشطة','كنافة','كنافة ذهبية محشوة قشطة وقطر خفيف.',6000,true,6),
('7','عصير مانجو','مشروبات','عصير طبيعي بارد.',4000,true,7)
on conflict (id) do nothing;

-- مخزن صور المنتجات: عام للقراءة، والمستخدم المسجّل فقط يرفع/يحدّث/يحذف.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('menu-products','menu-products',true,5242880,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public = true, file_size_limit = 5242880,
  allowed_mime_types = array['image/jpeg','image/png','image/webp'];

drop policy if exists "Public can view menu product images" on storage.objects;
create policy "Public can view menu product images"
on storage.objects for select
to anon, authenticated
using (bucket_id = 'menu-products' and (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Authenticated admins can upload menu product images" on storage.objects;
create policy "Authenticated admins can upload menu product images"
on storage.objects for insert
to authenticated
with check (bucket_id = 'menu-products' and (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Authenticated admins can update menu product images" on storage.objects;
create policy "Authenticated admins can update menu product images"
on storage.objects for update
to authenticated
using (bucket_id = 'menu-products' and (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
with check (bucket_id = 'menu-products' and (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Authenticated admins can delete menu product images" on storage.objects;
create policy "Authenticated admins can delete menu product images"
on storage.objects for delete
to authenticated
using (bucket_id = 'menu-products' and (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
