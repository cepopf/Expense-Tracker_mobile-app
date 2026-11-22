# ADR 0009 — แจ้งเตือนงบแบบ basic

- **สถานะ:** Accepted (ทำแล้ว 2026-11-22 ใน `lib/notifications.dart`)
- **วันที่:** 2026-11-21

## บริบท

proposal สัญญาไว้ว่า "Sends notifications when spending reaches a certain percentage of the monthly budget" โดยใช้ package `flutter_local_notifications`

## ทางเลือก

| ทาง | ทำงานยังไง | ความยาก |
|---|---|---|
| **A. แจ้งทันทีตอนบันทึกรายจ่าย** | กด Save รายจ่าย → คำนวณ % งบ → ถ้าข้าม 80% หรือ 100% → แจ้งเตือน | ง่าย |
| B. ตั้งเวลาแจ้งทุกวัน | แอปปิดอยู่ก็แจ้งได้ | ยาก ต้องใช้ timezone, background, permission เพิ่ม |

## การตัดสินใจ

ใช้ **A: แจ้งทันทีตอนบันทึกรายจ่าย**

## ขั้นตอน (ฟังก์ชัน `checkBudgetAndNotify(db)`)

1. เรียกหลังบันทึกรายการใน `_saveTransaction()` และหลังบันทึกงบใน `_saveBudget()`
2. หายอดใช้ไปของเดือนนี้ และงบเดือนนี้
3. คำนวณ `percent = spent / budget * 100`
4. ถ้า `percent >= 100` และ `notified_level < 100` → แจ้ง "ใช้งบเกินแล้ว" → อัปเดต `notified_level = 100`
5. ถ้า `percent >= 80` และ `notified_level < 80` → แจ้ง "ใช้งบไป 80% แล้ว" → อัปเดต `notified_level = 80`

**ทำไมต้องมี `notified_level`?**
ถ้าไม่มี พอใช้งบเกิน 80% แล้ว ทุกครั้งที่บันทึกรายจ่ายจะแจ้งเตือนซ้ำ น่ารำคาญ `notified_level` จำไว้ว่าเดือนนี้แจ้งไปถึงระดับไหนแล้ว (คอลัมน์นี้มีอยู่ในตาราง budgets แล้ว)

## สิ่งที่ต้องตั้งค่า

- ✅ Android: เปิด core library desugaring ใน `android/app/build.gradle.kts` (ทำแล้ว ไม่งั้น build ไม่ผ่าน)
- ✅ Android: `compileSdk = 37` ใน `android/app/build.gradle.kts` (plugin รุ่น 23 ต้องการ ไม่งั้น build ไม่ผ่าน: `checkDebugAarMetadata`) + `android.suppressUnsupportedCompileSdk=37` ใน `android/gradle.properties`
- ✅ init plugin ใน `main()` → `await initNotifications();`
- ✅ บันทึกงบใหม่ → ตั้ง `notified_level = 0` เพื่อให้เตือนใหม่ได้
- ⚠️ permission: Android 13+ ต้องให้ผู้ใช้กด Allow ก่อน ตอนแรกมีกล่องถาม (`requestNotificationPermission()`) แต่**ตัดออกแล้ว** (ลบฟังก์ชันทิ้งด้วย 2026-11-22) (กลุ่มไม่อยากให้เด้ง) → ก่อน demo ต้องเปิดเอง: Settings → Apps → bloomie → Notifications หรือถ้าเคยกด Allow ไว้แล้ว Android จะจำไว้
- บน Chrome ข้ามการแจ้งเตือนทั้งหมด (`if (kIsWeb) return;`)

## ข้อควรระวัง

- ⚠️ บน Chrome แจ้งเตือนทำงานไม่เหมือนบนมือถือ **ต้องทดสอบบน emulator หรือมือถือจริง** → ก่อนทำส่วนนี้ต้องทำ `flutter doctor` ให้ผ่านก่อน (TASKS.md Phase 1 ข้อแรก)
- เป็นส่วนที่ยากที่สุดเรื่องการตั้งค่า เลยเก็บไว้ทำท้ายสุด

## ไฟล์ที่เกี่ยวข้อง

- `lib/notifications.dart` → `initNotifications()`, `checkBudgetAndNotify(db)` (ลบ `requestNotificationPermission()` ที่ไม่ได้ใช้ออกแล้ว 2026-11-22)
- `lib/main.dart` → เรียก `initNotifications()` ใน `main()`
- `lib/pages/budget_page.dart` → `_saveBudget()`
- `lib/pages/transaction_form_page.dart` → `_saveTransaction()`
- ตาราง `budgets.notified_level`