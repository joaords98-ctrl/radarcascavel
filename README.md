# Radar Cascavel v1.0

Radar de notícias focado em **Cascavel (PR)**, derivado do Radar SC — O Catarina. Coleta pautas do Google News, classifica por geografia e categoria editorial, e gera rascunhos de matéria com IA (Gemini) na aba Produção.
 
## Rotas principais

- `/` — início simplificado
- `/clipping` — clipping do dia
- `/radar` — busca ativa por cidade/tema/rodovia
- `/escandalos` — radar de denúncias, contratos suspeitos e dinheiro público
- `/production` — fila de pautas escolhidas para publicação
- `/instagram` — fila Instagram
- `/stories` — pautas agrupadas
- `/admin/news` — notícias brutas
- `/competitors` — concorrência

## Foco geográfico

O radar aceita apenas pautas com contexto de **Cascavel** (cidade, distritos, instituições como Unioeste/HUOP/Coopavel) ou da **região Oeste do Paraná**. Notícias de outros estados — inclusive Cascavel (CE) e a cobra cascavel — são descartadas automaticamente.

Para expandir para **todo o Paraná** no futuro, troque uma linha em `lib/prGeo.ts`:

```ts
const SCOPE: 'cascavel' | 'parana' = 'parana';
```

A lista de cidades do PR já está pronta no mesmo arquivo.

## Marca do portal

O nome do veículo aparece no prompt do redator de IA, no Instagram e no clipping. Edite em **um único lugar**: `lib/brand.ts`.

## Veículos monitorados

CGN, CATVE, Portal Tarobá, Portal 24, SOT, Preto no Branco, Notícias Cascavel, Paraná Oeste, Estúdio 92, Voz do Oeste, O Paraná, CBN Cascavel, Rádio Colmeia, Contraponto, Blog Politicamente, Blog do Esmael, Jornal do Oeste, Gazeta do Povo (Cascavel), G1 PR (Cascavel), AEN-PR, Prefeitura e Câmara de Cascavel, Observatório Social, Unioeste e Cascavel Futsal.

Instagram (Política News Cascavel e Jornal Pitoco) e RPC/Globoplay não têm RSS — estão cadastrados como concorrentes para acompanhamento manual.

## Setup

### 1. Supabase (compartilhado com o Radar SC)

Este radar usa o **mesmo projeto Supabase** do Radar SC, mas com tabelas próprias prefixadas com `cv_` (`cv_news_items`, `cv_rss_queries`...). Os dados **não se misturam**.

Execute `supabase/RADAR_CASCAVEL_SETUP.sql` inteiro no SQL Editor do Supabase. Ele cria as tabelas e já popula 39 queries de coleta, 25 perfis de fontes e 14 cidades.

### 2. Vercel (novo projeto)

Crie um **novo projeto no Vercel** apontando para este repositório, com as mesmas variáveis de ambiente do Radar SC (mesmo Supabase, mesma `GEMINI_API_KEY`):

- `NEXT_PUBLIC_SUPABASE_URL`
- `SUPABASE_SERVICE_ROLE_KEY`
- `GEMINI_API_KEY`
- Demais variáveis de autenticação/cron usadas no Radar SC

### 3. Observações

- Algumas queries `site:` de portais menores podem não retornar resultados se o site não estiver indexado no Google News. Se uma query ficar sempre vazia, desative-a na tabela `cv_rss_queries` (`enabled = false`).
- O backlog do Radar SC vale aqui também: trocar `service_role` por `anon` + RLS, corrigir auth do cron (fail-open) e migrar para Git CLI.
