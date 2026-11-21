# ADR 0004 — ออกแบบตาราง 4 ตาราง

- **สถานะ:** Accepted
- **วันที่:** 2026-11-21

## บริบท

proposal สัญญาไว้ 8 feature ต้องเก็บข้อมูล 4 อย่าง:
1. หมวดหมู่ (Food, Transportation, …)
2. รายการรายรับ/รายจ่ายแต่ละครั้ง
3. งบของแต่ละเดือน
4. เป้าหมายการออม

## การตัดสินใจ: 4 ตาราง

```
categories (หมวด)                 transactions (รายการ)
┌──────────────┐                  ┌────────────────┐
│ id       PK  │◀─────────────────│ category_id FK │
│ name         │   1 หมวด มีได้   │ id          PK │
│ type         │   หลายรายการ     │ type           │
│ icon         │                  │ amount         │
│ color        │                  │ note           │
└──────────────┘                  │ date           │
                                  └────────────────┘

budgets (งบ)                      savings_goals (เป้าออม)
┌────────────────────┐            ┌───────────────┐
│ id             PK  │            │ id         PK │
│ month   UNIQUE     │            │ name          │
│ amount             │            │ target_amount │
│ notified_level     │            │ saved_amount  │
└────────────────────┘            │ deadline      │
                                  └───────────────┘
```

SQL ฉบับจริงอยู่ใน `lib/main.dart` (`createCategoriesTable` ฯลฯ)

---

## ตาราง `categories`

| คอลัมน์ | ชนิด | ตัวอย่าง | ทำไม |
|---|---|---|---|
| `id` | INTEGER PK AUTOINCREMENT | 1 | SQLite สร้างเลขให้เอง |
| `name` | TEXT | `Food` | ชื่อที่โชว์บนหน้าจอ |
| `type` | TEXT + CHECK | `expense` | หมวดรายรับกับรายจ่ายไม่เหมือนกัน (Salary เป็นรายรับ, Food เป็นรายจ่าย) |
| `icon` | TEXT | `food` | เก็บเป็น**ชื่อ (key)** ไม่ใช่ตัวเลข ดูด้านล่าง |
| `color` | INTEGER | `0xFFFFE1D3` | สีพื้นหลัง pastel ของหมวด |

**ทำไม `icon` เก็บเป็นข้อความ `'food'` ไม่เก็บเป็นตัวเลขของไอคอน?**
ตอน `flutter build apk` Flutter จะตัดไอคอนที่ไม่ได้ใช้ทิ้งเพื่อให้แอปเล็กลง (tree shaking) ถ้าเราสร้างไอคอนจากตัวเลขใน DB ตอนแอปรัน Flutter จะไม่รู้ล่วงหน้าว่าใช้ไอคอนไหน แล้ว **build error**
เลยเก็บเป็นชื่อ แล้วแปลงเป็นไอคอนด้วย map `categoryIcons` ใน main.dart

**หมวดเริ่มต้น 12 หมวด** (ใส่ใน `onCreate` ตอนสร้าง DB ครั้งแรก)
- รายจ่าย 8: Food, Transportation, Shopping, Education, Entertainment, Health, Bills, Others
- รายรับ 4: Allowance, Salary, Part-time, Others
- เหตุผล: เปิดแอปครั้งแรกจะได้มีหมวดให้เลือกทันที ไม่ต้องสร้างเอง

## ตาราง `transactions`

| คอลัมน์ | ชนิด | ตัวอย่าง | ทำไม |
|---|---|---|---|
| `id` | INTEGER PK | 1 | |
| `type` | TEXT + CHECK | `expense` | รู้ว่าเป็นรายรับหรือรายจ่าย |
| `amount` | REAL + CHECK > 0 | `65.0` | **เป็นบวกเสมอ** ดูว่าบวกหรือลบจาก `type` |
| `category_id` | INTEGER FK | 1 | ชี้ไปหา `categories.id` |
| `note` | TEXT (ว่างได้) | `Lunch` | โน้ตไม่บังคับ |
| `date` | TEXT | `2026-11-21` | ดูด้านล่าง |

**ทำไม `amount` เป็นบวกเสมอ ไม่เก็บรายจ่ายเป็นลบ?**
อ่านง่ายกว่า และป้องกันการลืมใส่เครื่องหมาย เวลารวมยอดค่อยใช้ `CASE WHEN type = 'income' THEN amount ELSE -amount END`

**ทำไม `date` เป็น TEXT แบบ `yyyy-MM-dd`?**
- SQLite ไม่มีชนิด DATE จริงๆ
- รูปแบบ `2026-11-21` **เรียงตามตัวอักษรแล้วได้ลำดับวันที่ถูกต้องพอดี** เลยใช้ `ORDER BY date` ได้เลย
- หาทั้งเดือนง่าย: `WHERE date LIKE '2026-11%'`
- ตัดเอาแค่เดือนก็ได้: `substr(date, 1, 7)` → `2026-11`
- ใน main.dart มี `dateKey(DateTime)` ไว้แปลงให้

**Foreign key (FK) คืออะไร ทำไมต้องมี?**
`category_id` ต้องเป็น id ที่มีอยู่จริงในตาราง categories ถ้าใส่ 999 ที่ไม่มีอยู่ SQLite จะไม่ยอม ข้อมูลจะไม่มั่ว
⚠️ SQLite **ปิด foreign key ไว้เป็นค่าเริ่มต้น** เลยต้องสั่ง `PRAGMA foreign_keys = ON` ใน `onConfigure` ทุกครั้งที่เปิด DB

**ทำไมต้องใช้ JOIN?**
ตาราง transactions มีแค่ `category_id` (ตัวเลข) แต่หน้าจออยากโชว์ชื่อ "Food" เลยต้อง JOIN กับ categories แล้วตั้งชื่อคอลัมน์ใหม่ว่า `category_name`, `category_icon`, `category_color`

## ตาราง `budgets`

| คอลัมน์ | ชนิด | ตัวอย่าง | ทำไม |
|---|---|---|---|
| `id` | INTEGER PK | 1 | |
| `month` | TEXT **UNIQUE** | `2026-11` | **1 เดือน มีงบได้แค่ 1 แถว** |
| `amount` | REAL | `6000` | งบรวมของเดือน |
| `notified_level` | INTEGER | `0` / `80` / `100` | กันแจ้งเตือนซ้ำ (ดู ADR 0009) |

**ทำไมเป็นงบรวมทั้งเดือน ไม่แยกตามหมวด?**
proposal เขียนแค่ "set monthly spending limits" ไม่ได้สัญญาว่าแยกหมวด ทำแบบรวมก่อนจะง่ายกว่า (ถ้ามีเวลาค่อยเพิ่ม)

**ทำไม `month` ต้อง UNIQUE?**
กันไม่ให้มีงบเดือนเดียวกัน 2 แถว ตอนบันทึกงบซ้ำเดือนเดิมให้ใช้ `conflictAlgorithm: ConflictAlgorithm.replace` เพื่อแทนที่แถวเดิม

## ตาราง `savings_goals`

| คอลัมน์ | ชนิด | ตัวอย่าง | ทำไม |
|---|---|---|---|
| `id` | INTEGER PK | 1 | |
| `name` | TEXT | `New laptop` | |
| `target_amount` | REAL + CHECK > 0 | `25000` | เป้าที่อยากเก็บให้ได้ |
| `saved_amount` | REAL DEFAULT 0 | `10500` | เก็บได้แล้วเท่าไหร่ |
| `deadline` | TEXT (ว่างได้) | `2027-05-01` | ไม่บังคับ |

**ทำไมเงินออมไม่ผูกกับตาราง transactions?**
ทำให้ง่ายไว้ก่อน การเติมเงินเข้าเป้าแค่บวก `saved_amount` ด้วย `UPDATE ... SET saved_amount = saved_amount + ?`

## CHECK คืออะไร

`CHECK (amount > 0)` = กฎที่ SQLite ตรวจให้ทุกครั้งที่ insert/update ถ้าผิดกฎจะ error ทันที เป็นด่านสุดท้ายกันข้อมูลผิด (หน้าจอก็ควร validate ก่อนอยู่แล้ว)

## ผลที่ตามมา

- ✅ ครอบคลุมทั้ง 8 feature
- ✅ query สรุปยอดทำได้ด้วย SQL ล้วนๆ (`SUM`, `GROUP BY`)
- ⚠️ ถ้าจะเปลี่ยน schema หลังจากเปิดแอปไปแล้ว ต้อง Clear site data (Chrome) / ลบแอป (มือถือ) เพราะ `onCreate` ไม่ทำงานซ้ำ

## ไฟล์ที่เกี่ยวข้อง

- `lib/main.dart` → `createCategoriesTable`, `createTransactionsTable`, `createBudgetsTable`, `createSavingsGoalsTable`, `defaultCategories`, `categoryIcons`, `dateKey`, `monthKey`
