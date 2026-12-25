// Config pública do backend (Supabase) — Filtro dos Sonhos Pedras
// Variáveis de ambiente na Vercel:
//   SUPABASE_URL       -> https://<ref>.supabase.co
//   SUPABASE_ANON_KEY  -> chave anon/publishable (pública, protegida por RLS)
// NUNCA coloque service_role aqui. Sem as variáveis, o site usa o catálogo
// de exemplo embutido e o painel mostra o passo de configuração.
export default function handler(req, res) {
  res.setHeader("Cache-Control", "no-store");
  res.status(200).json({
    supabaseUrl: process.env.SUPABASE_URL || "",
    supabaseAnonKey: process.env.SUPABASE_ANON_KEY || "",
  });
}
