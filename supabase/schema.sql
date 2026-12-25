-- Filtro dos Sonhos Pedras — backend Supabase (Hipa Digital)
-- Como usar: Supabase > SQL Editor > cole tudo e rode uma vez.
-- Depois: Authentication > Users > Add user (e-mail da lojista + senha forte)
-- e insira o e-mail dela em public.admin_emails (último bloco).
-- Por fim, na Vercel: SUPABASE_URL e SUPABASE_ANON_KEY nas env vars.

create extension if not exists pgcrypto;

-- Quem pode administrar (escrita). Leitura pública é só de produto ativo.
create table if not exists public.admin_emails (
  email text primary key
);
alter table public.admin_emails enable row level security;
-- sem policies: ninguém lê/escreve via API; só pelo SQL Editor (postgres).

create or replace function public.is_admin()
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.admin_emails
    where lower(email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;

create table if not exists public.produtos (
  id uuid primary key default gen_random_uuid(),
  nome text not null,
  categoria text not null default 'colares'
    check (categoria in ('colares','brincos','aneis','pulseiras','pedras')),
  pedra text not null default '',
  preco numeric(10,2) not null default 0 check (preco >= 0),
  descricao text not null default '',
  extra text not null default '',
  tag text not null default '',
  foto_url text not null default '',
  destaque boolean not null default false,
  ativo boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.produtos enable row level security;

drop policy if exists produtos_leitura_publica on public.produtos;
create policy produtos_leitura_publica on public.produtos
  for select using (ativo = true or public.is_admin());

drop policy if exists produtos_escrita_admin on public.produtos;
create policy produtos_escrita_admin on public.produtos
  for all using (public.is_admin()) with check (public.is_admin());

-- Canal de Suporte do painel do cliente (alimenta o painel da Hipa Digital)
create table if not exists public.suporte_mensagens (
  id uuid primary key default gen_random_uuid(),
  loja text not null default 'Filtro dos Sonhos Pedras',
  autor_email text not null default '',
  mensagem text not null,
  resposta text,
  status text not null default 'aberta' check (status in ('aberta','respondida','fechada')),
  created_at timestamptz not null default now()
);
alter table public.suporte_mensagens enable row level security;

drop policy if exists suporte_admin on public.suporte_mensagens;
create policy suporte_admin on public.suporte_mensagens
  for all using (public.is_admin()) with check (public.is_admin());

-- Fotos dos produtos (upload pelo painel)
insert into storage.buckets (id, name, public)
values ('produtos', 'produtos', true)
on conflict (id) do nothing;

drop policy if exists produtos_fotos_leitura on storage.objects;
create policy produtos_fotos_leitura on storage.objects
  for select using (bucket_id = 'produtos');

drop policy if exists produtos_fotos_escrita on storage.objects;
create policy produtos_fotos_escrita on storage.objects
  for all using (bucket_id = 'produtos' and public.is_admin())
  with check (bucket_id = 'produtos' and public.is_admin());

-- >>> TROQUE pelo e-mail de login da lojista (e o do Wostton, se quiser):
-- insert into public.admin_emails (email) values
--   ('lojista@exemplo.com'),
--   ('hd_imperioreal@yahoo.com')
-- on conflict do nothing;
