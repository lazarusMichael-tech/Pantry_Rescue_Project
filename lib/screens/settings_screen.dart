import 'package:material_ui/material_ui.dart';

import '../models/game_progress.dart';
import '../services/audio_service.dart';
import '../services/save_service.dart';
import '../utils/game_constants.dart';
import '../widgets/game_button.dart';

/// Settings Screen for audio controls (BGM/SFX toggle & volume sliders)
/// and safe save/tutorial reset actions.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  AudioSettings _settings = SaveService.instance.audioSettings;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final loaded = await SaveService.instance.loadAudioSettings();
    if (!mounted) return;
    setState(() => _settings = loaded);
  }

  Future<void> _updateSettings(
    AudioSettings next, {
    bool debounce = false,
  }) async {
    setState(() => _settings = next);
    AudioService.instance.updateSettings(next);
    await SaveService.instance.saveAudioSettings(next, debounce: debounce);
  }

  Future<void> _confirmResetProgress() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: GameColors.creamCard,
        title: const Text('รีเซ็ตความก้าวหน้าทั้งหมด?'),
        content: const Text(
          'ดาว คะแนนสูงสุด และการปลดล็อกด่าน 2–10 จะถูกล้างกลับไปเริ่มต้นที่ด่าน 1',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('ยกเลิก'),
          ),
          GameButton(
            label: 'ยืนยันรีเซ็ต',
            compact: true,
            backgroundColor: GameColors.dangerRed,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await SaveService.instance.resetProgress();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('รีเซ็ตข้อมูลความก้าวหน้าเรียบร้อยแล้ว')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GameColors.creamBackground,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              color: GameColors.woodBrown,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      AudioService.instance.playButtonClick();
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'ตั้งค่าเกม (Settings)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Audio card
                    Expanded(
                      flex: 6,
                      child: Material(
                        color: GameColors.creamCard,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: const BorderSide(
                            color: GameColors.woodWarm,
                            width: 2,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'ระบบเสียง (Audio Settings)',
                                style: TextStyle(
                                  color: GameColors.textDark,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                activeThumbColor: GameColors.greenPrimary,
                                title: const Text('เพลงประกอบ (BGM)'),
                                subtitle: const Text(
                                  'เปิด/ปิดเสียงเพลงบรรยากาศในครัวกู้ภัย',
                                ),
                                value: _settings.bgmEnabled,
                                onChanged: (val) => _updateSettings(
                                  _settings.copyWith(bgmEnabled: val),
                                ),
                              ),
                              Row(
                                children: [
                                  const Text('ระดับ BGM'),
                                  Expanded(
                                    child: Slider(
                                      value: _settings.bgmVolume,
                                      activeColor: GameColors.greenPrimary,
                                      onChanged: _settings.bgmEnabled
                                          ? (v) => _updateSettings(
                                                _settings.copyWith(bgmVolume: v),
                                                debounce: true,
                                              )
                                          : null,
                                    ),
                                  ),
                                  Text('${(_settings.bgmVolume * 100).round()}%'),
                                ],
                              ),
                              const Divider(),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                activeThumbColor: GameColors.orangePrimary,
                                title: const Text('เสียงเอฟเฟกต์ (SFX)'),
                                subtitle: const Text(
                                  'เปิด/ปิดเสียงปุ่มกดและการแจ้งเตือน',
                                ),
                                value: _settings.sfxEnabled,
                                onChanged: (val) => _updateSettings(
                                  _settings.copyWith(sfxEnabled: val),
                                ),
                              ),
                              Row(
                                children: [
                                  const Text('ระดับ SFX'),
                                  Expanded(
                                    child: Slider(
                                      value: _settings.sfxVolume,
                                      activeColor: GameColors.orangePrimary,
                                      onChanged: _settings.sfxEnabled
                                          ? (v) => _updateSettings(
                                                _settings.copyWith(sfxVolume: v),
                                                debounce: true,
                                              )
                                          : null,
                                    ),
                                  ),
                                  Text('${(_settings.sfxVolume * 100).round()}%'),
                                ],
                              ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Save management card
                    Expanded(
                      flex: 4,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: GameColors.creamCard,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: GameColors.woodWarm,
                            width: 2,
                          ),
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'ข้อมูลการเล่น (Save Data)',
                                style: TextStyle(
                                  color: GameColors.textDark,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'ระบบบันทึกด่านที่ปลดล็อกและดาวสูงสุดลงในเครื่องอัตโนมัติ',
                                style: TextStyle(
                                  color: GameColors.textMuted,
                                  fontSize: 12.5,
                                ),
                              ),
                              const SizedBox(height: 16),
                              GameButton(
                                label: 'แสดงคู่มือเริ่มเล่นอีกครั้ง',
                                icon: Icons.help_outline_rounded,
                                backgroundColor: GameColors.cleanTeal,
                                expand: true,
                                compact: true,
                                onPressed: () async {
                                  await SaveService.instance
                                      .setTutorialCompleted(false);
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'เปิดการแสดงคู่มืออัตโนมัติในด่านที่ 1 แล้ว',
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 12),
                              GameButton(
                                label: 'รีเซ็ตความก้าวหน้าทั้งหมด',
                                icon: Icons.delete_forever_rounded,
                                backgroundColor: GameColors.dangerRed,
                                expand: true,
                                compact: true,
                                onPressed: _confirmResetProgress,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
