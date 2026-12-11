const TPL = __TPL__;
const words = Object.values(parse(body('Get vocab'), { words: {} }).words || {});
const cards = words.map(w => ({ id: String(w.fi).toLowerCase(), fi: w.fi, ar: w.ar || '', en: w.en || '', deck: w.chapter || 'أخرى', ex: w.example || '', mn: w.mnemonic || '' }));
const data = JSON.stringify(cards).replace(/<\//g, '<\\/');
const html = '<!doctype html><html lang="ar"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"></head><body>' + TPL.replace('__DATA__', () => data) + '</body></html>';
return [{ json: { html } }];
