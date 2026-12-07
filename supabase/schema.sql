-- Rode isso no Supabase: seu projeto > SQL Editor > New query > cole tudo > Run
-- Pode rodar mais de uma vez: os comandos são idempotentes.
-- Se o seu banco já existia antes, rode também supabase/migrations/2026-12-06-correcoes.sql.

-- ============================================================
-- JOGOS
-- ============================================================
create table if not exists games (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  store text not null default 'Instant Gaming'
    constraint games_store_check
    check (store in ('Instant Gaming', 'Steam', 'Epic Games', 'GOG', 'Nuuvem', 'Hardware')),
  cover_url text,
  affiliate_url text not null,
  original_price numeric(10,2),
  current_price numeric(10,2),
  lowest_ever boolean not null default false,
  sold_out boolean not null default false,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

-- Index pra ordenar por mais recentes rapidamente
create index if not exists games_created_at_idx on games (created_at desc);
create index if not exists games_store_idx on games (store);

-- Habilita Row Level Security (obrigatório no Supabase)
alter table games enable row level security;

-- Permite que QUALQUER pessoa (site público) LEIA os jogos ativos
drop policy if exists "Jogos ativos são públicos" on games;
create policy "Jogos ativos são públicos"
  on games for select
  using (active = true);

-- ============================================================
-- PRODUTOS (Aliexpress, Mercado Livre, Amazon, Shopee)
-- ============================================================
create table if not exists produtos (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  nome text not null,
  slug text unique,
  descricao text,
  imagem text,
  categoria text,
  loja text not null,
  link_afiliado text not null,
  ativo boolean not null default true
);

create index if not exists produtos_created_at_idx on produtos (created_at desc);
create index if not exists produtos_loja_idx on produtos (loja);

alter table produtos enable row level security;

-- Permite que QUALQUER pessoa (site público) LEIA os produtos ativos
drop policy if exists "Produtos ativos são públicos" on produtos;
create policy "Produtos ativos são públicos"
  on produtos for select
  using (ativo = true);

-- IMPORTANTE: não crie policy de insert/update/delete pública.
-- Você vai gerenciar jogos e produtos logado no painel do Supabase (Table Editor),
-- que usa sua permissão de dono do projeto e ignora RLS.
