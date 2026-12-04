// Cloudflare Worker: يتحقق من جلسة Supabase ثم يحفظ الصورة في R2.
// المتغيرات المطلوبة (Settings → Variables): SUPABASE_URL, SUPABASE_ANON_KEY, PUBLIC_URL
// الربط المطلوب (Settings → Bindings → R2 bucket): BUCKET

const MAX_BYTES = 5 * 1024 * 1024;
const TYPES = { 'image/jpeg': 'jpg', 'image/png': 'png', 'image/webp': 'webp' };

export default {
  async fetch(req, env) {
    const cors = {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Headers': 'authorization,content-type',
      'Access-Control-Allow-Methods': 'POST,OPTIONS',
    };
    if (req.method === 'OPTIONS') return new Response(null, { headers: cors });
    if (req.method !== 'POST') return new Response('method', { status: 405, headers: cors });

    const auth = req.headers.get('authorization') || '';
    const who = await fetch(`${env.SUPABASE_URL}/auth/v1/user`, {
      headers: { authorization: auth, apikey: env.SUPABASE_ANON_KEY },
    });
    if (!who.ok) return new Response('unauthorized', { status: 401, headers: cors });
    const user = await who.json();

    const type = (req.headers.get('content-type') || '').split(';')[0];
    const ext = TYPES[type];
    if (!ext) return new Response('bad type', { status: 415, headers: cors });

    const body = await req.arrayBuffer();
    if (body.byteLength === 0 || body.byteLength > MAX_BYTES) {
      return new Response('bad size', { status: 413, headers: cors });
    }

    const key = `${user.id}/${crypto.randomUUID()}.${ext}`;
    await env.BUCKET.put(key, body, { httpMetadata: { contentType: type } });
    return Response.json({ url: `${env.PUBLIC_URL}/${key}` }, { headers: cors });
  },
};
