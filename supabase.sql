-- Sara's Karaoke: tabla única de "documentos" + permisos para la fiesta
create table if not exists public.docs (
  col text not null,          -- kids, songs, queue, scores, cfg, origs
  id text not null,
  data jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (col, id)
);

alter table public.docs enable row level security;

-- Permiso para que la página (llave publicable) use la tabla; RLS de abajo limita qué puede tocar
grant select, insert, update, delete on public.docs to anon;

-- Cualquiera con el link puede leer y escribir SOLO estas colecciones (app de fiesta, sin login)
drop policy if exists "leer" on public.docs;
create policy "leer" on public.docs for select to anon
  using (col in ('kids','songs','queue','scores','cfg','origs'));
drop policy if exists "crear" on public.docs;
create policy "crear" on public.docs for insert to anon
  with check (col in ('kids','songs','queue','scores','cfg','origs'));
drop policy if exists "editar" on public.docs;
create policy "editar" on public.docs for update to anon
  using (col in ('kids','songs','queue','scores','cfg','origs'))
  with check (col in ('kids','songs','queue','scores','cfg','origs'));
drop policy if exists "borrar" on public.docs;
create policy "borrar" on public.docs for delete to anon
  using (col in ('kids','songs','queue','scores','cfg','origs'));

-- Avisos en vivo (celulares <-> TV)
do $$ begin
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='docs') then
    alter publication supabase_realtime add table public.docs;
  end if;
end $$;
