# Filtro dos Sonhos Pedras

Site com venda online — produzido por Hipa Digital.

## Estrutura
- `index.html` — loja (catálogo, sacola, checkout InfinitePay/WhatsApp)
- `painel.html` — painel da lojista em `/painel`: cadastro de produtos
  (criar, editar, excluir, mostrar/ocultar, destaque, foto) + canal de
  Suporte Hipa Digital
- `api/checkout.js` — Checkout Integrado InfinitePay
  (`INFINITEPAY_HANDLE`, `INFINITEPAY_API_KEY` opcional)
- `api/config.js` — expõe `SUPABASE_URL`/`SUPABASE_ANON_KEY` (públicas, RLS)
- `supabase/schema.sql` — tabelas `produtos`, `suporte_mensagens`,
  `admin_emails`, RLS e bucket de fotos

## Ativar o painel (uma vez)
1. Criar projeto Supabase da loja (conta hd_imperioreal).
2. SQL Editor: rodar `supabase/schema.sql`.
3. Authentication > Users: criar o login da lojista (e-mail + senha forte).
4. Inserir o e-mail dela em `public.admin_emails` (bloco no fim do SQL).
5. Vercel > projeto > Environment Variables: `SUPABASE_URL`,
   `SUPABASE_ANON_KEY` (anon/publishable — nunca service_role) e redeploy.

Sem o backend, a loja mostra o catálogo de exemplo (fotos/preços
ilustrativos) e o painel avisa o passo que falta. Com produtos ativos
cadastrados, a loja lê do Supabase automaticamente.
