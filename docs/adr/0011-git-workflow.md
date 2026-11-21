# ADR 0011 — วิธีใช้ git / GitHub ในโปรเจ็คนี้

- **สถานะ:** Accepted
- **วันที่:** 2026-11-21

## บริบท

ทำงานกลุ่ม 3 คน ต้องมีที่เก็บโค้ดกลาง และย้อนกลับได้ถ้าทำพัง

## การตัดสินใจ

- Repo: **https://github.com/cepopf/Expense-Tracker_mobile-app** (private)
- branch หลัก: `main`
- ราก (root) ของ repo = โฟลเดอร์ `bloomie/` (โปรเจ็ค Flutter)

## commit กับ push ต่างกันยังไง

| คำสั่ง | ทำอะไร | ข้อมูลอยู่ไหน |
|---|---|---|
| `git commit` | บันทึกงาน ณ ตอนนี้ เหมือนกด save ที่ย้อนกลับได้ | **ในเครื่อง** (โฟลเดอร์ซ่อน `.git`) |
| `git push` | ส่ง commit ขึ้นไป | **บน GitHub** เพื่อนเห็น |

commit อย่างเดียว = เพื่อนยังไม่เห็น และถ้าเครื่องพัง งานหาย

## ขั้นตอนทุกครั้ง

```
เขียนโค้ด → เช็คว่าทำงาน → git commit → git push
```

```bash
git commit -am "feat(categories): read, insert and update categories"
git push
```

- `-a` = เอาไฟล์ที่แก้ทั้งหมดเข้า commit (**ไม่รวมไฟล์ใหม่** ถ้ามีไฟล์ใหม่ต้อง `git add .` ก่อน)
- `-m "..."` = ข้อความ commit

## รูปแบบข้อความ commit

```
<ประเภท>(<ส่วน>): <ทำอะไร>
```

| ประเภท | ใช้เมื่อ | ตัวอย่าง |
|---|---|---|
| `feat` | เพิ่มความสามารถใหม่ | `feat(db): seed default categories` |
| `fix` | แก้บั๊ก | `fix(form): typo in categories table name` |
| `refactor` | ปรับโครงสร้าง ไม่เปลี่ยนการทำงาน | `refactor: change to quiz style` |
| `docs` | แก้เอกสาร | `docs: add ADR` |
| `chore` | งานจุกจิก เช่น setup | `chore: initial project setup` |

**commit 1 ครั้งต่อ 1 บท** ถ้าบทไหนพัง ย้อนได้ง่าย และอาจารย์เห็นประวัติว่าเราทำทีละขั้น

## เรื่องที่เคยเกิดขึ้น: `--force` ครั้งเดียว

ตอนผูก repo ครั้งแรก บน GitHub มี commit "Initial commit" (README บรรทัดเดียว) ที่ในเครื่องไม่มี git เลยไม่ยอมให้ push ทับ จึงใช้:

```bash
git push -u origin main --force
```

⚠️ **ห้ามใช้ `--force` อีก** พอเพื่อน push งานขึ้นไปแล้ว `--force` จะ**ทับงานเพื่อนหาย**

## ทำงานกับเพื่อน

- ก่อนเริ่มทำงานทุกครั้ง: `git pull` (ดึงงานล่าสุดของเพื่อนลงมา)
- ⬜ ยังไม่ได้เชิญเพื่อนเข้า repo: GitHub → Settings → Collaborators → Add people
- แบ่งไฟล์กันทำ (ดูตาราง "แบ่งงาน" ใน TASKS.md) จะได้ไม่แก้ไฟล์เดียวกันพร้อมกัน

## ไฟล์ที่ไม่ขึ้น GitHub

`.gitignore` กันไว้แล้ว เช่น `build/`, `.dart_tool/` (ไฟล์ที่สร้างใหม่ได้ ไม่ต้องเก็บ)

## ไฟล์ที่เกี่ยวข้อง

- `.gitignore`
