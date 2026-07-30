import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Russian Roulette',
      theme: ThemeData.dark(useMaterial3: true),
      home: const RussianRoulette(),
    );
  }
}

/// ----------------------------------------------------------------
/// CÁC GIAI ĐOẠN CỦA TRÒ CHƠI
/// ----------------------------------------------------------------
enum GamePhase { setup, loadingAnim, playing, gameOver }

class RussianRoulette extends StatefulWidget {
  const RussianRoulette({super.key});

  @override
  State<RussianRoulette> createState() => _RussianRouletteState();
}

class _RussianRouletteState extends State<RussianRoulette>
    with TickerProviderStateMixin {
  // ----- cấu hình nhập vào -----
  int bulletCount = 1; // số viên đạn (1-6)
  static const int maxShots = 6; // kết thúc khi bắn đủ 6 lần (hết ổ đạn)

  // ----- trạng thái game -----
  GamePhase phase = GamePhase.setup;
  late List<bool> chambers; // 6 buồng đạn, true = có đạn
  late List<int>
  bulletPositions; // vị trí (0-5) của từng viên đạn, theo thứ tự nhét vào
  int currentChamber = 0; // buồng đang ở nòng súng
  int currentTurn = 0; // số lần đã bắn (0-based)
  List<String> log = []; // lịch sử "Lượt 1: An toàn", v.v.
  bool? lastShotWasBang; // để hiện hiệu ứng đỏ/xanh

  // ----- animation controllers -----
  late AnimationController _loadCylinderCtrl; // nhét từng viên đạn
  late AnimationController _coverCtrl; // đóng nắp che ổ đạn
  late AnimationController _spinCtrl; // quay nòng nhanh
  late AnimationController _raiseCtrl; // giơ súng lên
  late AnimationController _fireCtrl; // giật khi bắn (mỗi phát)

  final AudioPlayer _sfx = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _loadCylinderCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _coverCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _raiseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fireCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
  }

  @override
  void dispose() {
    _loadCylinderCtrl.dispose();
    _coverCtrl.dispose();
    _spinCtrl.dispose();
    _raiseCtrl.dispose();
    _fireCtrl.dispose();
    _sfx.dispose();
    super.dispose();
  }

  // ----------------------------------------------------------------
  // BẮT ĐẦU GAME: random vị trí đạn rồi chạy animation
  // ----------------------------------------------------------------
  Future<void> _startGame() async {
    final rnd = Random();
    final positions = List<int>.generate(6, (i) => i)..shuffle(rnd);
    bulletPositions = positions.sublist(0, bulletCount);
    chambers = List<bool>.filled(6, false);
    for (final p in bulletPositions) {
      chambers[p] = true;
    }
    currentChamber = 0;
    currentTurn = 0;
    log.clear();
    lastShotWasBang = null;

    setState(() => phase = GamePhase.loadingAnim);

    // 1) nhét từng viên đạn một, đúng bằng số lượng đã chọn
    _loadCylinderCtrl.reset();
    _loadCylinderCtrl.duration = Duration(
      milliseconds: 450 * bulletCount + 200,
    );
    await _loadCylinderCtrl.forward();

    // 2) đóng nắp che ổ đạn lại (không còn thấy đạn ở đâu nữa)
    _coverCtrl.reset();
    await _coverCtrl.forward();

    // 3) quay nòng thật nhanh (đã bị che nên không lộ vị trí đạn)
    _spinCtrl.reset();
    await _spinCtrl.forward();

    // 4) giơ súng lên sẵn sàng
    _raiseCtrl.reset();
    await _raiseCtrl.forward();

    if (!mounted) return;
    setState(() => phase = GamePhase.playing);
  }

  // ----------------------------------------------------------------
  // BÓP CÒ
  // ----------------------------------------------------------------
  Future<void> _fire() async {
    if (phase != GamePhase.playing || _fireCtrl.isAnimating) return;

    final isBang = chambers[currentChamber];

    _fireCtrl.reset();
    await _fireCtrl.forward();

    try {
      await _sfx.stop();
      await _sfx.play(
        AssetSource(isBang ? 'sounds/pistol-bang.mp3' : 'sounds/pistol-click.mp3'),
      );
    } catch (e) {
      debugPrint('LỖI PHÁT ÂM THANH: $e');
      if (isBang) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.lightImpact();
        SystemSound.play(SystemSoundType.click);
      }
    }

    setState(() {
      lastShotWasBang = isBang;
      log.add(
        'Lượt ${currentTurn + 1}: ${isBang ? "BÙM! Trúng đạn." : "An toàn (cạch)."}',
      );
      currentChamber = (currentChamber + 1) % 6;
      currentTurn++;
    });

    // đợi chút để người chơi thấy hiệu ứng trước khi chuyển lượt / kết thúc
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    if (currentTurn == maxShots) {
      setState(() => phase = GamePhase.gameOver);
    } else {
      setState(() => lastShotWasBang = null);
    }
  }

  void _restart() {
    // dừng mọi animation đang chạy dở (phòng khi reset giữa chừng lúc đang load/bắn)
    _loadCylinderCtrl.stop();
    _coverCtrl.stop();
    _spinCtrl.stop();
    _raiseCtrl.stop();
    _fireCtrl.stop();
    setState(() {
      phase = GamePhase.setup;
      lastShotWasBang = null;
      currentTurn = 0;
      currentChamber = 0;
      log.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14161A),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Russian Roulette'),
        centerTitle: true,
        actions: [
          if (phase != GamePhase.setup)
            IconButton(
              tooltip: 'Về màn hình đầu',
              icon: const Icon(Icons.restart_alt),
              onPressed: _confirmResetToSetup,
            ),
        ],
      ),
      body: SafeArea(
        child: switch (phase) {
          GamePhase.setup => _buildSetup(),
          GamePhase.loadingAnim => _buildLoadingAnim(),
          GamePhase.playing => _buildPlaying(),
          GamePhase.gameOver => _buildGameOver(),
        },
      ),
    );
  }

  // Bấm nút reset giữa chừng -> hỏi xác nhận rồi mới quay lại setup
  Future<void> _confirmResetToSetup() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E2024),
        title: const Text('Chơi lại từ đầu?'),
        content: const Text(
          'Ván chơi hiện tại sẽ bị hủy và quay về màn hình nhập liệu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Đồng ý'),
          ),
        ],
      ),
    );
    if (confirmed == true) _restart();
  }

  // ================================================================
  // MÀN HÌNH 1: NHẬP SỐ ĐẠN + SỐ NGƯỜI
  // ================================================================
  Widget _buildSetup() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.album, size: 90, color: Colors.grey),
            const SizedBox(height: 8),
            const Text(
              'Cấu hình ván chơi',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            _counterRow(
              label: 'Số viên đạn (1-6)',
              value: bulletCount,
              min: 1,
              max: 6,
              onChanged: (v) => setState(() => bulletCount = v),
            ),
            const SizedBox(height: 8),
            const Text(
              'Trò chơi kết thúc khi bắn đủ 6 lần (hết ổ đạn)\nhoặc bấm nút reset ở góc trên.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _startGame,
                child: const Text(
                  'Nạp đạn & Bắt đầu',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _counterRow({
    required String label,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 16, color: Colors.grey)),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              iconSize: 32,
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: value > min ? () => onChanged(value - 1) : null,
            ),
            SizedBox(
              width: 60,
              child: Text(
                '$value',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              iconSize: 32,
              icon: const Icon(Icons.add_circle_outline),
              onPressed: value < max ? () => onChanged(value + 1) : null,
            ),
          ],
        ),
      ],
    );
  }

  // ================================================================
  // MÀN HÌNH 2: NHÉT ĐẠN -> CHE NẮP Ổ ĐẠN -> QUAY NÒNG -> GIƠ SÚNG
  // ================================================================
  Widget _buildLoadingAnim() {
    return Center(
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _loadCylinderCtrl,
          _coverCtrl,
          _spinCtrl,
          _raiseCtrl,
        ]),
        builder: (context, _) {
          final loadT = _loadCylinderCtrl.value;
          final coverT = _coverCtrl.value;
          final spinT = _spinCtrl.value;

          // giai đoạn giơ súng: dịch từ dưới lên + phóng to nhẹ (chạy song song, luôn tính)
          final raiseT = Curves.easeOutBack.transform(_raiseCtrl.value);
          final offsetY = (1 - raiseT) * 160;
          final scale = 0.85 + raiseT * 0.25;

          Set<int> visibleChambers;
          double lidProgress;
          bool showLid;
          double spinAngle;
          String status;

          if (loadT < 1) {
            // GIAI ĐOẠN 1: nhét từng viên đạn một, đúng bằng số lượng đã chọn
            final insertedCount = (loadT * bulletCount).floor().clamp(
              0,
              bulletCount,
            );
            visibleChambers = bulletPositions.take(insertedCount).toSet();
            lidProgress = 0;
            showLid = false;
            spinAngle = 0;
            status = 'Đang nhét đạn... ($insertedCount/$bulletCount viên)';
          } else if (coverT < 1) {
            // GIAI ĐOẠN 2: đã nhét xong, đóng nắp che ổ đạn lại
            visibleChambers = bulletPositions.toSet();
            lidProgress = Curves.easeInOut.transform(coverT);
            showLid = true;
            spinAngle = 0;
            status = 'Đang đóng nắp ổ đạn...';
          } else if (spinT < 1) {
            // GIAI ĐOẠN 3: quay nòng thật nhanh, ổ đạn đã bị che kín
            visibleChambers = const {};
            lidProgress = 1;
            showLid =
                false; // đã đóng hẳn, cả ổ đạn coi như kín, không cần vẽ nắp riêng
            spinAngle = Curves.decelerate.transform(spinT) * 20 * pi;
            status = 'Đang quay nòng súng...';
          } else {
            // GIAI ĐOẠN 4: giơ súng lên sẵn sàng
            visibleChambers = const {};
            lidProgress = 1;
            showLid = false;
            spinAngle = Curves.decelerate.transform(1.0) * 20 * pi;
            status = 'Sẵn sàng!';
          }

          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.translate(
                offset: Offset(0, offsetY),
                child: Transform.scale(
                  scale: scale,
                  child: _Revolver(
                    cylinderAngle: spinAngle,
                    chambers: chambers,
                    visibleChambers: visibleChambers,
                    showLid: showLid,
                    lidProgress: lidProgress,
                  ),
                ),
              ),
              const SizedBox(height: 36),
              Text(
                status,
                style: const TextStyle(fontSize: 18, color: Colors.grey),
              ),
            ],
          );
        },
      ),
    );
  }

  // ================================================================
  // MÀN HÌNH 3: CHƠI - BẤM VÀO MÀN HÌNH ĐỂ BẮN
  // ================================================================
  Widget _buildPlaying() {
    final flashColor = lastShotWasBang == null
        ? Colors.transparent
        : (lastShotWasBang!
              ? Colors.red.withOpacity(0.35)
              : Colors.green.withOpacity(0.25));

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _fire,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        color: flashColor,
        width: double.infinity,
        height: double.infinity,
        child: Column(
          children: [
            const SizedBox(height: 12),
            Text(
              'Lượt bắn: ${currentTurn + 1} / $maxShots',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Buồng đạn hiện tại: ${currentChamber + 1}/6',
              style: const TextStyle(color: Colors.grey),
            ),
            Expanded(
              child: Center(
                child: AnimatedBuilder(
                  animation: _fireCtrl,
                  builder: (context, _) {
                    final t = _fireCtrl.value;
                    // giật lùi rồi trở lại: dùng sin để có hiệu ứng recoil
                    final recoil = sin(t * pi) * -18;
                    return Transform.translate(
                      offset: Offset(0, recoil),
                      child: _Revolver(
                        cylinderAngle: 0,
                        chambers: chambers,
                        visibleChambers: const {},
                        showLid: false,
                        lidProgress: 1,
                        muzzleFlash:
                            t > 0 && t < 0.6 && lastShotWasBang == true,
                      ),
                    );
                  },
                ),
              ),
            ),
            if (lastShotWasBang != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  lastShotWasBang! ? 'BÙM!' : 'CẠCH...',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: lastShotWasBang!
                        ? Colors.redAccent
                        : Colors.greenAccent,
                  ),
                ),
              )
            else
              const Padding(
                padding: EdgeInsets.only(bottom: 28),
                child: Text(
                  'Chạm vào màn hình để bóp cò',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // MÀN HÌNH 4: KẾT THÚC
  // ================================================================
  Widget _buildGameOver() {
    final banged = log.where((l) => l.contains('BÙM')).toList();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              banged.isEmpty ? Icons.emoji_events : Icons.dangerous,
              size: 80,
              color: banged.isEmpty ? Colors.amber : Colors.redAccent,
            ),
            const SizedBox(height: 16),
            const Text(
              'Ván chơi kết thúc',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 260),
              child: SingleChildScrollView(
                child: Column(
                  children: log
                      .map(
                        (l) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            l,
                            style: TextStyle(
                              fontSize: 16,
                              color: l.contains('BÙM')
                                  ? Colors.redAccent
                                  : Colors.greenAccent,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _restart,
                icon: const Icon(Icons.replay),
                label: const Text('Chơi lại', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ----------------------------------------------------------------
/// WIDGET VẼ KHẨU SÚNG LỤC (revolver) ĐƠN GIẢN BẰNG CustomPaint
/// Không cần asset ảnh, tự vẽ để chạy được ngay.
/// ----------------------------------------------------------------
class _Revolver extends StatelessWidget {
  final double cylinderAngle;
  final List<bool> chambers;
  final Set<int>
  visibleChambers; // những buồng đạn đang được hiển thị (chưa bị che)
  final bool showLid; // có đang vẽ nắp trượt che ổ đạn hay không
  final double lidProgress; // 0 = nắp còn mở, 1 = nắp đã đóng kín
  final bool muzzleFlash;

  const _Revolver({
    required this.cylinderAngle,
    required this.chambers,
    required this.visibleChambers,
    required this.showLid,
    required this.lidProgress,
    this.muzzleFlash = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      height: 260,
      child: CustomPaint(
        painter: _RevolverPainter(
          cylinderAngle: cylinderAngle,
          chambers: chambers,
          visibleChambers: visibleChambers,
          showLid: showLid,
          lidProgress: lidProgress,
          muzzleFlash: muzzleFlash,
        ),
      ),
    );
  }
}

class _RevolverPainter extends CustomPainter {
  final double cylinderAngle;
  final List<bool> chambers;
  final Set<int> visibleChambers;
  final bool showLid;
  final double lidProgress;
  final bool muzzleFlash;

  _RevolverPainter({
    required this.cylinderAngle,
    required this.chambers,
    required this.visibleChambers,
    required this.showLid,
    required this.lidProgress,
    required this.muzzleFlash,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 10);
    final metalPaint = Paint()
      ..color = const Color(0xFF9AA0A6)
      ..style = PaintingStyle.fill;
    final darkPaint = Paint()
      ..color = const Color(0xFF3A3D42)
      ..style = PaintingStyle.fill;
    final gripPaint = Paint()
      ..color = const Color(0xFF5C4632)
      ..style = PaintingStyle.fill;

    // --- Tay cầm (grip) ---
    final gripRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(center.dx - 18, center.dy + 25, 36, 70),
      const Radius.circular(10),
    );
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.15);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawRRect(gripRect, gripPaint);
    canvas.restore();

    // --- Nòng súng (barrel) ---
    final barrelRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(center.dx + 20, center.dy - 8, 90, 16),
      const Radius.circular(4),
    );
    canvas.drawRRect(barrelRect, darkPaint);

    // đầu miệng nòng
    canvas.drawCircle(Offset(center.dx + 110, center.dy), 9, darkPaint);

    // --- Lửa đầu nòng khi bắn trúng đạn ---
    if (muzzleFlash) {
      final flashPaint = Paint()..color = Colors.orangeAccent;
      final flashPath = Path();
      final fx = center.dx + 120;
      final fy = center.dy;
      for (int i = 0; i < 6; i++) {
        final ang = i * pi / 3;
        flashPath.moveTo(fx, fy);
        flashPath.lineTo(fx + cos(ang) * 26, fy + sin(ang) * 26);
      }
      canvas.drawPath(
        flashPath,
        flashPaint
          ..strokeWidth = 4
          ..style = PaintingStyle.stroke,
      );
      canvas.drawCircle(
        Offset(fx, fy),
        10,
        Paint()..color = Colors.yellowAccent,
      );
    }

    // --- Ổ đạn (cylinder) ---
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(cylinderAngle);
    canvas.translate(-center.dx, -center.dy);

    canvas.drawCircle(center, 42, metalPaint);
    canvas.drawCircle(
      center,
      42,
      Paint()
        ..color = Colors.black45
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    for (int i = 0; i < 6; i++) {
      final ang = i * pi / 3;
      final cx = center.dx + cos(ang) * 26;
      final cy = center.dy + sin(ang) * 26;
      final hasBullet = chambers[i] && visibleChambers.contains(i);
      canvas.drawCircle(
        Offset(cx, cy),
        11,
        Paint()..color = const Color(0xFF1E2024),
      );
      if (hasBullet) {
        canvas.drawCircle(
          Offset(cx, cy),
          7,
          Paint()..color = const Color(0xFFC98A2B),
        );
      }
    }
    canvas.restore();

    // chốt giữa ổ đạn
    canvas.drawCircle(center, 6, darkPaint);

    // --- Nắp trượt che ổ đạn (chỉ vẽ trong lúc đang đóng nắp) ---
    if (showLid) {
      final lidCenter = Offset(center.dx + (1 - lidProgress) * 140, center.dy);
      final lidPaint = Paint()..color = const Color(0xFFC7CCD1);
      canvas.drawCircle(lidCenter, 44, lidPaint);
      canvas.drawCircle(
        lidCenter,
        44,
        Paint()
          ..color = Colors.black54
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      // chốt trung tâm nắp
      canvas.drawCircle(lidCenter, 6, darkPaint);
      // vài chi tiết trang trí (đinh tán) cho giống nắp kim loại thật
      for (int i = 0; i < 6; i++) {
        final ang = i * pi / 3 + pi / 6;
        canvas.drawCircle(
          Offset(lidCenter.dx + cos(ang) * 28, lidCenter.dy + sin(ang) * 28),
          3,
          darkPaint,
        );
      }
    }

    // --- Cò súng (trigger) ---
    final triggerPaint = Paint()..color = const Color(0xFF2B2D31);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(center.dx - 6, center.dy + 14, 8, 18),
        const Radius.circular(3),
      ),
      triggerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RevolverPainter old) {
    return old.cylinderAngle != cylinderAngle ||
        old.visibleChambers != visibleChambers ||
        old.showLid != showLid ||
        old.lidProgress != lidProgress ||
        old.muzzleFlash != muzzleFlash;
  }
}
