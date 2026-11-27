-- =====================================================================
--  ZY3D — Schéma Supabase (à exécuter dans Supabase → SQL Editor)
--  Ré-exécutable sans risque. Ne crée et ne modifie QUE des objets
--  préfixés « zy3d » : aucune table, fonction ou règle existante
--  (BL Jewels ou autre projet) n'est touchée.
-- =====================================================================

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------------
--  ADMINISTRATEURS ZY3D (indépendants des admins des autres projets)
-- ---------------------------------------------------------------------
create table if not exists public.zy3d_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create or replace function public.zy3d_is_admin()
returns boolean language sql stable security definer set search_path = ''
as $$ select exists (select 1 from public.zy3d_admins where user_id = auth.uid()); $$;
revoke all on function public.zy3d_is_admin() from public, anon;
grant execute on function public.zy3d_is_admin() to authenticated;

-- ---------------------------------------------------------------------
--  CONTENUS DU SITE
-- ---------------------------------------------------------------------
create table if not exists public.zy3d_services (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 120),
  description text,
  tags text[] not null default '{}',
  image_url text,
  position int not null default 0,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.zy3d_collections (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 120),
  description text,
  image_url text,
  position int not null default 0,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.zy3d_products (
  id uuid primary key default gen_random_uuid(),
  collection_id uuid references public.zy3d_collections(id) on delete set null,
  name text not null check (char_length(name) between 1 and 160),
  description text,
  material text,
  price numeric(10,2) check (price is null or price >= 0),
  image_url text,
  position int not null default 0,
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create index if not exists zy3d_products_collection_idx on public.zy3d_products(collection_id);

create table if not exists public.zy3d_media (
  key text primary key check (key ~ '^[a-z0-9_]{1,60}$'),
  url text,
  updated_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------
--  DEMANDES / COMMANDES
-- ---------------------------------------------------------------------
create table if not exists public.zy3d_orders (
  id uuid primary key default gen_random_uuid(),
  order_no bigint generated always as identity,
  name text not null check (char_length(name) between 2 and 120),
  phone text not null check (char_length(phone) between 6 and 30),
  email text check (email is null or char_length(email) <= 160),
  service_id uuid references public.zy3d_services(id) on delete set null,
  product_id uuid references public.zy3d_products(id) on delete set null,
  item_label text not null check (char_length(item_label) between 1 and 200),
  description text not null check (char_length(description) between 5 and 4000),
  file_url text check (file_url is null or char_length(file_url) <= 600),
  quantity int not null default 1 check (quantity between 1 and 10000),
  estimate jsonb,
  status text not null default 'nouveau' check (status in ('nouveau','en_cours','pret','livre','annule')),
  admin_note text,
  price numeric(10,2) check (price is null or price >= 0),
  delivery_date date,
  seen_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint zy3d_orders_item_chk check (service_id is not null or product_id is not null)
);
create index if not exists zy3d_orders_created_idx on public.zy3d_orders(created_at desc);
create index if not exists zy3d_orders_service_idx on public.zy3d_orders(service_id);
create index if not exists zy3d_orders_product_idx on public.zy3d_orders(product_id);
create index if not exists zy3d_orders_delivery_idx on public.zy3d_orders(delivery_date);

create or replace function public.zy3d_touch_updated_at()
returns trigger language plpgsql set search_path = ''
as $$ begin new.updated_at = now(); return new; end $$;
drop trigger if exists zy3d_orders_touch on public.zy3d_orders;
create trigger zy3d_orders_touch before update on public.zy3d_orders
  for each row execute function public.zy3d_touch_updated_at();

-- ---------------------------------------------------------------------
--  SÉCURITÉ (RLS)
-- ---------------------------------------------------------------------
alter table public.zy3d_admins enable row level security;
alter table public.zy3d_services enable row level security;
alter table public.zy3d_collections enable row level security;
alter table public.zy3d_products enable row level security;
alter table public.zy3d_media enable row level security;
alter table public.zy3d_orders enable row level security;

drop policy if exists zy3d_admins_self on public.zy3d_admins;
create policy zy3d_admins_self on public.zy3d_admins for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists zy3d_services_public_read on public.zy3d_services;
create policy zy3d_services_public_read on public.zy3d_services for select to anon, authenticated using (active);
drop policy if exists zy3d_services_admin_all on public.zy3d_services;
create policy zy3d_services_admin_all on public.zy3d_services for all to authenticated using ((select public.zy3d_is_admin())) with check ((select public.zy3d_is_admin()));

drop policy if exists zy3d_collections_public_read on public.zy3d_collections;
create policy zy3d_collections_public_read on public.zy3d_collections for select to anon, authenticated using (active);
drop policy if exists zy3d_collections_admin_all on public.zy3d_collections;
create policy zy3d_collections_admin_all on public.zy3d_collections for all to authenticated using ((select public.zy3d_is_admin())) with check ((select public.zy3d_is_admin()));

drop policy if exists zy3d_products_public_read on public.zy3d_products;
create policy zy3d_products_public_read on public.zy3d_products for select to anon, authenticated using (active);
drop policy if exists zy3d_products_admin_all on public.zy3d_products;
create policy zy3d_products_admin_all on public.zy3d_products for all to authenticated using ((select public.zy3d_is_admin())) with check ((select public.zy3d_is_admin()));

drop policy if exists zy3d_media_public_read on public.zy3d_media;
create policy zy3d_media_public_read on public.zy3d_media for select to anon, authenticated using (true);
drop policy if exists zy3d_media_admin_all on public.zy3d_media;
create policy zy3d_media_admin_all on public.zy3d_media for all to authenticated using ((select public.zy3d_is_admin())) with check ((select public.zy3d_is_admin()));

-- Les visiteurs peuvent envoyer une demande, jamais la lire ni fixer prix / statut / date
drop policy if exists zy3d_orders_public_insert on public.zy3d_orders;
create policy zy3d_orders_public_insert on public.zy3d_orders for insert to anon, authenticated
  with check (status = 'nouveau' and admin_note is null and price is null and delivery_date is null and seen_at is null);
drop policy if exists zy3d_orders_admin_select on public.zy3d_orders;
create policy zy3d_orders_admin_select on public.zy3d_orders for select to authenticated using ((select public.zy3d_is_admin()));
drop policy if exists zy3d_orders_admin_update on public.zy3d_orders;
create policy zy3d_orders_admin_update on public.zy3d_orders for update to authenticated using ((select public.zy3d_is_admin())) with check ((select public.zy3d_is_admin()));
drop policy if exists zy3d_orders_admin_delete on public.zy3d_orders;
create policy zy3d_orders_admin_delete on public.zy3d_orders for delete to authenticated using ((select public.zy3d_is_admin()));

-- Temps réel : alertes de nouvelles demandes dans l'admin
do $$ begin
  alter publication supabase_realtime add table public.zy3d_orders;
exception when duplicate_object then null;
end $$;

-- ---------------------------------------------------------------------
--  STOCKAGE DES IMAGES (bucket dédié « zy3d »)
-- ---------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('zy3d', 'zy3d', true, 8388608, array['image/jpeg','image/png','image/webp','image/gif','image/avif'])
on conflict (id) do nothing;

drop policy if exists zy3d_storage_admin_select on storage.objects;
create policy zy3d_storage_admin_select on storage.objects for select to authenticated using (bucket_id = 'zy3d' and (select public.zy3d_is_admin()));
drop policy if exists zy3d_storage_admin_insert on storage.objects;
create policy zy3d_storage_admin_insert on storage.objects for insert to authenticated with check (bucket_id = 'zy3d' and (select public.zy3d_is_admin()));
drop policy if exists zy3d_storage_admin_update on storage.objects;
create policy zy3d_storage_admin_update on storage.objects for update to authenticated using (bucket_id = 'zy3d' and (select public.zy3d_is_admin())) with check (bucket_id = 'zy3d' and (select public.zy3d_is_admin()));
drop policy if exists zy3d_storage_admin_delete on storage.objects;
create policy zy3d_storage_admin_delete on storage.objects for delete to authenticated using (bucket_id = 'zy3d' and (select public.zy3d_is_admin()));

-- ---------------------------------------------------------------------
--  CONTENU DE DÉPART (uniquement si vide)
-- ---------------------------------------------------------------------
insert into public.zy3d_services (name, description, tags, position)
select * from (values
  ('Impression FDM', 'Robuste et économique, idéale pour les pièces fonctionnelles, supports, boîtiers et grandes pièces. Large choix de couleurs et de matériaux techniques.', array['PLA · PETG · ABS · TPU','Jusqu''à 30 cm','Couche 0,1 – 0,3 mm'], 1),
  ('Impression résine', 'Détails ultra-fins et surfaces lisses : figurines, bijoux, maquettes, dentaire et pièces de précision. Post-traitement UV inclus.', array['Précision 0,05 mm','Résine standard & tough','Finition lisse'], 2),
  ('Modélisation 3D', 'À partir d''un croquis, d''une photo ou d''une pièce cassée, nous créons un modèle 3D prêt à imprimer. Optimisation et réparation de fichiers existants.', array['Croquis → 3D','Rétro-conception','Réparation STL'], 3),
  ('Prototypage & petites séries', 'Testez vos concepts rapidement puis produisez de 1 à plusieurs centaines d''unités, sans moule ni minimum de commande.', array['Itérations rapides','Sans moule','Tarif dégressif'], 4),
  ('Finition & peinture', 'Ponçage, apprêt, peinture et vernis pour un rendu professionnel : vos pièces sont prêtes à être exposées, offertes ou vendues.', array['Ponçage','Peinture','Vernis'], 5)
) as v(name, description, tags, position)
where not exists (select 1 from public.zy3d_services);

insert into public.zy3d_collections (name, description, position)
select * from (values
  ('Pièces techniques', 'Supports, clips, engrenages et pièces de rechange.', 1),
  ('Déco & figurines', 'Objets design, lampes, figurines et trophées.', 2),
  ('Cadeaux personnalisés', 'Porte-clés, prénoms, logos en relief.', 3)
) as v(name, description, position)
where not exists (select 1 from public.zy3d_collections);

-- ---------------------------------------------------------------------
--  RÉALISATIONS (section « Nos réalisations » de la page d'accueil)
-- ---------------------------------------------------------------------
create table if not exists public.zy3d_showcase (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 120),
  description text check (description is null or char_length(description) <= 600),
  image_url text,
  position int not null default 0,
  active boolean not null default true,
  created_at timestamptz not null default now()
);
alter table public.zy3d_showcase enable row level security;
drop policy if exists zy3d_showcase_public_read on public.zy3d_showcase;
create policy zy3d_showcase_public_read on public.zy3d_showcase for select to anon, authenticated using (active);
drop policy if exists zy3d_showcase_admin_all on public.zy3d_showcase;
create policy zy3d_showcase_admin_all on public.zy3d_showcase for all to authenticated using ((select public.zy3d_is_admin())) with check ((select public.zy3d_is_admin()));

insert into public.zy3d_showcase (title, description, image_url, position)
select * from (values
  ('Sphère ajourée', 'Structure Voronoï imprimée en PLA, 12 cm. Pièce décorative légère et résistante.', 'images/realisations/1.webp', 1),
  ('Vase spirale', 'Vase torsadé imprimé en une seule paroi continue, finition mate.', 'images/realisations/2.webp', 2),
  ('Cube lattice', 'Étude de structure alvéolée : rigidité maximale pour un poids minimal.', 'images/realisations/3.webp', 3),
  ('Support mécanique', 'Pièce technique sur mesure en PETG, perçages prêts au montage.', 'images/realisations/4.webp', 4)
) as v(title, description, image_url, position)
where not exists (select 1 from public.zy3d_showcase);

-- ---------------------------------------------------------------------
--  COMPTE ADMIN ZY3D
--  1) Authentication → Users → « Add user » → « Create new user »
--     (e-mail zy3d@gmail.com + mot de passe, cochez « Auto Confirm User »)
--  2) Ré-exécutez ce script (ou seulement la ligne ci-dessous) :
-- ---------------------------------------------------------------------
insert into public.zy3d_admins (user_id)
select id from auth.users where lower(email) = 'zy3d@gmail.com'
on conflict do nothing;
