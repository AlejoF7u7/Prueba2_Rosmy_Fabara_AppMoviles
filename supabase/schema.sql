-- Pegar completo en Supabase > SQL Editor > Run. Se puede ejecutar más de una vez.

create table if not exists public.mensajes (
  id uuid primary key default gen_random_uuid(),
  autor_id text not null check (autor_id in ('andinista-1', 'rescatista-1', 'sistema')),
  texto text not null check (char_length(texto) between 1 and 1000),
  creado_en timestamptz not null default now()
);

-- 'sistema' es el autor de los mensajes que deja la app en el chat
-- ("el andinista está bien", alertas). Se reemplaza la regla para que las
-- bases creadas antes también lo acepten.
alter table public.mensajes drop constraint if exists mensajes_autor_id_check;
alter table public.mensajes add constraint mensajes_autor_id_check
  check (autor_id in ('andinista-1', 'rescatista-1', 'sistema'));

-- Una fila por andinista: siempre la última posición.
create table if not exists public.posiciones (
  andinista_id text primary key check (andinista_id = 'andinista-1'),
  lat double precision not null check (lat between -90 and 90),
  lng double precision not null check (lng between -180 and 180),
  altitud double precision,
  registrado_en timestamptz not null
);

create table if not exists public.alertas (
  id text primary key,
  andinista_id text not null check (andinista_id = 'andinista-1'),
  lat double precision,
  lng double precision,
  altitud double precision,
  posicion_en timestamptz,
  estado text not null default 'activa' check (estado in ('activa', 'atendida')),
  creado_en timestamptz not null default now()
);

-- La app no usa Auth, así que entra con el rol anon. Estas políticas le dan
-- solo lo que necesita: en ninguna tabla puede borrar.
grant usage on schema public to anon;
grant select, insert on public.mensajes to anon;
grant select, insert, update on public.posiciones, public.alertas to anon;

alter table public.mensajes enable row level security;
alter table public.posiciones enable row level security;
alter table public.alertas enable row level security;

drop policy if exists "leer mensajes" on public.mensajes;
drop policy if exists "enviar mensajes" on public.mensajes;
create policy "leer mensajes" on public.mensajes for select to anon using (true);
create policy "enviar mensajes" on public.mensajes for insert to anon with check (true);

drop policy if exists "leer posiciones" on public.posiciones;
drop policy if exists "crear posiciones" on public.posiciones;
drop policy if exists "actualizar posiciones" on public.posiciones;
create policy "leer posiciones" on public.posiciones for select to anon using (true);
create policy "crear posiciones" on public.posiciones for insert to anon with check (true);
create policy "actualizar posiciones" on public.posiciones for update to anon using (true) with check (true);

drop policy if exists "leer alertas" on public.alertas;
drop policy if exists "crear alertas" on public.alertas;
drop policy if exists "actualizar alertas" on public.alertas;
create policy "leer alertas" on public.alertas for select to anon using (true);
create policy "crear alertas" on public.alertas for insert to anon with check (true);
create policy "actualizar alertas" on public.alertas for update to anon using (true) with check (true);

-- Activa el tiempo real en las tres tablas.
do $$
declare tabla text;
begin
  foreach tabla in array array['mensajes', 'posiciones', 'alertas'] loop
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = tabla
    ) then
      execute format('alter publication supabase_realtime add table public.%I', tabla);
    end if;
  end loop;
end $$;
