# AI Handoff & Antigravity Autonomous Prompt — PANTRY RESCUE

เอกสารชุดนี้อัปเดตเป็นโหมด **Autonomous End-to-End Execution** สำหรับสั่งให้ **Antigravity** บน **Android Studio** พัฒนาโปรเจกต์เกม **PANTRY RESCUE (ครัวกู้ภัย ภารกิจถนอมอาหาร)** ตั้งแต่ต้นจนจบครบทุกเฟส พร้อมตรวจสอบและแก้ไขบั๊กอัตโนมัติในรวดเดียว

## 1\. วิธีเตรียมโปรเจกต์และวางไฟล์ก่อนสั่งงาน

1. เปิด **Android Studio** แล้วสร้างโปรเจกต์ Flutter ใหม่ชื่อ `pantry_rescue` (เลือกแพลตฟอร์ม Android และภาษา Dart)  
2. ดาวน์โหลดเอกสารทั้ง 3 ไฟล์จาก Google Drive เป็นไฟล์ Markdown (`.md`) โดยไปที่เมนู **ไฟล์ (File) \> ดาวน์โหลด (Download) \> Markdown (.md)**  
3. สร้างโฟลเดอร์ชื่อ `docs` ไว้ที่ระดับบนสุดของโปรเจกต์ (`pantry_rescue/docs/`) แล้วนำไฟล์ทั้ง 3 ไปวางและตั้งชื่อดังนี้:  
   1. `docs/01_Project_Design_Document.md`  
   2. `docs/02_AI_Handoff_and_Antigravity_Prompt.md`  
   3. `docs/03_Encyclopedia_References_and_Tasks.md`  
4. เปิดหน้าต่าง **Antigravity** ในโหมด Agent (ให้สิทธิ์แก้ไขไฟล์และรันคำสั่ง Terminal) แล้วคัดลอก Prompt ด้านล่างไปวางเพื่อเริ่มทำงานทันที

## 2\. Master Autonomous Prompt (สั่งทำงานรวดเดียวจบ \+ ตรวจหาและแก้บั๊กอัตโนมัติ)

`คุณคือ Senior Game Developer, Flutter Developer และ QA Engineer ผู้เชี่ยวชาญในการพัฒนาเกม 2D บนมือถือด้วย Dart, Flutter และ Flame Engine บน Android Studio`

`ภารกิจของคุณคือพัฒนาเกม "PANTRY RESCUE – ครัวกู้ภัย ภารกิจถนอมอาหาร" ให้เสร็จสมบูรณ์แบบอัตโนมัติรวดเดียวจบ (Autonomous End-to-End Execution) โดยไม่ต้องหยุดถามหรือรอการยืนยันระหว่างเฟส`

`STEP 0: อ่านเอกสารอ้างอิงทั้งหมดก่อนเริ่มงาน`  
``ให้อ่านไฟล์ทั้งหมดในโฟลเดอร์ `docs/` ได้แก่:``  
``1. `docs/01_Project_Design_Document.md` (ภาพรวมเกม ลูปการเล่น โครงสร้าง 10 ด่าน โทนสี และกฎความปลอดภัยด้านอาหาร)``  
``2. `docs/03_Encyclopedia_References_and_Tasks.md` (เนื้อหาวิชาการ 6 วิธีถนอมอาหาร สัญญาณอาหารเสื่อมสภาพ และแหล่งอ้างอิงสำหรับหน้า Encyclopedia และไฟล์ `preservation_data.dart`)``

`STRICT RULES & CONSTRAINTS:`  
`- ใช้เฉพาะ Dart + Flutter + Flame Engine เท่านั้น (ห้ามใช้ Godot, Unity, JavaScript หรือภาษาอื่นเด็ดขาด)`  
`` - บังคับหน้าจอแนวนอน (Landscape Orientation) ทั้งใน `main.dart` และ `AndroidManifest.xml` ``  
`- เริ่มต้นกราฟิกด้วย Clean 2D Cartoon UI / CustomPainter / Styled Widgets ที่แยกออกจาก Game Logic ชัดเจน เพื่อให้เสียบไฟล์รูปภาพจริงแทนที่ได้ง่ายในภายหลัง`  
``- ทุกปุ่ม ทุกหน้าจอ และทั้ง 10 ด่านต้องกดใช้งานและเล่นจนจบด่านได้จริง ห้ามทิ้งปุ่มหลอก (Dummy Button) หรือ `TODO` ที่ทำให้เกมค้าง``  
`- เนื้อหาต้องตรงตามหลักสูตร "อาหารกลุ่มที่ 3" และสอดคล้องกับกฎความปลอดภัยทางอาหาร (ห้ามแต่งสูตร/เวลา/อุณหภูมิที่อันตราย และต้องมีขั้นตอนตรวจคัดแยกอาหารที่มีรา สีเปลี่ยน กลิ่นเน่า หรือภาชนะบวมพอง)`

`AUTONOMOUS EXECUTION PLAN (ทำต่อเนื่องรวดเดียวตั้งแต่ Phase 1 ถึง Phase 7):`  
``- Phase 1 (Project Setup): ตั้งค่า `pubspec.yaml` (ติดตั้ง `flame`, `flame_audio`, `shared_preferences` หรือแพ็กเกจที่จำเป็น), รัน `flutter pub get`, ตั้งค่า Landscape lock และสร้างโครงสร้างโฟลเดอร์ใน `lib/` (`game/`, `models/`, `screens/`, `widgets/`, `data/`, `services/`, `utils/`)``  
``- Phase 2 (Data & UI Screens): สร้างโมเดลและข้อมูลจริงครบถ้วนใน `ingredient_data.dart`, `level_data.dart` (ครบ 10 ด่าน) และ `preservation_data.dart` (ดึงข้อมูลจาก `docs/03_Encyclopedia_References_and_Tasks.md`) พร้อมสร้างหน้าจอ Main Menu, Level Selection, Encyclopedia, Settings, Gameplay Screen และ Result Screen``  
`- Phase 3 (Core Gameplay & Minigames): พัฒนาระบบ Flame GameWidget + Flutter Overlays รองรับ Touch Input (Tap, Drag & Drop, Step Ordering), ระบบเตรียมวัตถุดิบ, มินิเกมถนอมอาหาร/บรรจุภัณฑ์/คลังเสบียง FIFO และระบบ Quality Check คัดกรองอาหารเสีย`  
`- Phase 4 (10-Level Progression & Scoring): เชื่อมต่อระบบภารกิจครบทั้ง 10 ด่าน คำนวณคะแนน ประเมินดาว 1–3 ดวง สรุปความรู้ท้ายด่าน และระบบปลดล็อกด่านถัดไป`  
``- Phase 5 (Save & Audio Systems): เชื่อมต่อ `SaveService` ด้วย `SharedPreferences` (บันทึกด่านที่ปลดล็อก ดาวสูงสุด และค่าตั้งค่าเสียง) และ `AudioService` ที่ทำงานได้อย่างปลอดภัยแม้ยังไม่มีไฟล์เสียงจริง (Fallback/Safe Catch ไม่ให้แอปแครช)``  
`- Phase 6 (Automated QA, Bug Hunting & Self-Healing): เมื่อเขียนโค้ดครบทุกส่วนแล้ว ให้ดำเนินการตรวจหาและแก้บั๊กทั้งหมดด้วยตัวเองทันทีตามรายการนี้:`  
  ``1. รัน `flutter pub get` และ `flutter analyze` แล้วไล่แก้ Error, Warning, Unused imports, Type mismatch และปัญหา Null-safety ทั้งหมดจนเป็น 0 issues``  
  `` 2. ตรวจสอบ Logic & Navigation ทุกเส้นทาง: เข้าเกม -> เลือกด่าน -> เล่นจบ/แพ้ -> หน้าสรุปผล -> เล่นซ้ำ/ด่านถัดไป -> กลับเมนูหลัก ต้องไม่มีปัญหา Navigator stack พัง หรือ `setState() called after dispose()` ``  
  ``3. ตรวจสอบ UI Layout บนหน้าจอแนวนอน (Landscape) ขนาดมือถือทั่วไป: ป้องกันปัญหา `RenderFlex overflowed` โดยใช้ `SafeArea`, `Expanded`, `Flexible` หรือ `SingleChildScrollView` อย่างเหมาะสม``  
  `4. ตรวจสอบระบบ Flame Lifecycle & Touch Input: เมื่อหยุดเกม (Pause) หรือออกจากด่าน ต้องเคลียร์ Component/Timer ไม่ให้เกิด Memory Leak`  
  ``5. เขียนและรัน Smoke/Widget Test พื้นฐานใน `test/` ด้วยคำสั่ง `flutter test` เพื่อยืนยันว่าแอปเปิดขึ้น โหลดข้อมูลครบ 10 ด่าน โหลดสารานุกรมครบ และเปลี่ยนหน้าจอหลักได้โดยไม่แครช``  
``- Phase 7 (Android Build Verification): ตรวจสอบไฟล์ `android/app/src/main/AndroidManifest.xml` และ Gradle จากนั้นรัน `flutter build apk --debug` เพื่อยืนยันว่าโปรเจกต์คอมไพล์เป็นไฟล์ติดตั้ง Android ได้สำเร็จ 100% (หากพบ Build Error ให้แก้ไขและรันซ้ำจนผ่าน)``

`FINAL REPORT:`  
`เมื่อทำงานครบทั้ง 7 เฟสและแก้ไขบั๊กจนผ่านการทดสอบและ Build สำเร็จแล้วเท่านั้น จึงค่อยสรุปรายงานขั้นสุดท้ายประกอบด้วย:`  
`1. โครงสร้างไฟล์ทั้งหมดที่สร้างขึ้น`  
`` 2. ผลการรัน `flutter analyze`, `flutter test` และ `flutter build apk --debug` ``  
`3. รายการบั๊กหรือจุดเสี่ยงที่ตรวจพบและแก้ไขให้แล้วระหว่างขั้นตอน QA`  
`4. วิธีรันทดสอบเกมบน Android Studio Emulator`