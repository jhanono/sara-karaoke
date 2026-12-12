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
create policy "leer" on public.docs for select to anon
  using (col in ('kids','songs','queue','scores','cfg','origs'));
create policy "crear" on public.docs for insert to anon
  with check (col in ('kids','songs','queue','scores','cfg','origs'));
create policy "editar" on public.docs for update to anon
  using (col in ('kids','songs','queue','scores','cfg','origs'))
  with check (col in ('kids','songs','queue','scores','cfg','origs'));
create policy "borrar" on public.docs for delete to anon
  using (col in ('kids','songs','queue','scores','cfg','origs'));

-- Avisos en vivo (celulares <-> TV)
alter publication supabase_realtime add table public.docs;
