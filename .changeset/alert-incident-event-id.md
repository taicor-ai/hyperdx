---
'@hyperdx/api': patch
---

fix: give each alert incident its own webhook `eventId`. Repeats and the resolve of one incident keep the same `eventId`, and the next incident of the same alert gets a new one, so receivers that thread on it no longer hide a new incident under an old thread.
