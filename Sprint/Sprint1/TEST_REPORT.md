# Sprint 1 — Test Report (item 7.1)

Date: 2026-12-10. Build: `development` at PR #89 (item 6.6) plus the three fixes on `feature/7.1-test-fixes`.

## What was and was not tested

| Item asked | Result |
|---|---|
| iOS 17 simulator | **Not run. No iOS 17 runtime is installed.** |
| iOS 18 simulator | **Not run. No iOS 18 runtime is installed.** |
| iOS 26 simulator | Run on **iOS 26.5**. |
| Small phone | iPhone 17e (6.1 in). There is no smaller simulator installed (no 4.7 in phone). |
| Large phone | iPhone 17 Pro Max (6.9 in). |
| Default text size | Dynamic Type "Large" (`large`). |
| Largest accessibility text size | `accessibility-extra-extra-extra-large` (set with `simctl ui content_size`). |

Installed runtimes: iOS 26.3, 26.4, 26.5, 27.0, 27.2. To test iOS 17 and 18, install those runtimes (Xcode > Settings > Components), then rerun. I did not download them (several GB each).

## How it was tested

- The app code was not edited for the test. Day 0 was changed in the app, with the date picker of "Sudah muncul" (25 days back, then 23 days back for the second cycle).
- The flows were driven by a UI test harness (XCUITest) kept outside the repo. It taps by Indonesian labels, saves a screenshot at each step and checks for text outside the screen, overlapping text and English labels. The device language was Indonesian for the app.
- I looked at the screenshots of both phones at the largest text size.
- Not possible with this method: reading the booked alerts from iOS, seeing an alert fire, and the Live Activity.

## Results (iOS 26.5)

| Flow | Small phone, default | Small phone, largest | Large phone, default | Large phone, largest |
|---|---|---|---|---|
| 1. Onboarding, then shopping list (12 tools, "Perlu beli" shows Tokopedia and Shopee buttons, "Selanjutnya" off until all "Punya") | PASS | PASS | PASS | PASS |
| 2. Sprout check: "Belum", then "Sudah muncul" with an edited Day 0 date | PASS | PASS | PASS | PASS |
| 2b. Third "Belum" opens the "Tidak tumbuh" card | PASS | PASS | PASS | PASS |
| 3. Today home: tick a task, close and reopen, the tick stays (Wajib 14 -> 13 -> 13) | PASS | PASS | PASS | PASS |
| 4. PPM helper (advice, and the 0 liters message) | PASS | PASS | PASS | PASS |
| 5. "Ada masalah?" picker, the "Daun kuning" fix card, "Buka PPM helper" | PASS | PASS | PASS | PASS |
| 6. Harvest from day 21 ("Belum", "Ya", save without photo), then "Panen lagi" | PASS | PASS | PASS | PASS |
| 6b. Harvest, then "Tanam baru" from the harvest card | PASS | PASS | PASS | PASS |
| 7. "Berhenti tanam" (skip the picker, reason "Mati"), then "Tanam baru" | PASS | PASS | PASS | PASS |
| 8. Soak timer and its Live Activity | **FAIL** | **FAIL** | **FAIL** | **FAIL** |

| iOS | Result |
|---|---|
| 17 | Not run (runtime not installed) |
| 18 | Not run (runtime not installed) |

Also checked: day numbers were right (Hari ke-25 after picking Day 0 25 days back, Hari ke-0 on a regrow, "3 hari lagi panen"). The automatic scan found no text outside the screen, no overlapping text and no English label in the app. No crash happened in any of the four runs.

Not covered, and not claimed:
- Alerts: whether alerts are booked and fire cannot be seen from a UI test. The booking is covered by the unit tests. Please check on a real phone.
- The shop buttons were checked to exist, not tapped. (In item 6.1 the Tokopedia link was opened with `simctl openurl` and showed the search.)
- The photo picker, "Panen lagi" a second time and the harvest of a regrow (they need real days to pass; Day 0 cannot be edited after the sprout check).
- The system permission prompt and the date picker follow the iPhone language, not the app.

## Small bugs fixed (branch `feature/7.1-test-fixes`, one commit each)

1. The task checkbox read "Square" to VoiceOver (English symbol name). It now says "Sudah dikerjakan" or "Belum dikerjakan".
2. PPM helper: the number pad has no Done key and covered the advice after "Hitung". "Hitung" now closes the keyboard, and dragging the list closes it too. Checked again after the fix.
3. The ruler picture on the "Tinggi sudah 20-25 cm?" card was a thin line that could not be seen. It is now a ruler icon. Checked again after the fix.

## Bigger bugs (not fixed)

**Bug 1. Text does not follow the iPhone text size (Dynamic Type).**
Steps: Settings > Display & Brightness > Text Size (or Accessibility > Larger Text) to the largest size, then open HiGrow. All app text stays the same small size. Only system parts (date picker, alerts) grow.
Cause: the fonts in `TextExtension.swift` use fixed sizes (`Font.system(size:)`).
Impact: people who need large text get no help. Needs a decision (text styles or scaled sizes) and a layout check afterwards, so it is not a small fix.

**Bug 2. The soak timer and its Live Activity cannot be started (flow 8).**
Steps: new install > onboarding > shopping list (all "Punya") > "Mulai Tanam". The "Benih di tempat gelap" screen has no timer, and nothing in the app starts the 1-hour soak timer. The code (`TimerService`, `TimerModel`, the widget) is still there but no screen calls it.
Cause: the old Persiapan Benih screen was the only caller and was removed in 3.3. BACKLOG has no item that brings the soak step back.
Impact: the soak timer and Live Activity cannot be tested or used.

**Bug 3. Dead end after the third "Belum".**
Steps (read from the code, not run again): "Mulai Tanam" > "Cek Kecambah" > "Belum" three times. The "Tidak tumbuh" card opens. Close it and open "Cek Kecambah" again: it shows the same card, and "Sudah muncul" is never offered again. The only way out is the menu "Berhenti tanam", then "Tanam baru".
Impact: someone who changes the seeds and sees sprouts cannot say so. Needs a product decision (a restart button, or allow "Sudah muncul" again).

**Bug 4. A Day 0 far in the past floods the home list with "Wajib" tasks.**
Steps: "Sudah muncul" > pick a date 25 days back. Home shows 14 open "Wajib" tasks from earlier phases, because setup tasks stay until done (decision B3).
Impact: matches the decision, but it is noisy for a late start ("Saya mulai kemarin" is fine; weeks back is not). Needs a product decision.

## Notes for the next pass

- Install the iOS 17 and iOS 18 runtimes and rerun the same harness.
- Check alerts on a real phone: the daily alert at the set hour, the "Cek kecambahmu" alert opening the sprout check, and no alert after "Berhenti tanam".
