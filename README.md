# SKP CM BoQ Counter

SketchUp plugin สำหรับนับ component และสร้าง Bill of Quantities (export CSV, ส่ง stock request)

- รองรับ: SketchUp 2024+
- เดิมเป็นส่วนหนึ่งของ Classmat Suite
- หน้า report ใช้ Vue 3 + Tailwind จาก CDN — ต้องต่ออินเทอร์เน็ต

## ติดตั้ง

SketchUp → Extensions → Extension Manager → Install Extension → เลือก `skp_cm_boq_counter_<version>.rbz`

## ใช้งาน

- กดปุ่ม **BoQ Counter**: ถ้าเลือก component / group ไว้ → นับเฉพาะที่เลือก; ไม่ได้เลือก → ถามว่าจะนับทั้งโมเดลไหม
- หน้า report แสดง จำนวน, นน./ชิ้น, นน.รวม, เช่า/วัน/ชิ้น, เช่า/วัน รวม และยอดรวมด้านบน
  — น้ำหนัก / ค่าเช่า มาจาก SKP CM Component Library **0.5.0+** (code ที่ไม่มีข้อมูล = 0)
- **อัปเดต BOQ** นับใหม่แบบเดิม: ทั้งโมเดล หรือชิ้นเดิมที่เลือกไว้ตอนเปิด report
- **Save as CSV**: คอลัมน์เดิม 6 คอลัมน์ + `Weight (kg)`, `Total Weight (kg)`, `Rent/Day`, `Total Rent/Day`

## บัญชี

บัญชี Odoo จัดการที่การ์ด "บัญชี" ใน **SKP CM Extensions Hub 0.4.0+** — หัว BoQ Report แสดงสถานะ login จาก Hub
บัญชีที่ BoQ 1.x บันทึกไว้จะถูกย้ายไป Hub อัตโนมัติเมื่อเปิดหน้า BoQ Report. Save as CSV ใช้ได้โดยไม่ต้อง login

**Send Stock Request ปิดไว้ชั่วคราว** ระหว่างปรับ workflow เอกสาร

## ย้ายจาก Classmat Suite

ครั้งแรกที่เปิด plugin จะ copy ค่า settings และ login จาก `classmat_config.json` เดิมให้อัตโนมัติ (login ถูกย้ายต่อไป Hub)
ถ้ายังมี Classmat Suite ตัวเก่า plugin จะแสดงรายการไฟล์ที่ต้องลบในโฟลเดอร์ Plugins

## Config

- Windows: `%APPDATA%/SkpCm/boq_counter/config.json`
- macOS: `~/Library/Application Support/SkpCm/boq_counter/config.json`

## Development

    for t in tests/tc_*.rb; do ruby "$t"; done   # unit tests (ไม่ต้องใช้ SketchUp)
    ./build.sh                        # ได้ skp_cm_boq_counter_<VERSION>.rbz
