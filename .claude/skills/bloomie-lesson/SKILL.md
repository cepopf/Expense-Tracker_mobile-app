---
name: bloomie-lesson
description: How to teach the next Bloomie lesson (ITCS259 Flutter + sqflite project). Use for every Bloomie lesson, code instruction, "ทำแล้ว/ผ่านแล้ว ต่อบท…" message, commit or push. It says where code goes, what the code style is, and that TASKS.md and docs/adr/ must be updated before every push.
---

# Bloomie lesson workflow

The user is a student and writes all app code themselves. Claude teaches. These rules come from the user directly.

## 1. Code style: like the instructor (Quiz 4 Q1)

Use only beginner-level code:
- `List<Map<String, dynamic>>`
- `widget.database.query / insert / update / delete / rawQuery / rawUpdate`
- `setState`, `Navigator.push`, plain `if` and `for`

Do not use: Dart records/destructuring, extensions, singletons, model classes, generics, clever one-liners or helper layers. If something repeats 4 times, writing it 4 times is fine.

## 2. Always say exactly where the code goes

Every code instruction must give:
1. **The file:** for example `lib/pages/history_page.dart`.
2. **The function, or the part of `build`.**
3. **Line numbers from the user's current file.** Read the file first, e.g. `grep -n "" file`. Never guess.
4. **An anchor.** Show the existing lines just above and just below the insertion point, copied exactly from their file. Mark the spot with `// ← ใส่ตรงนี้`.
5. **Whether to replace or add.** Say "แทนที่ทั้งฟังก์ชัน" or "เพิ่มระหว่างบรรทัด X กับ Y".

Never write just "find X and add after it" without showing the real surrounding code.

## 3. Before every commit or push: update the docs first

When the user reports a lesson done, do these steps in order:
1. **Check the code:** read the changed functions and run `flutter analyze`. Fix nothing yourself. Point out problems and let the user fix them.
2. **Update `TASKS.md`:**
   - tick finished items
   - update the "ความคืบหน้าบทเรียน" table (✅ for finished, ⏳ for the next lesson)
3. **Update `docs/adr/`:**
   - add a timeline row in `docs/adr/README.md`
   - change an ADR's status if a decision was settled
   - write a new detailed ADR (plain Thai: บริบท / ทางเลือก / การตัดสินใจ / เหตุผล / ผลที่ตามมา / ไฟล์ที่เกี่ยวข้อง) when the lesson introduced a new approach
4. **Then give the commit commands with `git add .`**, so the docs go up in the same commit. Then give `git push`.
5. **Report what was updated** in TASKS.md and the ADRs. Never leave doc updates uncommitted after the user pushes.

## 4. Lesson format

Keep each lesson short and in plain Thai:
- **ตรงกับ TASKS.md:** which item
- **แก้ไฟล์:** which files
- Per part: why it's needed, then where it goes (rule 2), then the code, then a short line-by-line explanation compared with Q1
- **เช็ค:** a numbered, very detailed checklist. The user asked for this explicitly. Each step says:
  1. What to do: the exact command or button label to click, plus where it is on screen (top-left, under the line, etc.).
  2. What should appear: show the expected text exactly, with the numbers worked out from the user's data.
  3. How to judge it: what counts as ✅ pass, and what a ❌ failure looks like.
  4. What to do if it fails: the likely cause and what to send back (screenshot of X, the terminal error).

  Before the click steps, include a "prepare data" step: which records must exist first, and how to check that they do (e.g. look in History first). Explain any screen area you refer to, e.g. "เหนือเส้น = ข้อมูลส่วนที่ 1".
- **commit/push:** only after the docs are updated (rule 3)

## Project facts

- Location: `/Users/cepopf/Documents/Expense-Tracker_mobile-app/bloomie`
- Remote: https://github.com/cepopf/Expense-Tracker_mobile-app, branch `main`
- Structure: `lib/main.dart` (`openBloomieDatabase`, SQL, `AppColors`, format helpers) plus `lib/pages/*.dart`
- Lesson guide: `DB_GUIDE.md`. Progress: `TASKS.md`. Decisions: `docs/adr/`
- Mockup: https://claude.ai/artifact/SECf6MXLe3p7hRNPLCZwSf
