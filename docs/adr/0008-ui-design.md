# ADR 0008 — ดีไซน์ UI โทน pastel + การนำทาง

- **สถานะ:** Superseded โดย [ADR 0014](0014-lecture-widgets-only.md) — หน้าตาจริงเรียบกว่านี้ (ไม่มีเมนูล่าง, โทน pastel ทำด้วยการใส่สีอย่างเดียว)
- **วันที่:** 2026-11-21

> ⚠️ ADR นี้เก็บไว้เป็นประวัติว่า**ตอนแรกออกแบบไว้ยังไง** หน้าตาที่ใช้จริงดู ADR 0014

## บริบท

proposal เขียนว่า "cute and friendly pastel design" และต้องมีหน้าจอครบ 8 feature

## การตัดสินใจ

### Mockup
ออกแบบไว้ 8 artboard ขนาดจอมือถือ 390×844 ดูได้ที่:
**https://claude.ai/artifact/SECf6MXLe3p7hRNPLCZwSf**

| # | หน้า | ไฟล์ | feature |
|---|---|---|---|
| 1 | Home / Dashboard | `home_page.dart` | F3 |
| 2 | Add / Edit Transaction | `transaction_form_page.dart` | F1 |
| 3 | History | `history_page.dart` | F4 |
| 4 | Statistics | `stats_page.dart` | F6 |
| 5 | Savings Goals | `goals_page.dart` | F7 |
| 6 | Budget | `budget_page.dart` | F5, F8 |
| 7 | Categories | `categories_page.dart` | F2 |
| — | Style guide | สีอยู่ใน `AppColors` ใน `main.dart` | |

### สี (อยู่ใน `AppColors`)

| ชื่อ | รหัส | ใช้ที่ |
|---|---|---|
| background | `#FFF8FA` | พื้นหลังทุกหน้า (ชมพูอ่อนมาก) |
| primary | `#E8709A` | ปุ่มหลัก, ปุ่ม + |
| balanceCard | `#F7B6CC` | การ์ดยอดเงินหน้า Home |
| text | `#3A2A33` | ตัวหนังสือหลัก |
| muted | `#7A6670` | ตัวหนังสือรอง |
| income | `#1D7350` | ยอดรายรับ (เขียว) |
| expense | `#B23A2E` | ยอดรายจ่าย (แดง) |

**ทำไมตัวหนังสือใช้สีเข้ม ไม่ใช้ pastel?**
สี pastel อ่อนเกินไป ถ้าใช้กับตัวหนังสือจะอ่านไม่ออก (contrast ต่ำ) เลยใช้ pastel เป็น**พื้นหลัง** และใช้สีเข้มเป็น**ตัวหนังสือ/ไอคอน** (`categoryForeground` ใน main.dart จับคู่สีอ่อนกับสีเข้มไว้ให้แล้ว)

### การนำทาง
```
BottomNavigationBar:  Home | History | (+) | Stats | Goals
                                       ↑
                              ปุ่มเพิ่มรายการตรงกลาง

Budget, Categories → เข้าจากไอคอน ⚙️ มุมขวาบนของหน้า Home
```
- 4 หน้าที่ใช้บ่อยอยู่ในแถบล่าง
- ปุ่ม + ตรงกลาง เพราะ "เพิ่มรายการ" เป็นสิ่งที่ทำบ่อยที่สุด
- Budget / Categories ตั้งค่าแค่นานๆ ครั้ง เลยซ่อนไว้

### Widget ที่จะใช้

| ส่วนบนจอ | widget |
|---|---|
| แถบล่าง + ปุ่ม + | `BottomNavigationBar` + `FloatingActionButton` |
| การ์ด | `Container` + `BoxDecoration(borderRadius: ...)` |
| แถบงบ / เป้าออม | `LinearProgressIndicator` |
| กราฟ | `PieChart`, `BarChart` จาก `fl_chart` |
| สลับ Expense/Income | `SegmentedButton` |
| เลือกวันที่ | `showDatePicker` |
| ลบด้วยการปัด | `Dismissible` |

## ตอนนี้ (ชั่วคราว)

ยังไม่ได้ทำ UI จริง ใช้หน้า `StartPage` ใน main.dart ที่มีปุ่มไปทุกหน้า (เหมือน HomePage ของ Q1) และแต่ละหน้าพิมพ์ข้อมูลดิบออกมา จะทำ UI จริงหลังเชื่อม DB ครบ (ดู ADR 0007)

## ฟอนต์

mockup ใช้ฟอนต์ Nunito แต่ต้องเพิ่ม package `google_fonts` ซึ่งไม่ได้เขียนไว้ใน proposal → **ใช้ฟอนต์ปกติของเครื่องไปก่อน** ถ้ามีเวลาค่อยเพิ่ม

## ไฟล์ที่เกี่ยวข้อง

- `lib/main.dart` → `AppColors`, `categoryIcons`, `categoryForeground`, `buildAppTheme()`, `StartPage`
