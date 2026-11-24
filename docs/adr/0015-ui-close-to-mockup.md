# ADR 0015 — UI ให้ใกล้ mockup ด้วย widget ง่ายๆ

- **สถานะ:** Accepted
- **วันที่:** 2026-11-22
- **แทนที่:** ADR 0014 บางส่วน (เรื่องหน้าตา) · กติกา "ไม่ใช้ dialog / Dismissible / chip / ธีมซับซ้อน" ของ 0014 ยังใช้อยู่

## บริบท

- commit `0400a65` ทำ UI ครบทุกหน้า แต่ตาม ADR 0014 ใช้แค่ widget ในสไลด์ หน้าตาเลยเรียบกว่า mockup มาก:
  - ไม่มีเมนูล่าง ใช้ปุ่ม 5 ปุ่มในหน้า Home แทน
  - การ์ดเป็น `Card` ธรรมดา
  - ไม่มีแถบ progress หรือวงกลม %
  - หมวดเป็นรายการยาว ไม่ได้เป็นตาราง
- เจ้าของงานอยากให้หน้าตาเหมือน mockup ที่ออกแบบไว้ (https://claude.ai/artifact/SECf6MXLe3p7hRNPLCZwSf)
- แต่ยังต้อง**อธิบายโค้ดได้** เลยต้องหาจุดกึ่งกลาง

## ทางเลือก

| ทาง | ข้อดี | ข้อเสีย |
|---|---|---|
| A. คงแบบ ADR 0014 | ทุกอย่างอยู่ในสไลด์ | ไม่เหมือนที่ออกแบบ ไม่น่ารักตาม proposal |
| **B. ใกล้ mockup ด้วย widget ง่าย** | หน้าตาใกล้ mockup และ widget ทุกตัวเข้าใจง่าย | มี widget บางตัวที่ไม่อยู่ในสไลด์ ต้องเตรียมอธิบาย |
| C. เหมือน mockup เป๊ะ | สวยสุด | ต้องใช้ของซับซ้อน (custom painter, ฟอนต์ Nunito, chip, dialog) อธิบายยาก |

## การตัดสินใจ

เลือก **B** โดยผู้ช่วย AI เป็นคนเขียน (เจ้าของงานเลือกเอง) และยึดสไตล์โค้ดแบบอาจารย์ (ADR 0007):
- ใช้ `if` ธรรมดาแทน `? :` ซ้อนกัน
- ตัวแปรชื่อชัดๆ
- comment ภาษาไทย
- logic DB **ไม่เปลี่ยน** (SQL เหมือนเดิมทุกตัว) เปลี่ยนแค่ส่วน `build`

## widget ที่เพิ่มเข้ามา (ไม่อยู่ในสไลด์) และอธิบายยังไง

| widget | ใช้ที่ไหน | อธิบายสั้นๆ |
|---|---|---|
| `BottomNavigationBar` | `main_page.dart` เมนูล่าง 4 แท็บ | `currentIndex` = แท็บที่เลือก, `onTap` = กดแล้ว `setState` เปลี่ยนแท็บ |
| `FloatingActionButtonLocation.centerDocked` | ปุ่ม + ตรงกลางเมนูล่าง | บอกให้ปุ่ม + วางกลางแถบล่าง |
| `Container` + `BoxDecoration` | การ์ดทุกใบ, กล่องไอคอนหมวด, ปุ่มแบบเม็ดยา | `color` = สีพื้น, `borderRadius` = มุมมน, `border` = เส้นขอบ |
| `LinearProgressIndicator` | แถบงบหน้า Home, แถบเป้าออม | `value` 0.0–1.0 = ยาวแค่ไหน |
| `CircularProgressIndicator` + `Stack` | วงกลม % หน้า Budget | วงกลมแบบเดียวกับตัวหมุนโหลด แต่ใส่ `value` ให้หยุดที่ % นั้น · `Stack` = วางตัวเลขซ้อนบนวงกลม |
| `GridView.count` | ปุ่มหมวด 4 คอลัมน์ หน้าเพิ่มรายการ | `crossAxisCount: 4` = 4 ช่องต่อแถว · `shrinkWrap` + `NeverScrollableScrollPhysics` = ให้อยู่ใน `ListView` ได้ |
| `InkWell` | ทำให้ `Container` กดได้ | เหมือนปุ่ม แต่หน้าตาเป็นอะไรก็ได้ |
| `Wrap` | ปุ่มกรองหน้า History | เหมือน `Row` แต่ถ้าล้นจะขึ้นบรรทัดใหม่เอง |
| `SafeArea` | หน้าที่ไม่มี AppBar | กันเนื้อหาไปทับแถบสถานะด้านบนจอ |
| `inputDecorationTheme`, `appBarTheme` ใน `ThemeData` | `main.dart` | ตั้งหน้าตาช่องกรอก/แถบบนครั้งเดียว ใช้ทุกหน้า |

## เทคนิคที่ควรเข้าใจ

### เมนูล่างโหลดข้อมูลใหม่ยังไง (`main_page.dart`)
- เปลี่ยนแท็บ = สร้างหน้าใหม่ → `initState` โหลดข้อมูลเอง
- กด + เพิ่มรายการเสร็จ → `_reload = _reload + 1` แล้วใส่เป็น `key: ValueKey(_reload)` ของหน้า **key เปลี่ยน = Flutter สร้างหน้าใหม่** → โหลดใหม่ ตัวเลขยอดเงินเลยอัปเดตทันที

### หน้า History เปิดได้ 2 ทาง
- เป็นแท็บในเมนูล่าง → ไม่มี AppBar
- กด "See all" จาก Home → `Navigator.canPop(context)` เป็นจริง → ใส่ `AppBar()` ให้มีปุ่ม ←

### จัดกลุ่มตามวัน (`history_page.dart`)
รายการเรียงวันที่ใหม่ไปเก่าอยู่แล้ว วนทีละรายการ ถ้าวันที่ไม่เหมือนแถวก่อน ให้แทรกหัววันที่ก่อน

### หน้า Categories นับจำนวนรายการ
```sql
SELECT categories.*, COUNT(transactions.id) AS item_count
FROM categories
LEFT JOIN transactions ON transactions.category_id = categories.id
WHERE categories.type = ?
GROUP BY categories.id
```
`LEFT JOIN` = เอาหมวดมาทุกหมวด ถึงไม่มีรายการเลยก็ได้ 0 (ถ้าใช้ `JOIN` ธรรมดา หมวดที่ยังไม่มีรายการจะหายไป)

## ของที่ยังต่างจาก mockup

- ฟอนต์: ใช้ฟอนต์ปกติ ไม่ใช่ Nunito (ต้องลง `google_fonts` เพิ่ม)
- หมวดใหม่ยังเลือกไอคอน/สีไม่ได้ (ใช้ "others" สีเทา)
- ลบยังเป็นปุ่ม 🗑 ไม่ใช่ปัดซ้าย และไม่มีกล่องถามยืนยัน (ตาม ADR 0014)
- หน้า Budget ไม่มีสวิตช์เปิด/ปิดแจ้งเตือน (ไม่มีที่เก็บค่านี้ใน DB)
- หน้า Budget กับ Categories เข้าจากหน้า Home: กดการ์ดงบ → Budget, กดเฟือง ⚙️ → Categories

## ไฟล์ที่เกี่ยวข้อง

- `lib/main.dart` → `AppColors`, `chartColors`, `categoryForeground`, `categoryIconBox()`, `whiteCard()`, `budgetBarColor()`, ธีม, `StartPage` → `MainPage`
- `lib/pages/main_page.dart` (ใหม่) → เมนูล่าง + ปุ่ม +
- `lib/widgets/transaction_tile.dart`
- ทุกไฟล์ใน `lib/pages/` (เปลี่ยนเฉพาะ `build`)

> อัปเดต 2026-11-24: หน้า Goals เปลี่ยนวิธีคิด ตัดปุ่ม "+ Add money" และหน้า `add_money_page.dart` ออก ดู [ADR 0016](0016-goals-use-balance.md)
