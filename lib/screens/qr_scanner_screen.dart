import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/mock_data.dart';
import 'package_detail_screen.dart';
import '../core/widgets.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});
  @override State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen>
    with SingleTickerProviderStateMixin {
  bool _scanning = false;
  bool _torchOn  = false;
  late AnimationController _scanAnim;
  late Animation<double> _scanLine;

  @override
  void initState() {
    super.initState();
    _scanAnim = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _scanLine = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _scanAnim, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _scanAnim.dispose(); super.dispose(); }

  void _simulateScan() {
    setState(() => _scanning = true);
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() => _scanning = false);
      // Simulate finding a package with qr code "geshtar_p1"
      final pkg = MockData.packages.firstWhere((p) => p.qrCode == 'geshtar_p1');
      _showFoundDialog(pkg);
    });
  }

  void _showFoundDialog(ARPackage pkg) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _FoundPackageSheet(
        package: pkg,
        onOpen: () {
          Navigator.pop(context);
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => PackageDetailScreen(package: pkg),
          ));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Scan QR Code',
            style: TextStyle(color: Colors.white, fontFamily: 'PlayfairDisplay', fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off,
                color: _torchOn ? AppColors.accentLight : Colors.white),
            onPressed: () => setState(() => _torchOn = !_torchOn),
            tooltip: 'Toggle torch',
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Stack(
        children: [
          // Camera feed placeholder
          Container(
            color: const Color(0xFF111111),
            child: Center(
              child: Icon(Icons.camera_alt_outlined,
                  color: Colors.white.withOpacity(0.1), size: 80),
            ),
          ),

          // Scanner overlay
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                // ── Scanner frame ─────────────────────────────────────
                SizedBox(
                  width: 260, height: 260,
                  child: Stack(
                    children: [
                      // Corner decorations
                      const _ScannerCorner(top: true, left: true),
                      const _ScannerCorner(top: true, left: false),
                      const _ScannerCorner(top: false, left: true),
                      const _ScannerCorner(top: false, left: false),

                      // Animated scan line
                      AnimatedBuilder(
                        animation: _scanLine,
                        builder: (_, __) => Positioned(
                          top: _scanLine.value * 240,
                          left: 10, right: 10,
                          child: Container(
                            height: 2,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  AppColors.primaryLight.withOpacity(0.8),
                                  AppColors.primaryLight,
                                  AppColors.primaryLight.withOpacity(0.8),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Loading overlay during scan
                      if (_scanning)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(color: AppColors.primaryLight),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Instructions
                Text(
                  _scanning ? 'Scanning...' : 'Point your camera at a QR code',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 15, fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _scanning ? 'Identifying AR package' : 'The QR code will be detected automatically',
                  style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13),
                ),
              ],
            ),
          ),

          // ── Bottom controls ──────────────────────────────────────────
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                ),
              ),
              child: Column(children: [
                // Demo simulate button
                ElevatedButton.icon(
                  onPressed: _scanning ? null : _simulateScan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.qr_code_scanner, size: 20),
                  label: Text(_scanning ? 'Scanning...' : 'Simulate QR Scan (Demo)',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {},
                  child: Text('Or enter code manually',
                      style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Scanner corner decoration ────────────────────────────────────────────────
class _ScannerCorner extends StatelessWidget {
  final bool top, left;
  const _ScannerCorner({required this.top, required this.left});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top ? 0 : null, bottom: top ? null : 0,
      left: left ? 0 : null, right: left ? null : 0,
      child: SizedBox(
        width: 28, height: 28,
        child: CustomPaint(painter: _CornerPainter(top: top, left: left)),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final bool top, left;
  const _CornerPainter({required this.top, required this.left});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primaryLight
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final x = left ? 0.0 : size.width;
    final y = top  ? 0.0 : size.height;

    canvas.drawLine(Offset(x, y + (top ? 0 : -24)), Offset(x, y + (top ? 24 : 0)), paint);
    canvas.drawLine(Offset(x + (left ? 0 : -24), y), Offset(x + (left ? 24 : 0), y), paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── Found Package Bottom Sheet ───────────────────────────────────────────────
class _FoundPackageSheet extends StatelessWidget {
  final ARPackage package;
  final VoidCallback onOpen;

  const _FoundPackageSheet({required this.package, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 20),

          // Success icon
          Container(
            width: 60, height: 60,
            decoration: const BoxDecoration(color: AppColors.successSurface, shape: BoxShape.circle),
            child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 30),
          ),
          const SizedBox(height: 12),
          const Text('Package Found!',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.success)),
          const SizedBox(height: 16),

          // Package info
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(children: [
              PackageThumbnailPlaceholder(subject: package.subject, height: 60),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SubjectChip(label: package.subject, small: true),
                const SizedBox(height: 4),
                Text(package.title,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text('📍 ${package.siteLocation}',
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ])),
            ]),
          ),
          const SizedBox(height: 20),

          ElevatedButton.icon(
            onPressed: onOpen,
            style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
            icon: const Icon(Icons.view_in_ar_rounded, size: 20),
            label: const Text('Open AR Package', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continue Scanning'),
          ),
        ],
      ),
    );
  }
}
