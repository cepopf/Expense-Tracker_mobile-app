# ADR 0009 — แจ้งเตือนงบแบบ basic

- **สถานะ:** Proposed (ยังไม่ได้ทำ เป็นแผน)
- **วันที่:** 2026-11-21

## บริบท

proposal สัญญาไว้ว่า "Sends notifications when spending reaches a certain percentage of the monthly budget" โดยใช้ package `flutter_local_notifications`

## ทางเลือก

| ทาง | ทำงานยังไง | ความยาก |
|---|---|---|
| **A. แจ้งทันทีตอนบันทึกรายจ่าย** | กด Save รายจ่าย → คำนวณ % งบ → ถ้าข้าม 80% หรือ 100% → แจ้งเตือน | ง่าย |
| B. ตั้งเวลาแจ้งทุกวัน | แอปปิดอยู่ก็แจ้งได้ | ยาก ต้องใช้ timezone, background, permission เพิ่ม |

## การตัดสินใจ (เสนอ)

ใช้ **A: แจ้งทันทีตอนบันทึกรายจ่าย**

## ขั้นตอน (เสนอ)

1. หลัง insert รายจ่ายใน `_saveTransaction()`
2. หายอดใช้ไปของเดือนนี้ และงบเดือนนี้
3. คำนวณ `percent = spent / budget * 100`
4. ถ้า `percent >= 100` และ `notified_level < 100` → แจ้ง "ใช้งบเกินแล้ว" → อัปเดต `notified_level = 100`
5. ถ้า `percent >= 80` และ `notified_level < 80` → แจ้ง "ใช้งบไป 80% แล้ว" → อัปเดต `notified_level = 80`

**ทำไมต้องมี `notified_level`?**
ถ้าไม่มี พอใช้งบเกิน 80% แล้ว ทุกครั้งที่บันทึกรายจ่ายจะแจ้งเตือนซ้ำ น่ารำคาญ `notified_level` จำไว้ว่าเดือนนี้แจ้งไปถึงระดับไหนแล้ว (คอลัมน์นี้มีอยู่ในตาราง budgets แล้ว)

## สิ่งที่ต้องตั้งค่า

- ✅ Android: เปิด core library desugaring ใน `android/app/build.gradle.kts` (ทำแล้ว ไม่งั้น build ไม่ผ่าน)
- ⬜ init plugin ใน `main()`
- ⬜ ขอ permission (Android 13+ ต้องขอ `POST_NOTIFICATIONS`)

## ข้อควรระวัง

- ⚠️ บน Chrome แจ้งเตือนทำงานไม่เหมือนบนมือถือ **ต้องทดสอบบน emulator หรือมือถือจริง** → ก่อนทำส่วนนี้ต้องทำ `flutter doctor` ให้ผ่านก่อน (TASKS.md Phase 1 ข้อแรก)
- เป็นส่วนที่ยากที่สุดเรื่องการตั้งค่า เลยเก็บไว้ทำท้ายสุด

## ไฟล์ที่เกี่ยวข้อง (ตอนทำ)

- `lib/main.dart` → init
- `lib/pages/transaction_form_page.dart` → `_saveTransaction()`
- ตาราง `budgets.notified_level`
