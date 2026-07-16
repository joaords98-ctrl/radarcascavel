// Geografia do radar — foco em CASCAVEL (PR), preparado para expandir para todo o Paraná.
//
// Para ampliar a abrangência no futuro, basta trocar SCOPE para 'parana':
// todas as cidades da lista PR_CITIES passam a ser aceitas.

export type GeoMatch = {
  allowed: boolean;
  city: string | null;
  region: string | null;
  reason: string;
};

// 'cascavel' = aceita apenas notícias com contexto de Cascavel (e região Oeste como apoio).
// 'parana'   = aceita qualquer cidade/marcador do Paraná.
const SCOPE: 'cascavel' | 'parana' = 'cascavel';

const FOCUS_CITY = 'Cascavel';
const FOCUS_REGION = 'Oeste';

// Distritos e localidades de Cascavel — contam como a própria cidade.
const CASCAVEL_DISTRICTS = ['Juvinópolis', 'Rio do Salto', 'Sede Alvorada', 'Espigão Azul', 'São Salvador'];

// Instituições fortemente ligadas a Cascavel: se aparecem, a pauta interessa
// mesmo sem citar a cidade no título.
const CASCAVEL_INSTITUTION_MARKERS = [
  'prefeitura de cascavel', 'camara de cascavel', 'câmara de cascavel',
  'unioeste', 'huop', 'hospital universitario do oeste', 'hospital universitário do oeste',
  'coopavel', 'show rural', 'expovel', 'fc cascavel', 'cascavel futsal', 'stein cascavel',
  'aeroporto de cascavel', 'lago municipal de cascavel', 'ceonc',
];

// Cidades do Paraná (usadas para marcar cidade/região e para o modo 'parana').
const PR_CITIES: Array<{ name: string; region: string; aliases?: string[] }> = [
  { name: 'Cascavel', region: 'Oeste' },
  // Oeste do Paraná
  { name: 'Toledo', region: 'Oeste' },
  { name: 'Foz do Iguaçu', region: 'Oeste', aliases: ['Foz do Iguacu'] },
  { name: 'Marechal Cândido Rondon', region: 'Oeste', aliases: ['Marechal Candido Rondon', 'Marechal Rondon'] },
  { name: 'Medianeira', region: 'Oeste' },
  { name: 'Palotina', region: 'Oeste' },
  { name: 'Assis Chateaubriand', region: 'Oeste' },
  { name: 'Guaíra', region: 'Oeste', aliases: ['Guaira'] },
  { name: 'Santa Helena', region: 'Oeste' },
  { name: 'Matelândia', region: 'Oeste', aliases: ['Matelandia'] },
  { name: 'São Miguel do Iguaçu', region: 'Oeste', aliases: ['Sao Miguel do Iguacu'] },
  { name: 'Missal', region: 'Oeste' },
  { name: 'Corbélia', region: 'Oeste', aliases: ['Corbelia'] },
  { name: 'Cafelândia', region: 'Oeste', aliases: ['Cafelandia'] },
  { name: 'Santa Tereza do Oeste', region: 'Oeste' },
  { name: 'Céu Azul', region: 'Oeste', aliases: ['Ceu Azul'] },
  { name: 'Catanduvas', region: 'Oeste' },
  { name: 'Guaraniaçu', region: 'Oeste', aliases: ['Guaraniacu'] },
  { name: 'Capitão Leônidas Marques', region: 'Oeste', aliases: ['Capitao Leonidas Marques'] },
  { name: 'Três Barras do Paraná', region: 'Oeste', aliases: ['Tres Barras do Parana'] },
  { name: 'Boa Vista da Aparecida', region: 'Oeste' },
  { name: 'Lindoeste', region: 'Oeste' },
  { name: 'Ibema', region: 'Oeste' },
  { name: 'Braganey', region: 'Oeste' },
  { name: 'Campo Bonito', region: 'Oeste' },
  { name: 'Nova Aurora', region: 'Oeste' },
  { name: 'Tupãssi', region: 'Oeste', aliases: ['Tupassi'] },
  { name: 'Vera Cruz do Oeste', region: 'Oeste' },
  { name: 'Diamante do Sul', region: 'Oeste' },
  { name: 'Ouro Verde do Oeste', region: 'Oeste' },
  { name: 'São Pedro do Iguaçu', region: 'Oeste', aliases: ['Sao Pedro do Iguacu'] },
  { name: 'Terra Roxa', region: 'Oeste' },
  { name: 'Formosa do Oeste', region: 'Oeste' },
  // Demais regiões (usadas quando SCOPE = 'parana')
  { name: 'Curitiba', region: 'RMC' },
  { name: 'Londrina', region: 'Norte' },
  { name: 'Maringá', region: 'Noroeste', aliases: ['Maringa'] },
  { name: 'Ponta Grossa', region: 'Campos Gerais' },
  { name: 'Francisco Beltrão', region: 'Sudoeste', aliases: ['Francisco Beltrao'] },
  { name: 'Pato Branco', region: 'Sudoeste' },
  { name: 'Umuarama', region: 'Noroeste' },
  { name: 'Campo Mourão', region: 'Centro-Oeste', aliases: ['Campo Mourao'] },
  { name: 'Guarapuava', region: 'Centro-Sul' },
  { name: 'Paranaguá', region: 'Litoral', aliases: ['Paranagua'] },
  { name: 'Apucarana', region: 'Norte' },
  { name: 'Arapongas', region: 'Norte' },
];

// Veículos locais de Cascavel e região: se a fonte é local, a pauta interessa.
const LOCAL_SOURCE_MARKERS = [
  // CGN — Central Gazeta de Notícias
  'cgn', 'central gazeta', 'cgn.inf.br',
  // CATVE
  'catve', 'catve.com',
  // Portal Tarobá
  'taroba', 'tarobá', 'portal taroba', 'portal tarobá', 'taroba.com.br',
  // Portal 24
  'portal 24', 'portal24', 'portal24.com.br',
  // SOT — Sistema Oeste de Telecomunicação
  'sot.inf.br', 'sistema oeste de telecomunicacao', 'sistema oeste de telecomunicação',
  // Preto no Branco
  'preto no branco', 'pretonobranco', 'pretonobranco.com.br',
  // Notícias Cascavel
  'noticias cascavel', 'notícias cascavel', 'noticiascascavel', 'noticiascascavel.com.br',
  // Paraná Oeste
  'parana oeste', 'paraná oeste', 'paranaoeste', 'paranaoeste.com.br',
  // Portal Estúdio 92
  'estudio 92', 'estúdio 92', 'portalestudio92', 'portalestudio92.com.br',
  // Jornal Voz do Oeste
  'voz do oeste', 'jornalvozdooeste', 'jornalvozdooeste.com.br',
  // O Paraná
  'o parana', 'o paraná', 'oparana.com.br',
  // CBN Cascavel
  'cbn cascavel', 'cbncascavel', 'cbncascaveloficial.com.br',
  // Rádio Colmeia
  'radio colmeia', 'rádio colmeia', 'radiocolmeia', 'radiocolmeia.com.br',
  // RPC Cascavel / Meio-Dia Paraná
  'rpc cascavel', 'meio-dia parana cascavel', 'meio-dia paraná cascavel',
  // Instagram locais
  'politicanewscascavel', 'politica news cascavel', 'política news cascavel',
  'jornalpitoco', 'jornal pitoco',
  // Contraponto
  'contraponto.jor.br',
  // Blog Politicamente
  'blog politicamente', 'blogpoliticamente', 'blogpoliticamente.com.br',
  // Observatório Social de Cascavel
  'observatorio social de cascavel', 'observatório social de cascavel', 'oscascavel', 'oscascavel.org.br',
  // Institucionais
  'cascavel.pr.gov.br', 'camaracascavel.pr.gov.br', 'unioeste.br',
  // Esporte
  'cascavelfutsal', 'cascavelfutsal.com.br',
];

// Marcadores do Paraná (estado) — usados no modo 'parana' e para desempate.
const PR_MARKERS = [
  'parana', 'paraná', 'paranaense', 'paranaenses', 'oeste do parana', 'oeste do paraná',
  'oeste paranaense', 'governo do parana', 'governo do paraná', 'alep', 'tjpr', 'mppr', 'mp-pr',
  'tce-pr', 'tcepr', 'pmpr', 'pcpr', 'defesa civil do parana', 'defesa civil do paraná',
  'aen.pr.gov.br', 'agencia estadual de noticias', 'agência estadual de notícias',
];

// Marcadores de outros estados — se aparecem sem contexto local, a notícia é descartada.
const OTHER_STATE_MARKERS = [
  'santa catarina', 'catarinense', 'florianopolis', 'florianópolis', 'joinville', 'blumenau',
  'ceara', 'ceará', 'fortaleza', 'sobral', 'juazeiro do norte',
  'sao paulo', 'são paulo', 'rio de janeiro', 'minas gerais', 'rio grande do sul', 'porto alegre',
  'bahia', 'pernambuco', 'goias', 'goiás', 'mato grosso', 'mato grosso do sul', 'paraiba', 'paraíba',
  'rio grande do norte', 'alagoas', 'sergipe', 'piaui', 'piauí', 'maranhao', 'maranhão', 'amazonas',
  'pará', 'acre', 'rondonia', 'rondônia', 'roraima', 'amapa', 'amapá', 'tocantins',
  'espirito santo', 'espírito santo', 'distrito federal', 'brasilia', 'brasília',
];

const REGION_PATTERNS: Array<{ region: string; patterns: string[] }> = [
  { region: 'Oeste', patterns: ['oeste do parana', 'oeste do paraná', 'oeste paranaense', 'regiao oeste do parana', 'região oeste do paraná'] },
  { region: 'Sudoeste', patterns: ['sudoeste do parana', 'sudoeste do paraná', 'sudoeste paranaense'] },
  { region: 'Noroeste', patterns: ['noroeste do parana', 'noroeste do paraná', 'noroeste paranaense'] },
  { region: 'Norte', patterns: ['norte do parana', 'norte do paraná', 'norte pioneiro'] },
  { region: 'Campos Gerais', patterns: ['campos gerais'] },
  { region: 'Centro-Sul', patterns: ['centro-sul do parana', 'centro-sul do paraná'] },
  { region: 'RMC', patterns: ['regiao metropolitana de curitiba', 'região metropolitana de curitiba', 'grande curitiba'] },
  { region: 'Litoral', patterns: ['litoral do parana', 'litoral do paraná'] },
];

// Rodovias do Paraná (PR-xxx) e federais que cortam o estado/região de Cascavel.
const PR_ROAD_REGEX = /\b(pr[-\s]?\d{3}|br[-\s]?(277|369|467|163|373|376|476|158))\b/i;
const OUT_OF_STATE_GOV_DOMAIN = /(^|\.)(ac|al|am|ap|ba|ce|df|es|go|ma|mg|ms|mt|pa|pb|pe|pi|rj|rn|ro|rr|rs|sc|se|sp|to)\.gov\.br$/i;

function normalize(input: string) {
  return input
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .replace(/[^a-z0-9\s.-]/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

function containsPhrase(text: string, phrase: string) {
  const normalizedPhrase = normalize(phrase);
  if (!normalizedPhrase) return false;
  // Fronteira de palavra: evita casar a frase dentro de outra palavra/composição.
  const escaped = normalizedPhrase.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  const boundary = new RegExp(`(^|[^a-z0-9])${escaped}([^a-z0-9]|$)`);
  return boundary.test(text);
}

// "cascavel" também é o nome da cobra e de um município do Ceará.
// Remove menções claramente não-locais antes de detectar a cidade.
function stripFalseCascavel(text: string) {
  return text
    .replace(/\b(cobra|serpente|jararaca e)\s+cascavel\b/g, ' ')
    .replace(/\bcascavel\s*\(?\s*ce\s*\)?\b/g, ' ')
    .replace(/\bcascavel\s*,?\s*(no\s+)?ceara\b/g, ' ')
    .replace(/\bpicad[ao]\s+(por|de)\s+cascavel\b/g, ' ');
}

function mentionsFocusCity(rawText: string) {
  const text = stripFalseCascavel(normalize(rawText));
  if (containsPhrase(text, FOCUS_CITY)) return true;
  if (CASCAVEL_DISTRICTS.some((d) => containsPhrase(text, d))) return true;
  if (CASCAVEL_INSTITUTION_MARKERS.some((m) => containsPhrase(text, m))) return true;
  return false;
}

function detectCity(rawText: string) {
  const text = stripFalseCascavel(normalize(rawText));
  for (const city of PR_CITIES) {
    const names = [city.name, ...(city.aliases ?? [])];
    if (names.some((name) => containsPhrase(text, name))) return city;
  }
  return null;
}

function detectRegion(rawText: string) {
  const text = normalize(rawText);
  for (const region of REGION_PATTERNS) {
    if (region.patterns.some((pattern) => containsPhrase(text, pattern))) return region.region;
  }
  return null;
}

function hasPrMarker(rawText: string) {
  const text = normalize(rawText);
  return PR_MARKERS.some((marker) => containsPhrase(text, marker)) || PR_ROAD_REGEX.test(rawText);
}

function hasLocalSource(rawText: string) {
  const text = normalize(rawText);
  return LOCAL_SOURCE_MARKERS.some((marker) => containsPhrase(text, marker));
}

function hasOtherStateMarker(rawText: string) {
  const text = normalize(rawText);
  return OTHER_STATE_MARKERS.some((marker) => containsPhrase(text, marker));
}

export function isOutOfStateGovDomain(domain?: string | null) {
  if (!domain) return false;
  return OUT_OF_STATE_GOV_DOMAIN.test(domain.toLowerCase().replace(/^www\./, ''));
}

export function classifyLocalNews(input: {
  title: string;
  summary?: string | null;
  sourceName?: string | null;
  sourceDomain?: string | null;
  queryCity?: string | null;
  queryRegion?: string | null;
}): GeoMatch {
  const fullText = `${input.title} ${input.summary ?? ''} ${input.sourceName ?? ''} ${input.sourceDomain ?? ''}`;
  const focusMatch = mentionsFocusCity(fullText);
  const cityMatch = detectCity(fullText);
  const regionMatch = detectRegion(fullText);
  const sourceLooksLocal = hasLocalSource(fullText);
  const prMarker = hasPrMarker(fullText);
  const otherState = hasOtherStateMarker(fullText) || isOutOfStateGovDomain(input.sourceDomain);
  const queryCityAppears = input.queryCity ? containsPhrase(normalize(fullText), input.queryCity) : false;

  // Notícia claramente de outro estado, sem nenhum contexto local: descarta.
  if (otherState && !focusMatch && !regionMatch && !prMarker && !sourceLooksLocal) {
    return { allowed: false, city: null, region: null, reason: 'fora_do_parana' };
  }

  if (SCOPE === 'cascavel') {
    if (focusMatch) return { allowed: true, city: FOCUS_CITY, region: FOCUS_REGION, reason: 'cascavel' };
    // Região Oeste: Cascavel é o polo — pauta regional costuma interessar à redação.
    if (regionMatch === 'Oeste') return { allowed: true, city: cityMatch?.name ?? null, region: 'Oeste', reason: 'regiao_oeste' };
    // Fonte local falando de outro assunto: mantém no radar com tag da cidade detectada.
    if (sourceLooksLocal) return { allowed: true, city: cityMatch?.name ?? input.queryCity ?? null, region: cityMatch?.region ?? FOCUS_REGION, reason: 'fonte_local' };
    if (queryCityAppears) return { allowed: true, city: input.queryCity ?? null, region: input.queryRegion ?? null, reason: 'cidade_da_busca' };
    return { allowed: false, city: cityMatch?.name ?? null, region: cityMatch?.region ?? null, reason: 'sem_contexto_cascavel' };
  }

  // SCOPE === 'parana'
  if (cityMatch) return { allowed: true, city: cityMatch.name, region: cityMatch.region, reason: 'cidade_pr' };
  if (regionMatch) return { allowed: true, city: null, region: regionMatch, reason: 'regiao_pr' };
  if (prMarker) return { allowed: true, city: null, region: input.queryRegion ?? 'PR', reason: 'marcador_pr' };
  if (sourceLooksLocal) return { allowed: true, city: input.queryCity ?? null, region: input.queryRegion ?? 'PR', reason: 'fonte_local' };
  if (queryCityAppears) return { allowed: true, city: input.queryCity ?? null, region: input.queryRegion ?? null, reason: 'cidade_da_busca' };
  return { allowed: false, city: null, region: null, reason: 'sem_contexto_pr' };
}

export const CITY_FILTERS = ['Cascavel', 'Toledo', 'Foz do Iguaçu', 'Marechal Cândido Rondon', 'Medianeira', 'Corbélia', 'Cafelândia', 'Santa Tereza do Oeste', 'Céu Azul', 'Catanduvas', 'Guaraniaçu', 'Palotina', 'Assis Chateaubriand', 'Guaíra', 'Curitiba', 'Londrina'];
