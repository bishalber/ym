# Transfer log (Claude Code sessions -> bot)

## Built
- Portable teacher prompt: finnish-teacher-agent.md. Claude skill /teacher: .claude/skills/teacher/SKILL.md.
- This n8n bot: daily lesson 07:30, evening review 19:00, Telegram tutor with tools, spaced repetition, Nextcloud storage.
- 2026-12-11: study-page mode. ANY photo (or image sent as a file) is now explained like a class teacher, or checked if it
  has handwritten answers. The explanation is saved in meta/last-page.md and put in the next chat prompt, so the follow-up
  text answer is graded. meta/progress-notes.md is also read on every message (single source of truth shared with Claude Code).
  Caption "sanasto kpl X" still saves the words.

## Teaching rules agreed (do not drop)
Egyptian Arabic explanations; Finnish in Latin letters; ONE question at a time; never give the answer first;
if wrong: what was right, the fix, try again; praise only when correct; vocabulary with meanings;
short answers (phone); voice-dictation garble = Finnish attempts; never pretend to understand;
homework photos: written -> correct -> tick/cross, never guess unclear text; end of lesson: vocabulary +
3-line recap + PROGRESS NOTES.

## State
See progress-notes.md. The tutor cannot play audio (YKI listening is limited). Facebook / claude.ai share links cannot be read:
paste the text or send screenshots instead.
