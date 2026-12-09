# PANTRY RESCUE — คลังไฟล์เสียง BGM & Sound Effects แหล่งที่มา และการจับคู่ใช้งานในเกม

> **ลิขสิทธิ์ทุกไฟล์: CC0 1.0 Universal (Public Domain)** — ใช้งานฟรี 100% ทั้งเพื่อการศึกษาและเชิงพาณิชย์ ดัดแปลงได้ และไม่ติดลิขสิทธิ์
> ไฟล์ทั้งหมดถูกดาวน์โหลดและจัดหมวดหมู่ไว้พร้อมใช้งานที่โฟลเดอร์ `assets/audio/bgm/` (6 เพลง) และ `assets/audio/sfx/` (18 เสียงเอฟเฟกต์)

---

## 1. เพลงประกอบฉาก (Background Music / BGM — 6 เพลง ใน `assets/audio/bgm/`)

| ไฟล์ในโปรเจกต์ (`assets/audio/bgm/`) | ชื่อผลงานต้นฉบับ & ผู้สร้าง | แหล่งที่มา (URL) & สัญญาอนุญาต | โทนอารมณ์เพลง | จุดที่นำไปใช้ในเกม PANTRY RESCUE |
| :--- | :--- | :--- | :--- | :--- |
| `bgm_main_menu_cozy_inn.mp3` | *Medieval: The Old Tower Inn* โดย **RandomMind** | https://opengameart.org/content/medieval-the-old-tower-inn (`CC0 1.0`) | กีตาร์โปร่ง/เครื่องสายไม้อบอุ่น ผ่อนคลาย เหมือนห้องครัวไม้ยามเช้า | **หน้า Main Menu**, หน้าสมุดบันทึกสารานุกรม (`EncyclopediaScreen`), และหน้าตั้งค่า (`SettingsScreen`) |
| `bgm_kitchen_gameplay_town.mp3` | *Town Theme RPG* โดย **cynicmusic** (*The Cynic Project*) | https://opengameart.org/content/town-theme-rpg (`CC0 1.0`) | เมโลดี้สดใส อบอุ่น มีจังหวะกระฉับกระเฉงแบบชุมชนร่วมแรงร่วมใจ | **เพลงพื้นหลังขณะเล่นด่านปกติ (ด่าน 1–8)** (`AudioService.startBgm`) และหน้าแผนที่ภารกิจ (`LevelSelectionScreen`) |
| `bgm_crisis_timed_mission.mp3` | *Battle Theme A* โดย **cynicmusic** | https://opengameart.org/content/battle-theme-a (`CC0 1.0`) | จังหวะเร่งเร้า ตื่นเต้น กดดันแต่ฮึกเหิม | **ด่านจับเวลาภาวะวิกฤต (ด่าน 9: ภารกิจช่วยเหลือผู้ประสบภัย 180s และ ด่าน 10: ภารกิจ Food Security 210s)** |
| `bgm_gameover_fallout_ambient.mp3` | *Tragic Ambient Main Menu* โดย **haeldb** *(แปลงจากต้นฉบับ `.ogg` เป็น `.mp3` เพื่อรองรับ iOS/macOS AVPlayer)* | https://opengameart.org/content/tragic-ambient-main-menu (`CC0 1.0`) | บรรยากาศหม่นลึก เวิ้งว้าง กดดันสไตล์สารคดีหลังภัยพิบัติ | **ฉากแพ้ `GameOverScreen` สไตล์ Fallout 2** โทนซีเปีย ระหว่างขึ้นข้อความรายงานผลกระทบและความในใจของน้องมิ้นท์ |
| `bgm_ending_normal_aftermath.mp3` | *Town in Ruins Loop* โดย **haeldb** *(แปลงจากต้นฉบับ `.ogg` เป็น `.mp3` เพื่อรองรับ iOS/macOS AVPlayer)* | https://opengameart.org/content/town-in-ruins-loop (`CC0 1.0`) | สงบปนเศร้าเล็กๆ ให้ความรู้สึกรอดพ้นวิกฤตมาได้แบบฉิวเฉียด | **ฉากจบ Normal Ending (`< 18 ดาว`)** ใน `EndingCutsceneScreen` |
| `bgm_ending_golden_hope.mp3` | *The Field of Dreams* โดย **pauliuw** | https://opengameart.org/content/the-field-of-dreams (`CC0 1.0`) | สว่างไสว อิ่มเอม อบอุ่นหัวใจ เปี่ยมด้วยความหวังและอนาคตที่ยั่งยืน | **ฉากจบ Good Ending (`18–26 ดาว`) และ True Golden Ending (`27–30 ดาว`)** รวมถึงช่วงบทส่งท้ายจากหัวใจของมิ้นท์ |

---

## 2. เสียงเอฟเฟกต์ (Sound Effects / SFX — 18 เสียง ใน `assets/audio/sfx/`)

### 2.1 หมวด UI และระบบพูดคุยของน้องมิ้นท์ (MINT Tsundere Dialogue & HUD)

| ไฟล์ในโปรเจกต์ (`assets/audio/sfx/`) | ไฟล์ต้นฉบับ & ชุดเสียง | แหล่งที่มา (URL) & สัญญาอนุญาต | เมธอดใน `AudioService` / จุดใช้งานในเกม |
| :--- | :--- | :--- | :--- |
| `sfx_ui_button_click.wav` | `click_001.wav` (*Kenney Interface Sounds*) | https://kenney.nl/assets/interface-sounds / https://github.com/Calinou/kenney-interface-sounds (`CC0 1.0`) | `playButtonClick()` — กดปุ่ม `GameButton` ทุกหน้าจอ, เลือกการ์ดคำตอบ, สลับหัวข้อสารานุกรม |
| `sfx_mint_dialogue_pop.wav` | `pluck_001.wav` (*Kenney Interface Sounds*) | https://kenney.nl/assets/interface-sounds / https://github.com/Calinou/kenney-interface-sounds (`CC0 1.0`) | `playDialoguePop()` — กล่องคำพูดของน้องมิ้นท์เด้งขึ้น หรือแตะคุยหยอกล้อกับมิ้นท์บนหน้า Main Menu |
| `sfx_mint_dialogue_next.wav` | `click_003.wav` (*Kenney Interface Sounds*) | https://kenney.nl/assets/interface-sounds / https://github.com/Calinou/kenney-interface-sounds (`CC0 1.0`) | `playDialogueClick()` — กดปุ่ม `"ถัดไป"`, `"ข้าม"`, หรือกดสลับฟังความในใจมิ้นท์จังหวะ `(1/2) -> (2/2)` |
| `sfx_mint_panel_open.wav` | `maximize_001.wav` (*Kenney Interface Sounds*) | https://kenney.nl/assets/interface-sounds / https://github.com/Calinou/kenney-interface-sounds (`CC0 1.0`) | กดปุ่ม `CharacterTapButton` บนแถบ HUD เพื่อเปิด/ย่อแผงคำแนะนำด้านข้างของมิ้นท์ |
| `sfx_mint_safety_alert.wav` | `bong_001.wav` (*Kenney Interface Sounds*) | https://kenney.nl/assets/interface-sounds / https://github.com/Calinou/kenney-interface-sounds (`CC0 1.0`) | `playDialogueAlert()` — เสียงเตือนภัยทันทีเมื่อมิ้นท์ทำหน้า `worried` เตือนเรื่องเชื้อราหรือพิษโบทูลินัมจากกระป๋องบวม |

### 2.2 หมวดผลลัพธ์การตัดสินใจ (Gameplay Feedback & Win/Lose Stingers)

| ไฟล์ในโปรเจกต์ (`assets/audio/sfx/`) | ไฟล์ต้นฉบับ & ผู้สร้าง | แหล่งที่มา (URL) & สัญญาอนุญาต | เมธอดใน `AudioService` / จุดใช้งานในเกม |
| :--- | :--- | :--- | :--- |
| `sfx_answer_correct.wav` | `confirmation_002.wav` (*Kenney Interface Sounds*) | https://kenney.nl/assets/interface-sounds / https://github.com/Calinou/kenney-interface-sounds (`CC0 1.0`) | `playSuccess()` / `playDialogueCorrect()` — เลือกวิธีถนอมถูก, เรียงขั้นตอนถูก, คัดของดี/ของเสียลงถูกโซน |
| `sfx_answer_wrong.wav` | `error_006.wav` (*Kenney Interface Sounds*) | https://kenney.nl/assets/interface-sounds / https://github.com/Calinou/kenney-interface-sounds (`CC0 1.0`) | `playError()` / `playDialogueError()` — เสียงเตือนโทนไม้อบอุ่นทุ้มนุ่มเมื่อกดโดนตัวเลือกหลอก, ลากผิดฝั่ง (`bounceAwayFrom`), หักหัวใจ |
| `sfx_level_win_jingle.mp3` | `winfretless.ogg` (*Win Jingle* โดย **Fupi**, แปลงเป็น `.mp3` รองรับ iOS/macOS AVPlayer) | https://opengameart.org/content/win-jingle (`CC0 1.0`) | `playStarChime()` / `playMissionCompleteFanfare()` — ผ่านด่านสำเร็จและจังหวะดาว 1–3 ดวงเด้งใน `ResultScreen` |
| `sfx_gameover_dark_sting.mp3` | `gameoverdark.ogg` (*Game Over Dark Short Music Clips* โดย **robin-lamb**, แปลงเป็น `.mp3` และตัดเฟด 4.5 วินาที) | https://opengameart.org/content/game-over-dark-short-music-clips (`CC0 1.0`) | `playGameOverTone()` — เสียงเปิดฉากแพ้ `GameOverScreen` ก่อนเข้าเสียงบรรยากาศซีเปียหม่น |
| `sfx_timer_tick.wav` | `tick_001.wav` (*Kenney Interface Sounds*) | https://kenney.nl/assets/interface-sounds / https://github.com/Calinou/kenney-interface-sounds (`CC0 1.0`) | เสียงนับถอยหลังเตือนช่วง 15 วินาทีสุดท้ายในด่านจับเวลา (**ด่าน 9 และ ด่าน 10**) |

### 2.3 หมวดเสียงทำครัวและมินิเกมเฉพาะด่าน (Kitchen Foley & Minigame Interactions)

| ไฟล์ในโปรเจกต์ (`assets/audio/sfx/`) | ไฟล์ต้นฉบับ & ผู้สร้าง | แหล่งที่มา (URL) & สัญญาอนุญาต | จุดใช้งานในมินิเกมแต่ละด่าน |
| :--- | :--- | :--- | :--- |
| `sfx_prep_wood_drop.wav` | `wood-small.wav` (*RPG Sound Pack* โดย **artisticdude**) | https://opengameart.org/content/rpg-sound-pack (`CC0 1.0`) | `playSliceOrWash()` — วางวัตถุดิบลงบนเขียงไม้เตรียมอาหาร (Phase 2) หรือถาดส่งมอบปลอดภัย (Phase 4 Quality Check) |
| `sfx_sun_mesh_net.wav` | `cloth.wav` (*RPG Sound Pack* โดย **artisticdude**) | https://opengameart.org/content/rpg-sound-pack (`CC0 1.0`) | **ด่าน 3 (การตากแห้ง):** เสียงสะบัดผ้ากางมุ้งตาข่ายคลุมตะแกรง (`MeshNetControlComponent`) และพลิกปลา/พริก |
| `sfx_fly_swat.wav` | `flyswatter.wav` (*Fly Swatter Squish Sound* โดย **qubodup**) | https://opengameart.org/content/fly-swatter-squish-sound (`CC0 1.0`) | **ด่าน 3 (การตากแห้ง):** `playFlySwat()` — เสียงตบไล่แมลงวัน 1 ช็อตคมชัดต่อการแตะไล่แมลงวัน 1 ตัว (`MovingFlyComponent`) |
| `sfx_jar_brine_bottle.wav` | `bottle.wav` (*RPG Sound Pack* โดย **artisticdude**) | https://opengameart.org/content/rpg-sound-pack (`CC0 1.0`) | **ด่าน 4 (การดอง) & ด่าน 7 (บรรจุภัณฑ์):** เสียงขวดโหล/เติมน้ำดองสะอาดท่วมวัตถุดิบและปิดจุกฝาโหล |
| `sfx_glass_jar_clink.wav` | `glass_001.wav` (*Kenney Interface Sounds*) | https://kenney.nl/assets/interface-sounds / https://github.com/Calinou/kenney-interface-sounds (`CC0 1.0`) | **ด่าน 4 & ด่าน 7:** เสียงกระทบแก้วใสตอนลวกโหลแก้วปลอดเชื้อ และจังหวะซีลปิดผนึกโหลแก้วสำเร็จ (`SEALED ✓`) |
| `sfx_jam_pot_boiling.mp3` | `cooking_without_cover_01.ogg` (*Boiling Water Loops* โดย **TinyWorlds**, แปลงเป็น `.mp3` และตัดเฟด 3.0 วินาที) | https://opengameart.org/content/boiling-water-loops (`CC0 1.0`) | **ด่าน 6 (การแปรรูปอาหาร/กวนแยม) & ด่าน 5 (การหมัก):** เสียงเดือดปุดๆ ขณะแตะวนคนหม้อกวนผลไม้ (`JamPotComponent`) |
| `sfx_can_metal_check.wav` | `metal-small1.wav` (*RPG Sound Pack* โดย **artisticdude**) | https://opengameart.org/content/rpg-sound-pack (`CC0 1.0`) | **ด่าน 7 & ด่าน 8 (คลังเสบียง FIFO):** เสียงเคาะ/หยิบตรวจกระป๋องโลหะดี vs กระป๋องบวมพอง และจัดเรียงคลัง FIFO |
| `sfx_label_sticker_page.wav` | `BookFlip2.wav` (*Book Flip Sounds* โดย **Voltiment555**) | https://opengameart.org/content/book-flip-sounds (`CC0 1.0`) | **ด่าน 7 (ติดฉลาก) & หน้าสารานุกรม:** `playPageOrLabel()` — เสียงกระดาษพลิกหน้าสมุดสารานุกรมและเสียงแปะสติกเกอร์ `[ชื่ออาหาร]`, `[วันที่ผลิต]` |
