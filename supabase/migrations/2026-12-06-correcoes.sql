-- Migração para bancos Supabase que JÁ existiam antes desta revisão.
-- Rode no SQL Editor. É idempotente: pode rodar mais de uma vez.

-- 1) Aceitar a loja "Nuuvem" na tabela games (o filtro do site já existia).
alter table games drop constraint if exists games_store_check;
alter table games
  add constraint games_store_check
  check (store in ('Instant Gaming', 'Steam', 'Epic Games', 'GOG', 'Nuuvem', 'Hardware'));

-- 2) Garantir a tabela produtos e a política de leitura pública.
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

drop policy if exists "Produtos ativos são públicos" on produtos;
create policy "Produtos ativos são públicos"
  on produtos for select
  using (ativo = true);

-- 3) Corrigir o link de afiliado do Slime Rancher (estava sem o parâmetro igr).
update games
set affiliate_url = 'https://www.instant-gaming.com/en/18347-buy-slime-rancher-pc-game-steam-latin-america/?igr=eupqs'
where slug = 'slime-rancher'
  and affiliate_url not like '%igr=eupqs%';
