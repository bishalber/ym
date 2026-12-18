const PROMPT = __PROMPT__;
const notes = (parse(body('Get notes'), { notes: [] }).notes || []).slice(-40).map(n => `- (${n.date}) ${n.text}`).join('\n') || '(none yet)';
const all = Object.values(parse(body('Get vocab'), { words: {} }).words || {});
const due = all.filter(w => w.due <= ymd(0));
const lesson = body('Get lesson');
const review = body('Get review');
const progress = body('Get progress').slice(0, 4000);
const lastPage = body('Get last page').slice(0, 7000);
const system = PROMPT
  + `\n\nTODAY: ${now.toFormat('cccc d LLLL yyyy, HH:mm')} (Helsinki)`
  + `\nVOCAB STATS: ${all.length} words saved, ${due.length} due for review today.`
  + (progress ? `\n\nPROGRESS NOTES (shared with Bishu's other tutoring sessions, e.g. Claude Code and other chats; trust them and continue from them):\n${progress}` : '')
  + `\n\nSAVED NOTES (progress, repeated mistakes, preferences):\n${notes}`
  + (lastPage ? `\n\nLAST PHOTO/PAGE YOU EXPLAINED (it was sent as a photo, so it is not in the chat history; his next message is probably the answer to the question at the end of it, so grade it):\n${lastPage}` : '')
  + (lesson ? `\n\nTODAY'S LESSON ALREADY SENT TO BISHU (continue from it, do not repeat it):\n${lesson}` : '')
  + (review ? `\n\nTODAY'S REVIEW QUESTION ALREADY SENT (grade his answer with vocab_grade):\n${review}` : '');
return [{ json: { system } }];
