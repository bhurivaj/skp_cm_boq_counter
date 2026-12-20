# Changelog

## [2.1.1] - 2026-12-20

### Fixed
- ข้อมูลน้ำหนัก / ค่าเช่าใน `index.json` ที่ผิดรูปแบบ อ่านเป็น 0 แทนที่จะทำให้ report เปิดไม่ขึ้น
- ป้าย "เฉพาะที่เลือก (N ชิ้น)" หลังอัปเดต ไม่นับชิ้นที่ถูกลบไปแล้ว
- เปิดหลายไฟล์ (Mac): อัปเดต BOQ แบบทั้งโมเดลนับไฟล์ของ report นั้น และ Save as CSV บันทึกข้างไฟล์นั้น (ไม่ใช่ไฟล์ที่ active อยู่)
- อัปเดต BOQ เปลี่ยน Date Updated เป็นวันนี้

## [2.1.0] - 2026-12-20

### Added
- หน้า BoQ Report: คอลัมน์ นน./ชิ้น, นน.รวม, เช่า/วัน/ชิ้น, เช่า/วัน รวม + ยอดรวมด้านบน (จาก SKP CM Component Library 0.5.0+; ไม่มีข้อมูล = 0)
- ปุ่ม **อัปเดต BOQ** นับใหม่แบบเดิม (ทั้งโมเดล / ชิ้นที่เลือกไว้ตอนเปิด report) + ป้ายบอกว่านับแบบไหน
- เครื่องที่ยังไม่มีข้อมูลน้ำหนัก / ค่าเช่า: report แจ้งให้เปิด Component Library หนึ่งครั้ง (แทนที่จะแสดง 0 เงียบๆ)
- เปิด report หลายหน้าต่าง: แต่ละหน้าต่างเก็บโหมดและจำนวนของตัวเอง (อัปเดต / Save as CSV ไม่ปนกัน)
- CSV: ต่อท้าย 4 คอลัมน์ `Weight (kg)`, `Total Weight (kg)`, `Rent/Day`, `Total Rent/Day` (6 คอลัมน์เดิมคงลำดับเดิม)

### Changed
- ปุ่ม BoQ Counter ไม่ถาม "Count only selected components?" แล้ว: มี component / group ที่เลือกไว้ → นับที่เลือกเลย; ไม่ได้เลือก → ถามว่าจะนับทั้งโมเดลไหม

## [2.0.2] - 2026-12-15

### Fixed
- BoQ นับ VB-3019 แยกเป็น 2 รายการ (`VB-3019` กับ `VB-`) หลังเลือกหลายตัวแล้วแก้ค่า Dynamic Component พร้อมกัน — SketchUp เปลี่ยนชื่อ definition เป็น `VB-#n` ตอนนี้อ่านเลขที่หายไปจาก `_name` ของ DC แล้วนับรวมกลับเป็น `VB-3019`

## [2.0.1] - 2026-10-12

### Changed
- ออกแบบหน้า BoQ Report ใหม่ให้เป็นโทนเดียวกับ SKP CM Grid Dimension / Ropefall: ธีมสว่าง/มืดตามระบบ, หัวตารางติดด้านบนเวลาเลื่อน, ปุ่ม Save as CSV อยู่ด้านล่างเสมอ, จำนวนชิดขวา, ไอคอน SVG แทน emoji, หน้า Settings และ toast แบบใหม่
- ไม่โหลด Tailwind จาก CDN แล้ว (ใช้ `report.css` + `report_parts.css` แทน) — ยังต้องใช้อินเทอร์เน็ตโหลด Vue เหมือนเดิม

## [2.0.0] - 2026-10-12

### Removed
- BoQ ไม่เก็บ username/password เองแล้ว (ย้ายไป SKP CM Extensions Hub)
- ฟอร์ม Login / Test / Logout และช่อง API Base URL ในหน้า Settings ของ BoQ Report (จัดการที่ Hub แทน)

### Changed
- Send Stock Request ปิดไว้ชั่วคราว (กำลังปรับ workflow เอกสาร) — ลบโค้ดเรียก API `/locations/`, `/stock-requests/` เดิมที่ไม่มีบน server แล้ว
- บัญชีที่ BoQ 1.x บันทึกไว้ถูกย้ายไป Hub อัตโนมัติเมื่อเปิดหน้า BoQ Report
- แยกหน้า report เป็น `report.html` / `report.css` / `report.js` (ภายใน — หน้าตาเหมือนเดิม)
- หัว BoQ Report แสดงสถานะบัญชีจาก SKP CM Extensions Hub 0.4.0+ (login / ออฟไลน์ / ยังไม่ติดตั้ง Hub); เปิดหน้า report แล้วจะลองเชื่อมต่อใหม่ถ้า Hub ยังออฟไลน์

### Fixed
- ค่า Expected Return Days ใน Settings บันทึกไม่ได้ (ชื่อ key ไม่ตรงกันระหว่าง JS กับ Ruby)
- ลูกศร ▲ / ▼ บอกการเรียงคอลัมน์ในตาราง BoQ Report ไม่แสดง

## [1.0.0] - 2026-10-11

### Added

- แยก BoQ Counter ออกจาก Classmat Suite 2.0.0 เป็น plugin เดี่ยว
- ย้าย config + credentials จาก Classmat Suite ให้อัตโนมัติ (ครั้งแรกที่เปิด)
- เตือนเมื่อพบ Classmat Suite ตัวเก่าติดตั้งอยู่

### Changed

- รองรับ SketchUp 2024+ เท่านั้น
- ลงทะเบียนผ่าน Extension Manager (เปิด/ปิดได้)
- เก็บ config ในโฟลเดอร์ข้อมูลผู้ใช้ (ไม่หายเมื่ออัปเดต plugin)
  - Windows: `%APPDATA%/SkpCm/boq_counter/config.json`
  - macOS: `~/Library/Application Support/SkpCm/boq_counter/config.json`
