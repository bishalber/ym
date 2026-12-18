const TZ = 'Europe/Helsinki';
const body = (n) => { try { const j = $(n).first().json; return j.statusCode === 200 ? String(j.body || '') : ''; } catch (e) { return ''; } };
const parse = (s, d) => { try { const v = JSON.parse(s); return v || d; } catch (e) { return d; } };
const now = $now.setZone(TZ);
const ymd = (n) => now.plus({ days: n }).toFormat('yyyy-LL-dd');

// LLM provider shim: request nodes build an Anthropic-style request, toReq() converts it for Gemini when LLM === 'gemini';
// normRes() turns a Gemini response back into the Anthropic shape the readers expect.
const toReq = (r) => {
  if (LLM !== 'gemini') return { body: r };
  let system = r.system || '';
  const gc = { maxOutputTokens: r.max_tokens || 2048 };
  if (r.output_config && r.output_config.format) {
    gc.responseMimeType = 'application/json';
    system += '\n\nReturn ONLY valid JSON (no markdown fences) matching this JSON schema:\n' + JSON.stringify(r.output_config.format.schema);
  }
  const contents = r.messages.map(m => ({ role: m.role === 'assistant' ? 'model' : 'user',
    parts: (typeof m.content === 'string' ? [{ type: 'text', text: m.content }] : m.content).map(b => b.type === 'image'
      ? { inline_data: { mime_type: b.source.media_type, data: b.source.data } } : { text: b.text }) }));
  return { url: 'https://generativelanguage.googleapis.com/v1beta/models/' + r.model + ':generateContent',
           body: { systemInstruction: { parts: [{ text: system }] }, contents, generationConfig: gc } };
};
const normRes = (r) => {
  if (r && r.candidates) {
    const t = ((r.candidates[0] && r.candidates[0].content && r.candidates[0].content.parts) || []).map(p => p.text || '').join('');
    return { content: [{ type: 'text', text: t }] };
  }
  if (r && r.error && !Array.isArray(r.content)) return r;
  return r;
};
