const msg = $('Telegram Trigger').first().json.message;
const key = Object.keys($input.first().binary || {})[0];
const buf = await this.helpers.getBinaryDataBuffer(0, key);
if (buf.length > 4500000) throw new Error('Image too large for the API (max ~5 MB). Send it as a normal photo, not as a file.');
const mt = (msg.document && /^image\/(png|jpeg|webp|gif)$/.test(msg.document.mime_type || '')) ? msg.document.mime_type : 'image/jpeg';
const PAGE = '\n\nTHIS MESSAGE IS A PHOTO from Bishu (a textbook page or his notebook). First decide what it is, then answer in Egyptian Arabic, plain text only (no markdown, no tables), short lines, under about 1500 characters:'
  + '\n(1) HANDWRITTEN ANSWERS in an exercise = HOMEWORK: one line per answer: written -> correct -> ✔/❌ + short reason. Never guess unclear text.'
  + '\n(2) VOCABULARY PAGE = list the words as "finnish = عربي (english)" grouped by section, add the verb/type notes printed on the page (for example (1), (3), + MIHIN), then tell him he can resend it with the caption "sanasto kpl X" to save the words.'
  + '\n(3) GRAMMAR, READING TEXT, DIALOGUE or EXERCISE INSTRUCTIONS = teach it like a teacher in class: what the task asks (translate the task), the new words with meanings, the rule in short lines with 2-3 examples from the page. Do NOT give the answers to exercises he has not tried unless he asks for them.'
  + '\nText that is cut off, covered or unclear: say exactly what is cut off, never guess it.'
  + '\nAlways finish with ONE question for him to answer (retrieval practice).'
  + '\nAt the very end add ONE final line exactly like this: "MISTAKES: pattern 1 | pattern 2" (short English grammar patterns he got wrong, only for homework) or "MISTAKES: none".';
const request = {
  model: __MODEL__,
  max_tokens: 3000,
  system: $('Build prompt').first().json.system + PAGE,
  messages: [{ role: 'user', content: [
    { type: 'image', source: { type: 'base64', media_type: mt, data: buf.toString('base64') } },
    { type: 'text', text: msg.caption || 'Teach me this page.' }
  ] }]
};
return [{ json: { body: request } }];
