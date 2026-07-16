-- ============================================================
-- RADAR CASCAVEL — setup completo
-- Tabelas com prefixo cv_ para conviver com o Radar SC no MESMO
-- projeto Supabase, sem misturar dados.
-- Execute este arquivo inteiro no SQL Editor do Supabase.
-- ============================================================

-- Radar SC — O Catarina
-- Execute este arquivo no SQL Editor do Supabase.
-- Depois configure as variáveis de ambiente no Vercel.

create extension if not exists pgcrypto;

create table if not exists cv_cities (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  region text not null,
  population_estimate integer,
  priority_weight numeric not null default 1,
  created_at timestamptz not null default now()
);

create table if not exists cv_competitors (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  instagram_handle text not null unique,
  region text,
  category text,
  followers_estimate text,
  contact_commercial text,
  priority integer not null default 3,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists cv_rss_queries (
  id uuid primary key default gen_random_uuid(),
  label text not null,
  query text not null,
  topic text,
  city text,
  region text,
  priority_weight numeric not null default 1,
  enabled boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists cv_news_items (
  id uuid primary key default gen_random_uuid(),
  external_id text not null unique,
  title text not null,
  link text not null unique,
  source_name text,
  source_url text,
  published_at timestamptz,
  summary text,
  query_label text,
  topic text,
  city text,
  region text,
  opportunity_score integer not null default 0,
  status text not null default 'novo' check (status in ('novo','reapurar','em_producao','publicado','descartado')),
  angle text,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists cv_interactors (
  id uuid primary key default gen_random_uuid(),
  instagram_handle text not null,
  profile_url text,
  source_profile text,
  city text,
  region text,
  temperature text not null default 'morno' check (temperature in ('frio','morno','quente','estrategico','ignorar')),
  interaction_type text,
  notes text,
  last_seen_at timestamptz default now(),
  created_at timestamptz not null default now()
);

create table if not exists cv_editorial_tasks (
  id uuid primary key default gen_random_uuid(),
  news_item_id uuid references cv_news_items(id) on delete cascade,
  task_type text not null,
  status text not null default 'pendente' check (status in ('pendente','fazendo','feito','cancelado')),
  assigned_to text,
  due_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists cv_cron_runs (
  id uuid primary key default gen_random_uuid(),
  job_name text not null,
  inserted_count integer not null default 0,
  skipped_count integer not null default 0,
  error_count integer not null default 0,
  errors jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_cv_news_score on cv_news_items(opportunity_score desc);
create index if not exists idx_cv_news_status on cv_news_items(status);
create index if not exists idx_cv_news_published on cv_news_items(published_at desc);
create index if not exists idx_cv_news_topic_city on cv_news_items(topic, city);
create index if not exists idx_cv_rss_enabled on cv_rss_queries(enabled);

-- Seed: principais cidades catarinenses para prioridade editorial.

-- Seed: concorrentes e fontes comerciais informadas.

-- Seed: buscas RSS por tema e cidade.
-- Radar SC v5 — Análise de concorrência e repercussão em outros veículos
-- Rode este arquivo no Supabase SQL Editor após a v4, ou rode o schema.sql completo em projeto novo.

alter table cv_news_items add column if not exists story_key text;
alter table cv_news_items add column if not exists source_domain text;
alter table cv_news_items add column if not exists media_mentions_count integer not null default 1;
alter table cv_news_items add column if not exists media_repercussion_score integer not null default 0;
alter table cv_news_items add column if not exists top_media_sources text[] not null default '{}'::text[];
alter table cv_news_items add column if not exists competitor_hits_count integer not null default 0;
alter table cv_news_items add column if not exists competitor_names text[] not null default '{}'::text[];
alter table cv_news_items add column if not exists competitor_notes text;

create index if not exists idx_cv_news_story_key on cv_news_items(story_key);
create index if not exists idx_cv_news_media_score on cv_news_items(media_repercussion_score desc);
create index if not exists idx_cv_news_source_domain on cv_news_items(source_domain);

create table if not exists cv_source_profiles (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  domain text unique,
  instagram_handle text,
  region text,
  category text,
  source_type text not null default 'portal',
  priority_weight integer not null default 3,
  is_competitor boolean not null default true,
  notes text,
  created_at timestamptz not null default now()
);

create index if not exists idx_cv_source_profiles_competitor on cv_source_profiles(is_competitor, priority_weight desc);

create or replace view cv_story_repercussion as
select
  n.story_key,
  min(n.title) as sample_title,
  max(n.published_at) as latest_published_at,
  count(*) as mentions_count,
  count(distinct coalesce(n.source_name, n.source_domain, 'Fonte não identificada')) as unique_sources_count,
  max(n.media_repercussion_score) as media_repercussion_score,
  max(n.opportunity_score) as max_opportunity_score,
  array_remove(array_agg(distinct n.source_name), null) as sources,
  array_remove(array_agg(distinct cn.competitor_name), null) as cv_competitors
from cv_news_items n
left join lateral unnest(coalesce(n.competitor_names, '{}'::text[])) as cn(competitor_name) on true
where n.story_key is not null
group by n.story_key;

-- Radar SC v5 — Análise de concorrência e repercussão em outros veículos
-- Rode este arquivo no Supabase SQL Editor após a v4, ou rode o schema.sql completo em projeto novo.

alter table cv_news_items add column if not exists story_key text;
alter table cv_news_items add column if not exists source_domain text;
alter table cv_news_items add column if not exists media_mentions_count integer not null default 1;
alter table cv_news_items add column if not exists media_repercussion_score integer not null default 0;
alter table cv_news_items add column if not exists top_media_sources text[] not null default '{}'::text[];
alter table cv_news_items add column if not exists competitor_hits_count integer not null default 0;
alter table cv_news_items add column if not exists competitor_names text[] not null default '{}'::text[];
alter table cv_news_items add column if not exists competitor_notes text;

create index if not exists idx_cv_news_story_key on cv_news_items(story_key);
create index if not exists idx_cv_news_media_score on cv_news_items(media_repercussion_score desc);
create index if not exists idx_cv_news_source_domain on cv_news_items(source_domain);

create table if not exists cv_source_profiles (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  domain text unique,
  instagram_handle text,
  region text,
  category text,
  source_type text not null default 'portal',
  priority_weight integer not null default 3,
  is_competitor boolean not null default true,
  notes text,
  created_at timestamptz not null default now()
);

create index if not exists idx_cv_source_profiles_competitor on cv_source_profiles(is_competitor, priority_weight desc);

create or replace view cv_story_repercussion as
select
  n.story_key,
  min(n.title) as sample_title,
  max(n.published_at) as latest_published_at,
  count(*) as mentions_count,
  count(distinct coalesce(n.source_name, n.source_domain, 'Fonte não identificada')) as unique_sources_count,
  max(n.media_repercussion_score) as media_repercussion_score,
  max(n.opportunity_score) as max_opportunity_score,
  array_remove(array_agg(distinct n.source_name), null) as sources,
  array_remove(array_agg(distinct cn.competitor_name), null) as cv_competitors
from cv_news_items n
left join lateral unnest(coalesce(n.competitor_names, '{}'::text[])) as cn(competitor_name) on true
where n.story_key is not null
group by n.story_key;

-- Radar SC v6 — Notícias do dia / janela recente
-- Rode depois da v5. O código passa a filtrar por RADAR_RECENT_HOURS, padrão 24h.

create index if not exists idx_cv_news_recent_published on cv_news_items(published_at desc) where published_at is not null;

-- Opcional: se quiser limpar visualmente notícias antigas já importadas como novas,
-- descomente a linha abaixo. Recomendo manter comentado para preservar histórico.
-- update cv_news_items set status = 'descartado' where published_at < now() - interval '7 days' and status = 'novo';

-- As consultas antigas continuam válidas. O código adiciona automaticamente when:1d no Google News
-- e ignora qualquer item com published_at fora da janela recente.

-- Radar SC v7 — campos opcionais para operação editorial.
-- Execute após schema.sql, v5_competition.sql e v6_recent_only.sql.

alter table cv_news_items
  add column if not exists official_source_url text,
  add column if not exists editorial_risk text default 'baixo' check (editorial_risk in ('baixo','medio','alto')),
  add column if not exists suggested_format text default 'site' check (suggested_format in ('site','feed','reels','story','apurar')),
  add column if not exists final_publication_url text,
  add column if not exists assigned_to text,
  add column if not exists deadline_at timestamptz;

create index if not exists idx_cv_news_editorial_risk on cv_news_items(editorial_risk);
create index if not exists idx_cv_news_suggested_format on cv_news_items(suggested_format);
create index if not exists idx_cv_news_deadline_at on cv_news_items(deadline_at);

-- Radar SC v8 — filtro Santa Catarina + busca por cidade/região + pauta equilibrada
-- Rode no Supabase SQL Editor depois da v7.

-- 1) Desativa as buscas antigas que misturavam política + segurança em todos os municípios.
-- Elas puxavam segurança demais e, às vezes, notícia de outros estados.

-- 2) Evita duplicar se você rodar este SQL mais de uma vez.

-- 3) Buscas estaduais equilibradas.

-- 4) Buscas por região. Ajuda a pegar matérias como Oeste/SC-155 mesmo quando não aparece uma cidade grande no título.

-- 5) Buscas por cidade, com categorias separadas para não vir só segurança pública.

-- 6) Limpeza conservadora de registros claramente de outros estados.
-- Mantém registros que mencionem Santa Catarina, cidades catarinenses ou rodovias SC/BR catarinenses.

-- 7) Reclassificação rápida de temas úteis para o painel.

-- Radar SC v9 — busca ativa + reforço de consultas por cidade/rodovia
-- Rode depois da v8. Pode rodar mais de uma vez.

-- Reclassifica vídeos/rodovias recentes que entraram como Geral/Segurança.

-- Radar SC v10 — Instagram Intelligence + reforço de buscas visuais
-- Opcional. Rode depois da v9 para melhorar pautas com vídeo, imagem, cidade e potencial de redes.

-- Ajuste de tema para pautas visuais que rendem Instagram.
-- Radar SC v11 — Clipping inteligente
-- Execute no Supabase depois das versões anteriores.

-- Campos opcionais para operação de clipping, sem quebrar dados antigos.
alter table cv_news_items add column if not exists clipping_priority text default 'normal';
alter table cv_news_items add column if not exists clipping_checked_at timestamptz;
alter table cv_news_items add column if not exists clipping_note text;

create index if not exists idx_cv_news_clipping_priority on cv_news_items(clipping_priority);
create index if not exists idx_cv_news_city_region_published on cv_news_items(city, region, published_at desc);

-- Tabela opcional para registrar resumos/copias do clipping por dia.
create table if not exists cv_clipping_reports (
  id uuid primary key default gen_random_uuid(),
  report_date date not null default current_date,
  period_hours integer not null default 24,
  title text not null default 'Clipping O Catarina',
  summary text,
  total_news integer not null default 0,
  total_stories integer not null default 0,
  urgent_count integer not null default 0,
  unpublished_count integer not null default 0,
  official_source_count integer not null default 0,
  created_at timestamptz not null default now()
);

create index if not exists idx_cv_clipping_reports_date on cv_clipping_reports(report_date desc, created_at desc);

-- Reforço de buscas para clipping amplo, não só segurança pública.

-- Marca notícias muito fortes para revisão de clipping.

-- v13 — Redação Enxuta / Enviar para pauta
alter table if exists cv_editorial_tasks
  add column if not exists notes text;

alter table if exists cv_editorial_tasks
  add column if not exists priority integer not null default 0;

create index if not exists idx_cv_editorial_tasks_type_status_created
  on cv_editorial_tasks(task_type, status, created_at desc);

create index if not exists idx_cv_editorial_tasks_news_status
  on cv_editorial_tasks(news_item_id, status);

-- Radar SC v13.1 — Fonte Donna da Notícia

-- Radar SC v13.2 — Portais estratégicos de Santa Catarina
-- Adiciona portais estaduais, regionais e nacionais com páginas/tags focadas em SC.

-- Evita duplicar consultas se o arquivo for rodado mais de uma vez.

-- Radar SC v13.3 — Portais Oeste/Regionais
-- Adiciona portais pedidos pelo usuário para ampliar cobertura do Oeste e notícias regionais de SC.

-- Evita duplicar consultas se o arquivo for rodado mais de uma vez.

-- Radar SC v13.4 — Fontes regionais e redes por praça
-- Cadastro ampliado de veículos regionais, rádios, TVs, portais e perfis sociais informados pelo usuário.
-- Observação: perfis de Instagram/Facebook ficam cadastrados como fontes sociais/concorrentes; o Radar não faz scraping de redes sociais.

-- Evita duplicar consultas se o arquivo for rodado mais de uma vez.

-- Como há mais fontes, o código v13.4 aumenta o limite de consultas carregadas pelo coletor para 140.

-- ===== v13.5 social watch =====
-- Radar SC v13.5 — Busca social assistida e fontes comunitárias
-- Cadastro de perfis de Instagram, páginas e grupos de Facebook informados pelo usuário.
-- Importante: o Radar NÃO faz scraping de Instagram/Facebook e não acessa grupos privados.
-- As redes entram como fontes de monitoramento, concorrência e busca assistida por links públicos/indexados.

-- Consultas de apoio: tentam captar repercussão pública citando essas fontes e cidades.
-- A busca automática principal continua vindo do Google News; Instagram/Facebook ficam como busca assistida na tela /social.

-- v13.10 escândalos SC
-- Radar SC v13.10 — Buscas de escândalos, denúncias e dinheiro público em Santa Catarina
-- Rode no Supabase após a v13.5+.


-- ============================================================
-- SEEDS — RADAR CASCAVEL
-- ============================================================

-- Cidades (Cascavel + Oeste do PR para expansão futura)
insert into cv_cities (name, region, population_estimate, priority_weight) values
  ('Cascavel', 'Oeste', 348051, 3),
  ('Toledo', 'Oeste', 142645, 1.2),
  ('Foz do Iguaçu', 'Oeste', 285415, 1.2),
  ('Marechal Cândido Rondon', 'Oeste', 51997, 1),
  ('Medianeira', 'Oeste', 46479, 1),
  ('Corbélia', 'Oeste', 16916, 1),
  ('Cafelândia', 'Oeste', 18535, 1),
  ('Santa Tereza do Oeste', 'Oeste', 10102, 1),
  ('Céu Azul', 'Oeste', 11736, 1),
  ('Catanduvas', 'Oeste', 9613, 1),
  ('Guaraniaçu', 'Oeste', 12291, 1),
  ('Palotina', 'Oeste', 33518, 1),
  ('Assis Chateaubriand', 'Oeste', 32649, 1),
  ('Guaíra', 'Oeste', 33310, 1)
on conflict (name) do nothing;

-- Queries do Google News — temáticas de Cascavel
insert into cv_rss_queries (label, query, topic, city, region, priority_weight, enabled) values
  ('Cascavel · geral', 'Cascavel Paraná', 'Geral', 'Cascavel', 'Oeste', 3, true),
  ('Cascavel · Prefeitura', 'Prefeitura de Cascavel', 'Política', 'Cascavel', 'Oeste', 3, true),
  ('Cascavel · Câmara', 'Câmara de Cascavel vereadores', 'Política', 'Cascavel', 'Oeste', 3, true),
  ('Cascavel · Saúde', 'Cascavel hospital saúde HUOP', 'Saúde', 'Cascavel', 'Oeste', 2.5, true),
  ('Cascavel · Segurança', 'Cascavel polícia operação prisão', 'Segurança', 'Cascavel', 'Oeste', 2.5, true),
  ('Cascavel · BR-277', 'acidente BR-277 Cascavel', 'Trânsito', 'Cascavel', 'Oeste', 2.5, true),
  ('Cascavel · Obras e trânsito', 'Cascavel obras trânsito interdição', 'Cidades', 'Cascavel', 'Oeste', 2, true),
  ('Cascavel · Educação', 'Cascavel escola educação creche', 'Educação', 'Cascavel', 'Oeste', 2, true),
  ('Cascavel · Unioeste', 'Unioeste Cascavel', 'Educação', 'Cascavel', 'Oeste', 1.5, true),
  ('Cascavel · Agro', 'Cascavel agronegócio Coopavel cooperativa', 'Economia', 'Cascavel', 'Oeste', 2, true),
  ('Cascavel · Show Rural', 'Show Rural Coopavel', 'Economia', 'Cascavel', 'Oeste', 1.5, true),
  ('Cascavel · Economia', 'Cascavel economia emprego indústria comércio', 'Economia', 'Cascavel', 'Oeste', 2, true),
  ('Cascavel · Esporte', '"FC Cascavel" OR "Cascavel Futsal" OR "Stein Cascavel"', 'Esporte', 'Cascavel', 'Oeste', 1.5, true),
  ('Cascavel · MPPR', 'MPPR Cascavel investigação', 'Escândalos/Denúncias', 'Cascavel', 'Oeste', 3, true),
  ('Cascavel · TCE-PR', 'TCE-PR Cascavel contrato licitação', 'Escândalos/Denúncias', 'Cascavel', 'Oeste', 3, true),
  ('Cascavel · Gaeco', 'Gaeco Cascavel operação', 'Escândalos/Denúncias', 'Cascavel', 'Oeste', 3, true),
  ('Oeste PR · regional', '"oeste do Paraná" Cascavel', 'Geral', null, 'Oeste', 1.5, true);

-- Queries do Google News — monitoramento direto dos veículos locais (site:)
-- Obs.: alguns sites menores podem não estar indexados no Google News; se uma
-- query retornar sempre vazia, desative-a pela tabela.
insert into cv_rss_queries (label, query, topic, city, region, priority_weight, enabled) values
  ('Veículo · CGN', 'site:cgn.inf.br', 'Concorrência', 'Cascavel', 'Oeste', 2.5, true),
  ('Veículo · CATVE', 'site:catve.com', 'Concorrência', 'Cascavel', 'Oeste', 2.5, true),
  ('Veículo · Portal Tarobá', 'site:taroba.com.br', 'Concorrência', 'Cascavel', 'Oeste', 2.5, true),
  ('Veículo · Portal 24', 'site:portal24.com.br', 'Concorrência', 'Cascavel', 'Oeste', 2, true),
  ('Veículo · SOT', 'site:sot.inf.br', 'Concorrência', 'Cascavel', 'Oeste', 2, true),
  ('Veículo · Preto no Branco', 'site:pretonobranco.com.br', 'Concorrência', 'Cascavel', 'Oeste', 2, true),
  ('Veículo · Notícias Cascavel', 'site:noticiascascavel.com.br', 'Concorrência', 'Cascavel', 'Oeste', 2, true),
  ('Veículo · Paraná Oeste', 'site:paranaoeste.com.br', 'Concorrência', 'Cascavel', 'Oeste', 2, true),
  ('Veículo · Estúdio 92', 'site:portalestudio92.com.br', 'Concorrência', 'Cascavel', 'Oeste', 2, true),
  ('Veículo · Voz do Oeste', 'site:jornalvozdooeste.com.br Cascavel', 'Concorrência', 'Cascavel', 'Oeste', 2, true),
  ('Veículo · O Paraná', 'site:oparana.com.br', 'Concorrência', 'Cascavel', 'Oeste', 2, true),
  ('Veículo · CBN Cascavel', 'site:cbncascaveloficial.com.br', 'Concorrência', 'Cascavel', 'Oeste', 2, true),
  ('Veículo · Rádio Colmeia', 'site:radiocolmeia.com.br', 'Concorrência', 'Cascavel', 'Oeste', 1.5, true),
  ('Veículo · Contraponto', 'site:contraponto.jor.br', 'Concorrência', 'Cascavel', 'Oeste', 1.5, true),
  ('Veículo · Blog Politicamente', 'site:blogpoliticamente.com.br', 'Política', 'Cascavel', 'Oeste', 1.5, true),
  ('Veículo · Blog do Esmael (Cascavel)', 'site:esmaelmorais.com.br Cascavel', 'Política', 'Cascavel', 'Oeste', 1.5, true),
  ('Veículo · Jornal do Oeste (Cascavel)', 'site:jornaldooeste.com.br Cascavel', 'Concorrência', 'Cascavel', 'Oeste', 1.5, true),
  ('Veículo · Gazeta do Povo (Cascavel)', 'Cascavel site:gazetadopovo.com.br', 'Concorrência', 'Cascavel', 'Oeste', 1.5, true),
  ('Veículo · G1 PR (Cascavel)', 'Cascavel site:g1.globo.com', 'Concorrência', 'Cascavel', 'Oeste', 2, true),
  ('Oficial · AEN-PR (Cascavel)', 'Cascavel site:aen.pr.gov.br', 'Governo', 'Cascavel', 'Oeste', 1.5, true),
  ('Oficial · Prefeitura (site)', 'site:cascavel.pr.gov.br', 'Governo', 'Cascavel', 'Oeste', 1.5, true),
  ('Oficial · Câmara (site)', 'site:camaracascavel.pr.gov.br', 'Governo', 'Cascavel', 'Oeste', 1.5, true);

-- Perfis de fontes/concorrentes locais
insert into cv_source_profiles (name, domain, instagram_handle, region, category, source_type, priority_weight, is_competitor, notes) values
  ('CGN — Central Gazeta de Notícias', 'cgn.inf.br', null, 'Oeste', 'Portal', 'portal', 3, true, 'Portal de referência em Cascavel'),
  ('CATVE', 'catve.com', null, 'Oeste', 'TV/Portal', 'portal', 3, true, 'TV e portal, Cascavel'),
  ('Portal Tarobá', 'taroba.com.br', null, 'Oeste', 'TV/Portal', 'portal', 3, true, 'TV Tarobá, Cascavel/Londrina'),
  ('Portal 24', 'portal24.com.br', null, 'Oeste', 'Portal', 'portal', 2, true, null),
  ('SOT — Sistema Oeste', 'sot.inf.br', null, 'Oeste', 'Rádio/Portal', 'portal', 2, true, null),
  ('Preto no Branco', 'pretonobranco.com.br', null, 'Oeste', 'Portal', 'portal', 2, true, null),
  ('Notícias Cascavel', 'noticiascascavel.com.br', null, 'Oeste', 'Portal', 'portal', 2, true, null),
  ('Paraná Oeste', 'paranaoeste.com.br', null, 'Oeste', 'Portal', 'portal', 2, true, null),
  ('Portal Estúdio 92', 'portalestudio92.com.br', null, 'Oeste', 'Portal', 'portal', 2, true, null),
  ('Jornal Voz do Oeste', 'jornalvozdooeste.com.br', null, 'Oeste', 'Jornal', 'portal', 2, true, null),
  ('O Paraná', 'oparana.com.br', null, 'Oeste', 'Jornal/Portal', 'portal', 2.5, true, 'Jornal tradicional de Cascavel'),
  ('CBN Cascavel', 'cbncascaveloficial.com.br', null, 'Oeste', 'Rádio', 'portal', 2, true, null),
  ('Rádio Colmeia', 'radiocolmeia.com.br', null, 'Oeste', 'Rádio', 'portal', 1.5, true, null),
  ('Contraponto', 'contraponto.jor.br', null, 'Oeste', 'Jornalismo independente', 'portal', 1.5, true, null),
  ('Blog Politicamente', 'blogpoliticamente.com.br', null, 'Oeste', 'Blog político', 'blog', 1.5, true, null),
  ('Blog do Esmael', 'esmaelmorais.com.br', null, 'PR', 'Blog político', 'blog', 1.5, false, 'Política estadual'),
  ('Jornal do Oeste', 'jornaldooeste.com.br', null, 'Oeste', 'Jornal', 'portal', 1.5, true, 'Sediado em Toledo'),
  ('Gazeta do Povo', 'gazetadopovo.com.br', null, 'PR', 'Jornal estadual', 'portal', 1.5, true, null),
  ('G1 Paraná', 'g1.globo.com', null, 'PR', 'Portal nacional', 'portal', 2, true, 'Filtrar por Cascavel'),
  ('AEN-PR', 'aen.pr.gov.br', null, 'PR', 'Oficial', 'oficial', 1.5, false, 'Agência do Governo do PR'),
  ('Prefeitura de Cascavel', 'cascavel.pr.gov.br', null, 'Oeste', 'Oficial', 'oficial', 2, false, null),
  ('Câmara de Cascavel', 'camaracascavel.pr.gov.br', null, 'Oeste', 'Oficial', 'oficial', 2, false, null),
  ('Observatório Social de Cascavel', 'oscascavel.org.br', null, 'Oeste', 'Fiscalização', 'oficial', 1.5, false, 'Fonte de pautas de controle social'),
  ('Unioeste', 'unioeste.br', null, 'Oeste', 'Universidade', 'oficial', 1.5, false, null),
  ('Cascavel Futsal', 'cascavelfutsal.com.br', null, 'Oeste', 'Esporte', 'oficial', 1, false, null)
on conflict (domain) do update set
  name = excluded.name, region = excluded.region, category = excluded.category,
  source_type = excluded.source_type, priority_weight = excluded.priority_weight,
  is_competitor = excluded.is_competitor, notes = excluded.notes;

-- Concorrentes no Instagram (perfis conhecidos)
insert into cv_competitors (name, instagram_handle, region, category, followers_estimate, contact_commercial, priority, notes) values
  ('Política News Cascavel', 'politicanewscascavel', 'Oeste', 'Política local', null, null, 1, 'Perfil de política de Cascavel no Instagram'),
  ('Jornal Pitoco', 'jornalpitoco', 'Oeste', 'Notícias locais', null, null, 1, 'Perfil de notícias de Cascavel no Instagram')
on conflict (instagram_handle) do nothing;
