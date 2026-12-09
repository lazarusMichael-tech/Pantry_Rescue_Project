# PANTRY RESCUE — สรุปสเตจปัจจุบัน โครงสร้างโปรเจกต์ เนื้อหาเกม และคู่มือส่งต่อสำหรับ AI (AI Handoff Document)

> **เอกสารนี้จัดทำขึ้นสำหรับ AI Agent และนักพัฒนาคนถัดไป** เพื่อรับช่วงต่อโปรเจกต์ **PANTRY RESCUE – ครัวกู้ภัย ภารกิจถนอมอาหาร** ได้ทันทีโดยเข้าใจสถานะจริง โครงสร้างไฟล์ ระบบเกม ฟิสิกส์ ตัวละคร MINT กฎทางเทคนิค และข้อควรระวังทั้งหมดโดยไม่ทำโค้ดหรือ Layout พัง

---

## 1. ภาพรวมและสเตจปัจจุบันของโปรเจกต์ (Executive Summary & Current Stage)

- **ชื่อโปรเจกต์:** PANTRY RESCUE – ครัวกู้ภัย ภารกิจถนอมอาหาร (`COOK • PRESERVE • SURVIVE`)
- **แพ็กเกจ / เวอร์ชัน:** `pantry_rescue` v`1.0.0+1` (Landscape Mobile Game บน Android)
- **เทคโนโลยีหลัก:**
  - **Dart SDK:** `^3.14.0`
  - **Flutter:** `3.50.0` (Windows host toolchain)
  - **Game Engine:** `flame: ^1.38.2`
  - **UI Package:** `material_ui: ^1.1.0`
  - **Local Storage:** `shared_preferences: ^2.5.6`
  - **Linter:** `flutter_lints: ^6.0.0`
- **กรอบหลักสูตรอ้างอิง:** กลุ่มที่ 3 ด้านอาหารและอาหารแปรรูปเพื่อความมั่นคงทางอาหาร (การถนอมอาหาร, การลดการสูญเสียอาหาร / Food Loss, สุขาภิบาลอาหาร, ความมั่นคงทางอาหาร 4 มิติ และ WHO Five Keys to Safer Food)

### สเตจปัจจุบัน: **Playable MVP+ (ครบทั้ง 10 ด่าน + ระบบเสริมหลักครบ + ผ่านการทดสอบและ Build แล้ว)**

ระบบหลักที่พัฒนาเสร็จสมบูรณ์และผ่านการทดสอบแล้วในโค้ดปัจจุบัน:
1. **แคมเปญครบ 10 ด่าน (`LevelData.levels`):** ด่าน 1–10 พร้อมลูปการเล่น 4 ขั้นตอน มินิเกมเฉพาะด่าน ระบบสุ่มสลับตัวเลือกทุกรอบ (`shuffle(_random)`) และระบบนับคะแนน/หัวใจ/ดาว (สูงสุด 30 ดาว)
2. **อัปเกรดฟิสิกส์และ UI Gameplay ครบ 8 รายการ:**
   - ตัวเลือกหลอกใน Step Ordering & Fermentation คุมจำนวนรวมไม่เกิน 6 การ์ดต่อด่าน แสดงผลแบบกริด 3×2 / 2×3 แบบไม่ต้องเลื่อนแนวตั้ง (`maxScrollExtent == 0.0` ทั้งบนจอ `844×390` และ `640×360`)
   - Quality Check แบบลากอิสระพร้อมแรงเฉื่อยและแรงเสียดทาน (`freeSlidePhysics: true`, `exp(-4.8 * dt)`) ไม่มีปุ่มกดซ้ำซ้อนด้านล่าง
   - ซ่อนคำอธิบายสปอยล์ก่อนกดเลือกคำตอบใน Phase 1 (`methodChoice`)
   - แมลงวันบินโค้งกว้างแบบอิสระในด่าน 3 (`MovingFlyComponent`) พร้อมปุ่มกางมุ้งและพลิกตะแกรงบนฉาก Flame โดยตรง
   - คนหม้อแยมบนฉาก Flame โดยตรงในด่าน 6 (`JamPotComponent`)
   - มินิเกมบรรจุภัณฑ์และติดฉลากแบบ 2 ขั้นตอนในด่าน 7 (`PackagingStage`: ลากวัตถุดิบลงภาชนะ -> ลากสติกเกอร์ 2 ชิ้นลงบนภาชนะไม่ให้ซ้อนทับ -> อนิเมชั่นซีลปิดผนึก 0.75 วินาที)
3. **แก้บั๊ก Flame อนิเมชั่นวนลูปทุก 1 วินาที:** แยก `GameWidget<PantryRescueGame>` ออกจาก `ListenableBuilder` ใน `gameplay_screen.dart` และเพิ่มตัวกัน `_lastLayoutSize` (`> 0.5 px`) ใน `PantryRescueGame.onGameResize`
4. **ระบบตัวละครผู้ช่วย "มิ้น (MINT)" (Tsundere-Sincere Rewrite + Watermark Clip):** ใช้ไฟล์ภาพ PNG โปร่งใสต้นฉบับ 4 อารมณ์ (`normal`, `talking`, `pout`, `worried`) โดยไม่แก้ไขไฟล์ต้นฉบับ พร้อม `_MintWatermarkClipper` ตัดมุมลายน้ำบนกรอบพื้นหลังสีโกโก้อบอุ่นคอนทราสต์สูง, บทพูดสาวซึนเดเระที่จริงใจผูกเหตุผลวิทยาศาสตร์การอาหาร, แถบข้าง `~27%`, และบทบาทลึกซึ้งในฉากแพ้/ฉากจบ
5. **ภาพอาหารและภาชนะ 2D PNG สมจริง (`assets/images/foods/`):** เพิ่มไฟล์ PNG โปร่งใส `256×256` จำนวน **26 รายการ** + ฉากหลังครัวเมนูหลัก `assets/images/ui/main_menu_kitchen_bg.png` (`1024×576`) พร้อมระบบ `FoodAssetCatalog` และ `FoodSpriteCache` (`unawaited` warmup ใน Flame) และ `CustomPainter` Fallback แบบหลายเลเยอร์
6. **อัปเกรดหน้าจอและฉากแพ้ Fallout 2 / Multiple Endings:**
   - `MainMenuScreen`: ฉากหลังห้องครัวไม้แสงเช้า, ป้ายไม้แกะสลัก 3 มิติพร้อมหมุดทองเหลืองและตราประทับดาว, การ์ดมิ้นขนาดใหญ่แตะคุยสุ่มบทพูดได้, และ `GameButton` มีมิติเงา/ไฮไลต์ (`isPrimaryHero`)
   - `LevelSelectionScreen`: พื้นหลังแผนที่เส้นทางเสบียงกู้ภัย (`_MissionMapBackdropPainter`)
   - `EncyclopediaScreen`: สไตล์สมุดบันทึกปกหนัง/คั่นหน้ากระดาษถนอมสายตา
   - `GameOverScreen` & `EndingCutsceneScreen`: ภาพซีเปีย/แสงทองคู่กับช่วง **"บทส่งท้ายจากหัวใจของมิ้น"** 2 จังหวะเปลี่ยนสีหน้าและคำพูดตามสาเหตุ/จำนวนดาวรวม

### ผลการตรวจสอบล่าสุด (ยืนยันหลังแก้ไขโค้ดครั้งสุดท้าย)
- `flutter analyze`: **`No issues found!`** (0 errors, 0 warnings, 0 infos)
- `flutter test`: **`51/51` tests passed** ครบทั้ง 7 ไฟล์ทดสอบ (`endings_and_gameover_test.dart`, `gameplay_upgrades_test.dart`, `mint_character_test.dart`, `preservation_simulator_test.dart`, `save_service_test.dart`, `visual_and_narrative_overhaul_test.dart`, `widget_test.dart`)
- `flutter build apk --debug`: **`√ Built build\app\outputs\flutter-apk\app-debug.apk`** (Exit code `0`, 17.2s)

---

## 2. โครงสร้างโฟลเดอร์และไฟล์ทั้งหมด (Complete Project Structure)

```text
PANTRY_RESCUE_Project/
├── pubspec.yaml                                  # Dependencies + character, foods, ui assets
├── android/
│   ├── build.gradle.kts                          # Root Gradle config
│   └── app/build.gradle.kts                      # Pin ndkVersion = "30.0.16248370" (ห้ามถอย)
├── docs/
│   ├── 01_Project_Design_Document.md             # GDD ต้นฉบับ (โทนสี, 4-phase loop, 10 ด่าน)
│   ├── 02_AI_Handoff_and_Antigravity_Prompt.md   # เอกสาร Prompt ส่งต่อระยะเริ่มต้น
│   ├── 03_Encyclopedia_References_and_Tasks.md   # เนื้อหาวิชาการ 6 วิธีถนอมอาหาร + 4 อ้างอิง
│   ├── 04_Feature_Fallout_Style_Endings.md       # สเปกฉากแพ้ Fallout 2 & Multiple Endings
│   └── 05_Project_State_and_AI_Handoff.md        # เอกสารสรุปสเตจปัจจุบันและ AI Handoff (ไฟล์นี้)
├── assets/
│   └── images/
│       ├── character/                            # ภาพ PNG 330x330 โปร่งใสต้นฉบับของ MINT
│       │   ├── normal.png
│       │   ├── talking.png
│       │   ├── pout.png
│       │   └── worried.png
│       ├── foods/                                # ภาพ 2D PNG โปร่งใส 256x256 (26 รายการ: สด/สุกงอม/เสีย/ภาชนะ)
│       │   └── (banana*, mango*, fish*, tomato*, chili, cucumber, leafy_green, ginger, spider_flower, cabbage, soybean, milk, can_*, vacuum_pouch, sterile_jar, open_basket, thin_paper, loose_plastic, metal_tin, open_bowl)
│       └── ui/
│           └── main_menu_kitchen_bg.png          # ฉากหลังห้องครัวกู้ภัยแสงเช้า 1024x576
├── .agents/skills/                               # Antigravity Workspace Skills ที่ติดตั้งไว้
│   ├── animate/
│   ├── emil-design-eng/
│   ├── flutter-flame-cozy-game/
│   ├── impeccable/
│   └── ui-ux-pro-max/
├── lib/
│   ├── main.dart                                 # Entry point, Landscape orientation, Save/Audio init
│   ├── utils/
│   │   └── game_constants.dart                   # GameColors, GameConstants, calculateStars()
│   ├── models/
│   │   ├── level.dart                            # GameplayPhase, LevelMinigameType, PackagingStage, LevelModel ฯลฯ
│   │   ├── ingredient.dart                       # PreservationMethodType, SpoilageSign, IngredientModel
│   │   ├── recipe.dart                           # RecipeModel
│   │   ├── game_progress.dart                    # GameProgress, AudioSettings
│   │   └── ending.dart                           # GameOverReason, EndingTier, GameOverNarrative, EndingNarrative
│   ├── data/
│   │   ├── level_data.dart                       # ข้อมูลด่าน 1–10 ครบทุก Phase, Quiz, Prep, Steps, QC
│   │   ├── ingredient_data.dart                  # วัตถุดิบ 20 รายการ (ทั้งสด, สุกงอม, และเสื่อมเสีย/บวมพอง)
│   │   ├── food_asset_catalog.dart               # แมป visualKey & spoilageSign -> assets/images/foods/*.png
│   │   ├── preservation_data.dart                # สารานุกรม 6 วิธี, สัญญาณเสื่อมเสีย, สูตรปลอดภัย, 4 แหล่งอ้างอิง
│   │   ├── ending_narrative_data.dart            # บทบรรยาย Game Over 3 แบบ + Ending 3 ระดับ
│   │   └── character_data.dart                   # บทพูด Tsundere-Sincere ของ MINT ครบทุกหน้าจอ/ด่าน/ฉากจบ
│   ├── services/
│   │   ├── save_service.dart                     # SharedPreferences persistence (Non-blocking unawaited queue)
│   │   ├── audio_service.dart                    # SystemSound/Haptic fallbacks + MINT throttled dialogue cues
│   │   └── character_dialogue_service.dart       # จำด่านที่เคยดู MINT Intro แล้ว (pantry_mint_seen_level_intros)
│   ├── game/
│   │   ├── pantry_rescue_game.dart               # FlameGame root, unawaited FoodSpriteCache warmup, _lastLayoutSize guard
│   │   ├── components/
│   │   │   ├── kitchen_background_component.dart # ฉากครัว 2D Cozy Cartoon พร้อมชั้นโหล, หน้าต่างแสงแดด, สมุนไพรแขวน
│   │   │   ├── food_tray_component.dart          # ถาดวางวัตถุดิบและไอคอนตกแต่งบนฉาก
│   │   │   ├── station_zone_component.dart       # โซนรับวัตถุดิบ (Prep/Safe Tray/Spoiled Waste Bin)
│   │   │   ├── ingredient_token_component.dart   # ตัววัตถุดิบลากได้ + PNG Sprite + Free-slide Inertia + Fallback Painter
│   │   │   ├── sun_drying_components.dart        # ด่าน 3: MovingFlyComponent, MeshNetControlComponent, SunDryingRackComponent
│   │   │   ├── jam_pot_component.dart            # ด่าน 6: หม้อกวนผลไม้แตะ/คนบนฉาก Flame
│   │   │   ├── packaging_minigame_components.dart# ด่าน 7: ลากอาหารใส่ภาชนะ PNG + ลากสติกเกอร์ติดฉลาก
│   │   │   ├── feedback_effect_component.dart    # ข้อความลอยตอบสนอง (+คะแนน/เตือน) บนฉาก Flame
│   │   │   └── character/
│   │   │       ├── character_expression.dart     # Enum CharacterExpression (8 ค่า; 4 PNG จริง + fallback)
│   │   │       ├── character_controller.dart     # Mixed Auto/Tap queue, anti-stacking, pause/resume, skip
│   │   │       └── character_component.dart      # MintCharacterComponent สำหรับ Flame canvas
│   │   └── systems/
│   │       ├── food_sprite_cache.dart            # Synchronous 60 FPS Sprite cache (Flame.images, FakeAsync safe)
│   │       ├── gameplay_controller.dart          # State & logic ทั้ง 10 ด่าน, สุ่มลำดับ, หัวใจ, ดาว, Timer
│   │       ├── preservation_simulator.dart       # Dehydration, SunDrying, Pickling, Fermentation, Thermal simulators
│   │       ├── quality_check_generator.dart      # สุ่มคิวตรวจคุณภาพ + Fallback spoilage items
│   │       └── packaging_label_validator.dart    # LabelPlacementValidator (isInside + !rect1.overlaps(rect2))
│   ├── screens/
│   │   ├── main_menu_screen.dart                 # ฉากครัวไม้, ป้ายแกะสลัก, การ์ดมิ้นแตะคุยได้, ปุ่ม 3 มิติ
│   │   ├── level_selection_screen.dart           # แผนที่เส้นทางกู้ภัย 10 ด่าน + ดาวสะสม + แถบ MINT
│   │   ├── gameplay_screen.dart                  # หน้าเล่นเกมหลัก (Permanent Row + GameWidget + Panels)
│   │   ├── result_screen.dart                    # สรุปผลผ่านด่าน + ดาว + ข้อคิดความรู้ + MINT
│   │   ├── game_over_screen.dart                 # ฉากแพ้ Fallout 2 + MINT Heartfelt Vow Panel
│   │   ├── ending_cutscene_screen.dart           # ฉากจบ 3 ระดับดาว + MINT's Epilogue 2 จังหวะ
│   │   ├── encyclopedia_screen.dart              # สารานุกรมสมุดบันทึกปกหนัง/กระดาษถนอมสายตา
│   │   └── settings_screen.dart                  # ตั้งค่า BGM/SFX, ดู Tutorial ซ้ำ, รีเซ็ตเซฟ
│   └── widgets/
│       ├── cartoon_visuals.dart                  # CartoonFoodIcon โหลด PNG อาหารจริง + spoilage overlay + CustomPainter fallback
│       ├── ending_scene_backdrop.dart            # วาดฉากเวกเตอร์ Game Over & 3 Endings พร้อมโทนซีเปีย/ทอง
│       ├── game_button.dart                      # ปุ่มเกม 2D มีไฮไลต์/เงา 3 มิติ + isPrimaryHero
│       ├── ingredient_card.dart                  # การ์ดแสดงข้อมูลวัตถุดิบ
│       ├── progress_bar.dart                     # แถบความคืบหน้าสีเขียว/ส้ม
│       ├── shimmer_card.dart                     # การ์ดไฮไลต์แบบปลอดภัยต่อ FakeAsync (ไม่ใช้ repeat ticker)
│       ├── tutorial_overlay.dart                 # Overlay สอนวิธีเล่นครั้งแรก
│       ├── character/
│       │   ├── character_portrait.dart           # MintPortrait + _MintWatermarkClipper + Dark Cocoa Frame + goldenGlow
│       │   ├── character_dialogue_box.dart       # กล่องบทพูด Auto/Tap + ปุ่มถัดไป/ข้าม
│       │   ├── character_tap_button.dart         # ปุ่มเรียก/ซ่อนหน้าต่าง MINT
│       │   └── character_panel.dart              # CharacterSidePanel (~27%) & CharacterCompactBanner (portrait 42px)
│       └── gameplay/
│           ├── gameplay_hud_bar.dart             # แถบ HUD ด้านบน (ด่าน, แถบความคืบหน้า, หัวใจ, คะแนน, MINT, Pause)
│           ├── gameplay_phase_panels.dart        # UI แผงคำถาม, เรียงลำดับ, หมัก, FIFO, Slim Info Bar
│           └── pause_overlay.dart                # หน้าต่างหยุดเกม (เล่นต่อ / เริ่มใหม่ / ออก)
└── test/
    ├── widget_test.dart                          # Smoke test & การไหลหน้าจอหลัก
    ├── gameplay_upgrades_test.dart               # ทดสอบทั้ง 8 อัปเกรด, ไม่มี scroll, ลากวาง, QC physics, ด่าน 7
    ├── mint_character_test.dart                  # ทดสอบ MINT queue, skip, persistent seen intros, 9 หน้าจอ
    ├── endings_and_gameover_test.dart            # ทดสอบ GameOverReason ทั้ง 3 และ EndingTier ทั้ง 3
    ├── preservation_simulator_test.dart          # ทดสอบสูตรจำลองความชื้น/aw/ดอง/หมัก/กวน
    ├── save_service_test.dart                    # ทดสอบเซฟ/โหลด/รีเซ็ต SharedPreferences
    └── visual_and_narrative_overhaul_test.dart   # ทดสอบ 26 PNG อาหาร + kitchen bg + Tsundere MINT + Epilogue beats + 640x360 overflow
```

---

## 3. เนื้อหาเกมและลูปการเล่นหลัก (Game Content & Core Gameplay Loop)

### 3.1 ลูปการเล่น 4 ขั้นตอนต่อด่าน (`GameplayPhase`)
1. **`methodChoice` (เลือกวิธีการถนอมอาหารที่เหมาะสม)**
   - แสดงตัวเลือก **4 ข้อต่อด่าน** (ถูกต้อง 1 ข้อ + ตัวเลือกหลอก 3 ข้อ) สุ่มลำดับทุกครั้งที่เริ่มด่าน
   - **กฎสำคัญ:** ซ่อนข้อความคำอธิบายสปอยล์ (`descriptionTh` / `detailTh`) บนการ์ดก่อนผู้เล่นกดเลือก เพื่อไม่ให้เฉลยคำตอบล่วงหน้า
2. **`preparation` (คัดแยกและเตรียมวัตถุดิบ — Flame Canvas Drag & Drop)**
   - ลากวัตถุดิบบนฉาก Flame (`IngredientTokenComponent`) ไปยังโซนเตรียมวัตถุดิบ (ซ้าย) หรือถังคัดทิ้งสำหรับของเน่าเสีย/กระป๋องบวมพอง (ขวา)
3. **`minigame` (มินิเกมเฉพาะประจำด่าน — `LevelMinigameType`)**
   - แสดงผลตามกลไกเฉพาะของแต่ละด่าน (ดูตารางด้านล่าง) มีทั้งโหมด UI Panel การ์ดกริดแบบ 3×2/2×3 ที่ **ไม่เลื่อนแนวตั้ง (`maxScrollExtent == 0.0`)** และโหมดโต้ตอบโดยตรงบนฉาก Flame (ด่าน 3, ด่าน 6, ด่าน 7)
4. **`qualityCheck` (ตรวจคุณภาพก่อนส่งมอบ — Overhauled Free-Slide Physics)**
   - **UI/Physics:**
     - แสดงชิ้นอาหาร/โหล/ถุง/กระป๋องแบบรูปทรงเดี่ยวโปร่ง (`pureShapeStyle: true`) ไม่มีกรอบการ์ดสี่เหลี่ยมครอบ
     - **โซนซ้าย (`StationVisualStyle.safeSupplyTray`):** ปลอดภัย (ส่งมอบ) / **โซนขวา (`StationVisualStyle.wasteBin`):** เสื่อมเสีย (คัดทิ้ง)
     - **ฟิสิกส์ลากอิสระ (`freeSlidePhysics: true`):** ปล่อยนิ้วแล้วชิ้นอาหารไถลต่อด้วยแรงเฉื่อยและความหนืดแบบ Exponential (`exp(-4.8 * dt)`), ชนขอบทั้ง 4 ด้านของ `playBounds` แล้วเด้งเบาๆ (`0.42`), ถ้าลากลงโซนผิดจะถูก `bounceAwayFrom` เด้งกลับออกมากลางฉากโดยไม่วาร์ปกลับจุดเริ่มต้นอย่างแข็งทื่อ
     - **ไม่มีปุ่มกดซ้ำซ้อนด้านล่าง:** แผงด้านล่างเป็นแถบข้อมูลแบบบาง (`Slim Info Bar`) สำหรับดูรายละเอียด/คำใบ้สังเกตอาการเท่านั้น ผู้เล่นต้องลากแยกเองทั้งหมด

### 3.2 ตารางสรุปทั้ง 10 ด่านตามหลักสูตร (`lib/data/level_data.dart`)

| ด่าน | ชื่อด่าน (`titleTh`) | วิธีหลัก (`primaryMethod`) | กลไกมินิเกม (`minigameType`) | เวลาจำกัด | รายละเอียดเชิงกลไก & จำนวนการ์ด |
| :-: | :--- | :--- | :--- | :-: | :--- |
| **1** | รู้จักการถนอมอาหาร | `dehydration` | `tutorialSort` | ไม่จำกัด | เรียงลำดับพื้นฐาน **6 การ์ด** (ถูก 3 + หลอก 3), 2 QC items |
| **2** | การอบแห้ง | `dehydration` | `dehydrationHeat` | ไม่จำกัด | คุมแถบเข็มความร้อนในโซนเหมาะสมเพื่อลดความชื้น `85% -> 15%` และลดค่า $a_w$ (`DehydrationSimulator`), 2 QC |
| **3** | การตากแห้ง | `sunDrying` | `sunDryingNet` | ไม่จำกัด | โต้ตอบบน Flame Canvas โดยตรง: กดกางมุ้ง (`MeshNetControlComponent`), ตีแมลงวัน 3 ตัวที่บินโค้งกว้าง (`MovingFlyComponent`), พลิกตะแกรง 2 ครั้ง (`SunDryingRackComponent`), 2 QC |
| **4** | การดอง | `pickling` | `picklingOrder` | ไม่จำกัด | เรียงลำดับการดองปลอดภัย **6 การ์ด** (ถูก 4 + หลอก 2) เชื่อมค่า Sterility / Osmosis / Pathogen Risk (`PicklingSimulator`), 2 QC |
| **5** | การหมัก | `fermentation` | `fermentationControl` | ไม่จำกัด | เลือกขั้นตอนการหมักที่ถูกสุขลักษณะ **6 การ์ด** (ถูก 4 + หลอก 2) + คุมระดับความอบอุ่น (`FermentationSimulator`), 2 QC |
| **6** | การแปรรูปอาหาร | `heatProcessing` | `jamStirring` | ไม่จำกัด | กวนผลไม้สุกงอมลด Food Loss ด้วยการแตะ/วนหม้อบนฉาก Flame (`JamPotComponent`) ไม่ให้ก้นหม้อไหม้ (`ThermalProcessingSimulator`), 2 QC |
| **7** | บรรจุภัณฑ์ | `packagingStorage` | `packagingLabel` | ไม่จำกัด | **2 ขั้นตอนบน Flame (`PackagingStage`)** × 2 ชิ้นงาน (`pack_1` ถุงสุญญากาศ, `pack_2` โหลแก้วลวก): ลากอาหารใส่ 1 ใน 4 ภาชนะสุ่ม -> ลากสติกเกอร์ `[ชื่ออาหาร]` และ `[วันที่ผลิต]` ลงบนภาชนะโดยไม่ซ้อนทับ (`LabelPlacementValidator`) -> กด `[ซีลปิดผนึก!]` เล่นอนิเมชั่น 0.75 วิ, 2 QC |
| **8** | คลังเสบียง | `packagingStorage` | `fifoStorage` | ไม่จำกัด | จัดเรียงคลังตามหลัก **FIFO (ผลิตก่อนใช้ก่อน)** 4 รายการ พร้อมแยกกระป๋องบวมพองทิ้ง, 2 QC |
| **9** | ภารกิจช่วยเหลือผู้ประสบภัย | `packagingStorage` | `reliefKitPack` | **180 วินาที** | แข่งกับเวลาจัดชุดเสบียงฉุกเฉิน: เรียงลำดับ **6 การ์ด** (ถูก 4 + หลอก 2), 2 QC |
| **10** | ภารกิจ Food Security | `packagingStorage` | `foodSecurityFinale` | **210 วินาที** | ภารกิจบูรณาการ: เรียงลำดับ **6 การ์ด** (ถูก 4 + หลอก 2) + **3 QC items** ปิดแคมเปญ |

### 3.3 ระบบคะแนน หัวใจ และดาว (`GameConstants`)
- **หัวใจ (`maxHearts`):** เริ่มต้นด่านละ **3 ดวง** — กดเลือกผิด/วางผิด/ปล่อยของเสียเข้าถาดปลอดภัยจะหักหัวใจและบันทึกสาเหตุความผิดพลาด (`GameOverReason`)
- **เกณฑ์ดาว (`GameConstants.calculateStars`):**
  - **3 ดาว:** ผ่านด่าน + ความแม่นยำ `>= 0.90` + เหลือหัวใจครบ `3` ดวง
  - **2 ดาว:** ผ่านด่าน + ความแม่นยำ `>= 0.70` + เหลือหัวใจ `>= 2` ดวง
  - **1 ดาว:** ผ่านด่านในกรณีอื่นๆ
- **ดาวรวมทั้งเกม:** สูงสุด **30 ดาว** (10 ด่าน × 3 ดาว) ใช้คำนวณฉากจบหลังจบด่าน 10

---

## 4. ระบบสำคัญเพิ่มเติม (Major Subsystems)

### 4.1 ตัวละครผู้ช่วย "มิ้น (MINT)" (Tsundere-Sincere)
- **บุคลิกภาพ:** สาวซึนเดเระที่ปากแข็ง ขี้เก๊กหน้านิ่ง แอบบ่นประชด ("เจ้าบื้อ") แต่ลึกๆ ห่วงใยผู้เล่นและผู้ประสบภัยสุดหัวใจ พร้อมแทรกเหตุผลวิทยาศาสตร์การอาหารที่จำขึ้นใจ (เช่น ค่า $a_w$, Case Hardening, พิษโบทูลินัม) ในทุกคำพูด
- **ไฟล์ภาพที่บันเดิลจริงใน `assets/images/character/`:**
  - มี 4 ไฟล์ขนาด `330×330` พื้นหลังโปร่งใสต้นฉบับ (ห้ามแก้ไขไฟล์ภาพ): `normal.png`, `talking.png`, `pout.png`, `worried.png`
  - `MintPortrait` ใช้ `_MintWatermarkClipper` ครอปเฉพาะมุมลายน้ำซ้ายบนออกอย่างแนบเนียน พร้อมวางบนกรอบพื้นหลังสีโกโก้อบอุ่นคอนทราสต์สูง (และ `goldenGlow` สำหรับ True Golden Ending)
  - Enum `CharacterExpression` รองรับ 8 ค่า โดยอีก 4 ค่า (`happy`, `determined`, `thinking`, `relieved`) จะ map fallback กลับไปยัง 4 ไฟล์หลักอย่างปลอดภัย (`hasDedicatedAsset` สำหรับตรวจเช็ก)
- **ระบบบทพูด & บทบาทในฉากจบ (`CharacterController`, `CharacterDialogueService`, `CharacterData`):**
  - รองรับคิวบทพูดแบบผสม **`Auto`** และ **`Tap`**, หยุด/เดินต่อตามการ Pause, จำ Intro ของแต่ละด่าน (`pantry_mint_seen_level_intros`)
  - `gameOverHeartfeltLines(reason)` (2 จังหวะต่อสาเหตุ) และ `endingEpilogueBeats(tier)` (2 จังหวะเปลี่ยนสีหน้าและคำพูดส่งท้ายใน `EndingCutsceneScreen`)
- **การแสดงผลใน `GameplayScreen`:**
  - ใช้โครงสร้าง `Row` ถาวร (`Expanded(gameplayStack)` + `ListenableBuilder` สำหรับ Side Panel) เพื่อ **ไม่ให้มีการ Reparent `GameWidget`**
  - บนจอความกว้าง `>= 740 px`: แสดง Side Panel ด้านขวา `~27%` ในช่วงข้อความ/วางแผน และพับเป็น `CharacterCompactBanner` ด้านบนอัตโนมัติระหว่าง Phase ลากบน Flame Canvas (`preparation`, ด่าน 3, ด่าน 6, ด่าน 7, `qualityCheck`)
  - บนจอความกว้าง `< 740 px`: เปิดแบบ Overlay ไม่บังปุ่มหลัก

### 4.2 ฉากแพ้สไตล์ Fallout 2 และฉากจบหลายรูปแบบ (`ending.dart`, `ending_narrative_data.dart`)
- **3 สาเหตุการแพ้ (`GameOverReason`):**
  1. `qualityCheckFailed` — ปล่อยอาหารเสื่อมเสีย/บวมพองหลุดรอด (ครัวกู้ภัยถูกสั่งปิดถาวร)
  2. `preservationFailed` — พลาดในขั้นตอนควบคุมความร้อน ความชื้น ดอง หมัก หรือสุขาภิบาล
  3. `packagingOrStorageFailed` — บรรจุภัณฑ์รั่ว/ไม่ติดฉลาก/จัดเก็บ FIFO ผิดหรือหมดเวลา
- **3 ระดับฉากจบ (`EndingTier.fromTotalStars(totalStars)`):**
  1. `EndingTier.normal` (`< 18` ดาว) — รอดพ้นวิกฤตแบบเฉียดฉิว
  2. `EndingTier.good` (`18–26` ดาว) — ชุมชนฟื้นตัวและครัวกู้ภัยเป็นที่พึ่ง
  3. `EndingTier.trueGolden` (`27–30` ดาว) — ชุมชนมั่นคงทางอาหารอย่างยั่งยืน (True Food Security Ending)
- **ภาพประกอบ:** ปัจจุบันวาดด้วย Vector CustomPainter คุณภาพสูงใน `EndingSceneBackdrop` (โทนซีเปียหม่นสำหรับ Game Over และโทนแสงทองสำหรับ Golden Ending) โดยพร้อมรองรับภาพ PNG ภายนอกในอนาคตหากนำเข้า `assets/images/endings/`

### 4.3 สารานุกรมและอ้างอิงวิชาการ (`preservation_data.dart`)
- **6 วิธีถนอมอาหาร:** การอบแห้ง, การตากแห้ง, การดอง, การหมัก, การแปรรูปด้วยความร้อน/กวน, บรรจุภัณฑ์และคลังเสบียง
- **สัญญาณเตือนอาหารเสื่อมสภาพ:** จุดเชื้อรา, กลิ่นเปรี้ยว/บูดเน่า, สีเปลี่ยน/มีเมือก/ฟองแก๊สผิดปกติ, ภาชนะบวมพอง/รั่วซึม (เสี่ยง *Clostridium botulinum*)
- **4 แหล่งอ้างอิงวิชาการมาตรฐาน:**
  1. กรมอนามัย กระทรวงสาธารณสุข (สำนักสุขาภิบาลอาหารและน้ำ)
  2. สำนักงานคณะกรรมการอาหารและยา (อย. / FDA Thailand)
  3. สถาบันค้นคว้าและพัฒนาผลิตภัณฑ์อาหาร มหาวิทยาลัยเกษตรศาสตร์ (IFRPD)
  4. องค์การอาหารและเกษตรแห่งสหประชาชาติ (FAO) และองค์การอนามัยโลก (WHO — Food Security 4 มิติ & Five Keys to Safer Food)

### 4.4 การบันทึกเซฟและเสียง (`SaveService`, `AudioService`)
- **`SharedPreferences` Keys ที่ใช้งานอยู่:**
  - `pantry_save_schema_version`, `pantry_highest_unlocked_level`, `pantry_level_stars`, `pantry_level_scores`, `pantry_tutorial_completed`, `pantry_unlocked_endings`, `pantry_bgm_enabled`, `pantry_sfx_enabled`, `pantry_bgm_volume`, `pantry_sfx_volume`, และ `pantry_mint_seen_level_intros` (จาก `CharacterDialogueService`)
- **`AudioService`:** ใช้ `SystemSound` และ `HapticFeedback` ของแพลตฟอร์มเป็น Fallback พร้อมเมธอดเสียงบทพูดของ MINT ที่มี Throttle ป้องกันเสียงชนกัน (`_canPlaySfx()`) ยังไม่ได้บันเดิลไฟล์ `.mp3`/`.wav` ในโปรเจกต์

---

## 5. กฎเหล็ก ข้อควรระวัง และกับดักทางเทคนิค (Strict Rules & Known Pitfalls for Next AI)

> **สำคัญมาก:** ก่อนแก้ไขโค้ดใดๆ โปรดปฏิบัติตามกฎเหล่านี้เพื่อไม่ให้ Build พังหรือ Regression กลับมา:

1. **Flutter 3.50 Import & API Deprecations:**
   - ใช้ `import 'package:material_ui/material_ui.dart';` ในไฟล์ UI/Widget/Test ที่ต้องการ Material widgets (หลีกเลี่ยง `package:flutter/material.dart` ที่ทำให้เกิด lint/deprecation ในสภาพแวดล้อมนี้; สำหรับ service/system ที่ไม่ใช้ Material ใช้ `package:flutter/foundation.dart` หรือ `package:flutter/services.dart` ได้)
   - ห้ามใช้ `.withOpacity(...)` -> ให้ใช้ `.withValues(alpha: ...)` เท่านั้น
   - ห้ามใช้ `WillPopScope` -> ให้ใช้ `PopScope` เท่านั้น
2. **ห้ามเปลี่ยน `ndkVersion` ของ Android:**
   - ใน `android/app/build.gradle.kts` กำหนด `ndkVersion = "30.0.16248370"` ไว้ (เนื่องจาก NDK เวอร์ชัน `28.2.13676358` บนเครื่องนี้เป็นโฟลเดอร์ว่าง) ห้ามลบหรือถอยกลับ
3. **สภาพแวดล้อม Windows PowerShell 5.1:**
   - เมื่อรันคำสั่ง Shell ให้ใช้ `;` และตรวจ `$LASTEXITCODE` ห้ามใช้ `&&` หรือ `||`
4. **วงจรชีวิตของ Flame `GameWidget` (ห้ามทำให้ Animation วนลูปหรือ Canvas ดับ):**
   - ห้ามนำ `GameWidget<PantryRescueGame>` เข้าไปอยู่ใน `ListenableBuilder` ที่อัปเดตทุก 100ms–1s
   - ห้ามสลับโครงสร้าง Widget Wrapper ของ `GameWidget` แบบมีเงื่อนไข (เช่น เปลี่ยนจาก `Stack` เป็น `Row`) เพราะจะทำให้ `onRemove()` และ `cleanup()` ปิดการทำงานของ Flame ทันที — ต้องคงโครงสร้าง `Row` ถาวรใน `GameplayScreen`
   - ห้ามลบตัวกัน `_lastLayoutSize` (`> 0.5 px`) ใน `PantryRescueGame.onGameResize`
5. **ความปลอดภัยต่อ `FakeAsync` ใน Widget Tests:**
   - ห้ามใช้ `AnimationController.repeat()` แบบไม่มีที่สิ้นสุดใน Widget หลัก และห้ามเรียก `tester.pumpAndSettle()` ระหว่างที่ `GameWidget` กำลังเมาท์อยู่ (ให้ใช้ `tester.pump(duration)` แทน)
   - การเขียน `SharedPreferences` ใน `SaveService` และ `CharacterDialogueService` ต้องอัปเดต State ในหน่วยความจำแบบ Synchronous ก่อน แล้วค่อยส่งเขียนลงดิสก์แบบ `unawaited(...)` เพื่อป้องกัน Cross-zone `FakeAsync` hang ใน `testWidgets`
6. **เกณฑ์ Zero-Scroll Responsive Layout (`640×360` และ `844×390` Landscape):**
   - การ์ดตัวเลือก/เรียงลำดับ/หมักใน Panel ห้ามเกิน 6 ใบ และต้องจัดสัดส่วนกริดให้ `maxScrollExtent == 0.0` บนหน้าจอมือถือแนวนอนขนาดเล็ก (`640×360`)
7. **การจัดการ Assets & กฎความปลอดภัยอาหาร:**
   - ห้ามประกาศโฟลเดอร์ Asset ที่ยังไม่มีไฟล์จริงลงใน `pubspec.yaml` (เช่น `assets/audio/`) และห้ามสร้างไฟล์ PNG/เสียงปลอมขึ้นมาเอง
   - เนื้อหาเกมทั้งหมดต้องยึดหลัก **ปลอดภัยทางอาหาร (Food Safety)** ห้ามให้สูตรดอง/หมักเสี่ยงเกิดพิษ ห้ามแนะนำสัดส่วนที่ไม่ปลอดภัย และต้องย้ำเสมอว่าอาหารขึ้นรา/มีกลิ่นบูด/กระป๋องบวมพอง **ห้ามชิมและห้ามส่งมอบเด็ดขาด**

---

## 6. สิ่งที่ยังเปิดไว้สำหรับเฟสถัดไป (Optional Future Enhancements)

โปรเจกต์มีภาพอาหาร/ภาชนะ 2D PNG จริงครบ 26 รายการ, `main_menu_kitchen_bg.png`, และ MINT 4 อารมณ์แล้ว หากต้องการต่อยอดเพิ่มเติมในอนาคต:
1. **ภาพตัวละคร MINT เพิ่มเติม 4 อารมณ์** ใน `assets/images/character/`: `happy.png`, `determined.png`, `thinking.png`, `relieved.png` (และอัปเดต `CharacterExpression` switch case + `hasDedicatedAsset`)
2. **ภาพประกอบฉาก Game Over & Ending 6 ภาพ** ใน `assets/images/endings/`: `gameover_quality.png`, `gameover_preservation.png`, `gameover_storage.png`, `ending_normal.png`, `ending_good.png`, `ending_golden.png` (และประกาศใน `pubspec.yaml` เพื่อแทน/เสริม `EndingSceneBackdrop`)
3. **ไฟล์เสียง BGM & SFX จริง** ใน `assets/audio/` พร้อมแพ็กเกจ `flame_audio` หรือ `audioplayers` เชื่อมเข้า `AudioService`

---

## 7. คำสั่งตรวจสอบมาตรฐาน (Standard Verification Commands)

รันใน Windows PowerShell 5.1 ที่ Root ของโปรเจกต์:

```powershell
flutter analyze; if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
flutter test; if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
flutter build apk --debug
```
