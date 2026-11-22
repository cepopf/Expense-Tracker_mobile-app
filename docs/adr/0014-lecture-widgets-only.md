# ADR 0014 — UI ใช้แค่ widget ที่อยู่ในสไลด์ (Lec 01–13)

- **สถานะ:** Superseded บางส่วนโดย [ADR 0015](0015-ui-close-to-mockup.md) — เรื่องหน้าตาเปลี่ยนเป็นใกล้ mockup (เมนูล่าง, การ์ดมุมมน, แถบ progress) ส่วนกติกา "ไม่ใช้ dialog / Dismissible / chip" ยังใช้อยู่
- **วันที่:** 2026-11-22
- **แทนที่:** ADR 0008 (ดีไซน์ pastel + เมนูล่าง)

## บริบท

- ตอนทำ UI จริง รอบแรกใช้ของที่**ไม่ได้เรียน**เยอะมาก เช่น เมนูล่าง `NavigationBar`, กล่อง dialog (`showDialog` + `StatefulBuilder`), ปัดซ้ายลบ (`Dismissible`), `SegmentedButton`, chip, `RefreshIndicator`, การ์ด/ธีม/สีแต่งเอง
- ถ้าอาจารย์ถามแล้ว**อธิบายไม่ได้** จะเสียคะแนนมากกว่าได้จากหน้าตาสวย
- เลยเทียบโค้ดกับสไลด์ Lec 01–13 แล้วเปลี่ยนให้ใช้แค่ที่เรียน หน้าตาเรียบลงก็ได้

## การตัดสินใจ

### เปลี่ยนของที่ไม่ได้เรียน → ของที่อยู่ในสไลด์

| เดิม (ไม่ได้เรียน) | ใช้แทน (อยู่ในสไลด์) | สไลด์ |
|---|---|---|
| เมนูล่าง `NavigationBar` 5 แท็บ | หน้า Home มีปุ่ม `ElevatedButton` ไปแต่ละหน้า + `Navigator.push` / `pop` | Lec 06–07 |
| กล่อง dialog เพิ่ม/แก้หมวด, เป้าออม, เติมเงิน | **หน้าใหม่** `category_form_page`, `goal_form_page`, `add_money_page` เปิดด้วย `Navigator.push` | Lec 07 |
| กล่อง dialog ตั้งงบ | `TextField` + ปุ่ม Save อยู่ในหน้า Budget เลย | Lec 06 |
| `SegmentedButton`, `ChoiceChip`, `FilterChip` | `ElevatedButton` / `TextButton` มี ✓ บอกตัวที่เลือก, `Checkbox` | Lec 06 |
| ข้อความ error ใต้ช่องกรอก | `SnackBar` | Lec 06–07 |
| ปัดซ้ายลบ (`Dismissible`) + ถามยืนยัน (`AlertDialog`) | ปุ่ม 🗑 `IconButton` ลบทันที + SnackBar | Lec 06 |
| การ์ด pastel, แถบ progress, วงกลม % | `Card` + `Text` ("Used xx%" เปลี่ยนสี) | Lec 05 |
| ธีมแต่งเอง + สี `AppColors` 20 กว่าสี | `ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink))` + `Colors.green / red / orange` | Lec 05 |
| โฟลเดอร์ `widgets/` 6 ไฟล์ | เหลือ `transaction_tile.dart` ไฟล์เดียว (`StatelessWidget` ธรรมดา) | Lec 05 |

### ของที่ยังใช้ ถึงไม่อยู่ในสไลด์ (เพราะเป็นฟีเจอร์ใน proposal)

| ของ | ใช้ทำอะไร | ทำไมตัดไม่ได้ |
|---|---|---|
| `fl_chart` | กราฟวงกลม + กราฟแท่ง | F6 กราฟสถิติ |
| `flutter_local_notifications` | แจ้งเตือนงบ 80% / 100% | F8 แจ้งเตือน (ADR 0009) |
| `intl` (`DateFormat`, `NumberFormat`) | format วันที่ `21 Nov 2026` / เงิน `฿1,234.50` | อยู่ใน main.dart ตั้งแต่แรก + เขียนใน proposal |
| `showDatePicker` | เลือกวันที่ของรายการ | บันทึกรายการย้อนหลังได้ (F1) |
| SQL `SUM`, `GROUP BY`, `CASE WHEN`, `LIKE`, `COUNT` | รวมยอด, แยกหมวด, ค้นหา, เช็คหมวดก่อนลบ | ADR 0013, 0012, 0010 |

## ผลที่ตามมา

- ✅ ทุกหน้าอธิบายได้ด้วยเนื้อหาในสไลด์
- ✅ ครบ 8 feature ตาม proposal เหมือนเดิม และ **schema ฐานข้อมูลไม่เปลี่ยน** ข้อมูลเก่ายังอยู่
- ✅ ยังเป็นโทน pastel: ใส่สีให้ `Card` / `Icon` / พื้นหลัง จากชุดสี `AppColors` ใน main.dart + ปุ่มชมพูสดด้วย `elevatedButtonTheme` (ตัวนี้ไม่อยู่ในสไลด์ แต่เป็นแค่การตั้งสี)
- ❌ เรียบกว่า mockup: ไม่มีการ์ดมุมมนพิเศษ, แถบ progress, วงกลม %
- ❌ ไม่มีกล่องถามก่อนลบ กดแล้วลบทันที
- ❌ หมวดใหม่เลือกไอคอน/สีไม่ได้ (ใช้ "others" สีเทา)
- ❌ เป้าออมไม่มีช่อง deadline ใน UI (คอลัมน์ `deadline` ยังอยู่ในตาราง)
- ❌ ไม่มีกล่องขอสิทธิ์แจ้งเตือน → ต้องเปิดเองใน Settings ก่อน demo (ADR 0009)

## ไฟล์ที่เกี่ยวข้อง

```
lib/
  main.dart                     // เปิด DB, format, categoryIcons, budgetColor(), StartPage → HomePage
  notifications.dart            // F8
  widgets/transaction_tile.dart // แถวรายการ (Home + Transactions)
  pages/
    home_page.dart              // F3 + ปุ่มไปทุกหน้า
    transaction_form_page.dart  // F1
    history_page.dart           // F4
    categories_page.dart        // F2
    category_form_page.dart     // F2 เพิ่ม/แก้ชื่อหมวด
    budget_page.dart            // F5
    stats_page.dart             // F6
    goals_page.dart             // F7
    goal_form_page.dart         // F7 เพิ่ม/แก้เป้า
    add_money_page.dart         // F7 เติมเงิน
```