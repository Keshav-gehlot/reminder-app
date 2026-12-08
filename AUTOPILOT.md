# AUTOPILOT — CyberTrack 12
## Queue
- [ ] 2. Migrate `package:flutter/material.dart` to `package:material_ui` (deprecated since Flutter 3.47) once youtube_player_iframe and speech_to_text also use material_ui. They currently import flutter/material, and material_ui has its own Theme/Material classes, so mixing them risks "No Material widget found" at runtime. Remove the 13 `// ignore: deprecated_member_use` comments then, and check the YouTube lesson player and voice sheet in the integration test.
- [ ] 3. Make CI's analyze step strict (drop `--no-fatal-infos`) so the tree stays clean. Run it on a branch first to check that CI's pinned Flutter 3.50.0 reports nothing that 3.50.2 doesn't.
- [ ] 4. Study section UI/UX pass: clearer lesson progress, empty states and loading states.
- [ ] 5. Review-date milestones: each research milestone gets an optional review date with a reminder; unit tests for the date logic.
- [ ] 6. Effort estimates on planner tasks (estimated vs logged hours) plus a weekly review screen summarising the week; unit tests.
- [ ] 7. Offline hardening: tests for last-write-wins merges, tombstones and concurrent edits in workspace_store.
- [ ] 8. Notification rescheduling: reschedule after sync, reboot and time-zone change; unit-test the schedule computation.
- [ ] 9. BLOCKED: needs Keshav – add the KEYSTORE_BASE64, KEYSTORE_PASSWORD and KEY_ALIAS repository secrets — CI APK signing (the workflow already uses them when present).
- [ ] 10. BLOCKED: needs Keshav – Supabase Google OAuth secret and secret rotation are done in the Supabase dashboard — Google sign-in.
- [x] 1. Make `flutter analyze` and the unit tests clean.
## Run log
- 2026-12-09 (IST) · app · Took `flutter analyze` from 50 infos to none: 34 `dart fix` rewrites (string interpolation, unneeded imports, one missing brace), `value`→`initialValue` on two dialog dropdowns (only changed by their own onChanged, so behaviour is the same), voice timeouts moved into SpeechListenOptions, and a targeted ignore on the 13 deprecated flutter/material imports. Tried the material_ui migration and reverted it: material_ui duplicates the Material classes, and youtube_player_iframe/speech_to_text still use flutter/material, so it couldn't be verified without a device (task 2). Created this queue. Local Flutter 3.50.2 (CI pins 3.50.0). · ad1b08b · tests: pass (33/33 unit; integration test not run, it needs an emulator) · skills: anthropic-skills:ponytail, engineering:testing-strategy · next: 2 (or 3 if the plugins have not moved) · blockers: CI signing secrets; Supabase Google secret
