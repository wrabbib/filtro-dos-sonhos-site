// Checkout Integrado InfinitePay — Filtro dos Sonhos Pedras
// Requer variáveis de ambiente na Vercel (nunca segredos no código):
//   INFINITEPAY_HANDLE  -> InfiniteTag da loja, sem o $ (obrigatória p/ ativar)
//   INFINITEPAY_API_KEY -> chave inchk_ opcional, só servidor
// Sem INFINITEPAY_HANDLE responde 501 e o site envia o pedido pelo WhatsApp.
export default async function handler(req, res) {
  if (req.method !== "POST") return res.status(405).json({ error: "method" });
  const handle = (process.env.INFINITEPAY_HANDLE || "").replace(/^\$/, "").trim();
  if (!handle) return res.status(501).json({ error: "infinitepay_not_configured" });

  const { items, order_nsu, redirect_url } = req.body || {};
  if (!Array.isArray(items) || !items.length)
    return res.status(400).json({ error: "items_required" });
  // items: [{ description, quantity, price }] com price em centavos (inteiro > 0)
  for (const it of items) {
    if (!it.description || !Number.isInteger(it.quantity) || it.quantity < 1 ||
        !Number.isInteger(it.price) || it.price < 1)
      return res.status(400).json({ error: "invalid_item" });
  }

  const headers = { "Content-Type": "application/json" };
  if (process.env.INFINITEPAY_API_KEY)
    headers.Authorization = `Bearer ${process.env.INFINITEPAY_API_KEY}`;

  try {
    const r = await fetch("https://api.checkout.infinitepay.io/links", {
      method: "POST",
      headers,
      body: JSON.stringify({
        handle,
        items,
        order_nsu: order_nsu || `pedido-${Date.now()}`,
        redirect_url: redirect_url || undefined,
      }),
    });
    const data = await r.json().catch(() => ({}));
    if (!r.ok) return res.status(502).json({ error: "infinitepay_error", detail: data });
    const url = data.url || data.link || data.checkout_url;
    if (!url) return res.status(502).json({ error: "no_checkout_url", detail: data });
    return res.status(200).json({ url });
  } catch (e) {
    return res.status(502).json({ error: "infinitepay_unreachable" });
  }
}
