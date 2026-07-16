// Configuração central de marca do radar.
// Troque aqui o nome do portal e os textos aparecem em todo o sistema
// (prompt da redação por IA, Instagram, clipping, títulos de página).

export const BRAND = {
  // Nome do radar (ferramenta interna)
  radarName: 'Radar Cascavel',
  // Nome do portal/veículo que publica as matérias — EDITE AQUI quando definir a marca.
  portalName: 'Radar Cascavel',
  // Descrição curta do veículo, usada no prompt do redator de IA.
  portalDescription: 'portal de notícias de Cascavel, no Oeste do Paraná',
  // Local padrão quando a notícia não tem cidade identificada.
  defaultPlace: 'Cascavel',
  // Hashtags padrão para sugestões de Instagram.
  hashtags: ['#Cascavel', '#OesteDoParana', '#Parana'],
  // User-Agent usado na leitura de artigos-fonte.
  userAgent: 'Mozilla/5.0 (compatible; RadarCascavel/1.0)',
};
