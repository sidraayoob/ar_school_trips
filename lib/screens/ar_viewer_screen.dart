import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/mock_data.dart';

class ARViewerScreen extends StatefulWidget {
  final ARPackage package;
  const ARViewerScreen({super.key, required this.package});
  @override State<ARViewerScreen> createState() => _ARViewerScreenState();
}

class _ARViewerScreenState extends State<ARViewerScreen>
    with TickerProviderStateMixin {
  double _scale = 1.0;
  double _prevScale = 1.0;
  double _rotation = 0;
  Offset _position = Offset.zero;
  bool _showLabels  = true;
  bool _arMode      = false;
  int? _activeLabelIndex;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 1))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.8, end: 1.2).animate(
        CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _pulseCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final pkg = widget.package;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black.withOpacity(0.7),
        foregroundColor: Colors.white,
        title: Text(pkg.title,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontFamily: 'PlayfairDisplay')),
        actions: [
          // Labels toggle
          IconButton(
            icon: Icon(_showLabels ? Icons.label_rounded : Icons.label_off_outlined,
                color: _showLabels ? AppColors.accentLight : Colors.white54),
            onPressed: () => setState(() { _showLabels = !_showLabels; _activeLabelIndex = null; }),
            tooltip: 'Toggle Labels',
          ),
          // AR mode toggle
          IconButton(
            icon: Icon(_arMode ? Icons.view_in_ar : Icons.view_in_ar_outlined,
                color: _arMode ? AppColors.primaryLight : Colors.white),
            onPressed: () => setState(() => _arMode = !_arMode),
            tooltip: 'AR Mode',
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Stack(
        children: [
          // ── 3D Model viewer area ──────────────────────────────────────
          _arMode ? _buildARBackground() : _build3DBackground(),

          // ── Interactive model area ────────────────────────────────────
          Center(
            child: GestureDetector(
              onScaleStart: (d) => _prevScale = _scale,
              onScaleUpdate: (d) => setState(() {
                _scale = (_prevScale * d.scale).clamp(0.5, 3.5);
                _rotation += d.rotation;
                _position += d.focalPointDelta;
              }),
              onDoubleTap: () => setState(() {
                _scale = 1.0; _rotation = 0; _position = Offset.zero;
              }),
              child: Transform.translate(
                offset: _position,
                child: Transform.rotate(
                  angle: _rotation,
                  child: Transform.scale(
                    scale: _scale,
                    child: SizedBox(
                      width: 280, height: 280,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Model placeholder
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.04),
                              shape: BoxShape.circle,
                            ),
                          ),
                          Text('🏛️', style: TextStyle(
                            fontSize: 110 * _scale.clamp(0.5, 1.5),
                          )),

                          // Label hotspots
                          if (_showLabels && pkg.labels.isNotEmpty)
                            ..._buildLabelHotspots(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Active label popup ────────────────────────────────────────
          if (_activeLabelIndex != null && _showLabels)
            Positioned(
              bottom: 140, left: 20, right: 20,
              child: _LabelPopup(
                label: pkg.labels[_activeLabelIndex!],
                onClose: () => setState(() => _activeLabelIndex = null),
              ),
            ),

          // ── Gesture hint ──────────────────────────────────────────────
          Positioned(
            top: 12, left: 0, right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Pinch to zoom  •  Drag to rotate  •  Double-tap to reset',
                  style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 11),
                ),
              ),
            ),
          ),

          // ── Bottom controls ───────────────────────────────────────────
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.85)],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Scale indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('${(_scale * 100).round()}%',
                          style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Action buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _ControlBtn(icon: Icons.remove, label: 'Zoom Out',
                          onTap: () => setState(() => _scale = (_scale - 0.2).clamp(0.5, 3.5))),
                      _ControlBtn(icon: Icons.add, label: 'Zoom In',
                          onTap: () => setState(() => _scale = (_scale + 0.2).clamp(0.5, 3.5))),
                      _ControlBtn(icon: Icons.rotate_left, label: 'Rotate',
                          onTap: () => setState(() => _rotation -= 0.3)),
                      _ControlBtn(icon: Icons.rotate_right, label: 'Rotate',
                          onTap: () => setState(() => _rotation += 0.3)),
                      _ControlBtn(
                        icon: Icons.refresh_rounded, label: 'Reset',
                        onTap: () => setState(() { _scale = 1.0; _rotation = 0; _position = Offset.zero; }),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildLabelHotspots() {
    final positions = [
      const Offset(-60, -70),
      const Offset(60, -40),
      const Offset(-80, 50),
      const Offset(70, 60),
    ];
    return List.generate(
      widget.package.labels.length.clamp(0, positions.length),
          (i) => Positioned(
        left: 140 + positions[i].dx - 12,
        top:  140 + positions[i].dy - 12,
        child: GestureDetector(
          onTap: () => setState(() => _activeLabelIndex = _activeLabelIndex == i ? null : i),
          child: AnimatedBuilder(
            animation: _pulseAnim,
            builder: (_, __) => Transform.scale(
              scale: _activeLabelIndex == i ? _pulseAnim.value : 1.0,
              child: Container(
                width: 24, height: 24,
                decoration: BoxDecoration(
                  color: _activeLabelIndex == i ? AppColors.accentLight : AppColors.primaryLight,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.6), blurRadius: 8)],
                ),
                child: Center(
                  child: Text('${i + 1}',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _build3DBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center, radius: 0.8,
          colors: [Color(0xFF1B3A35), Color(0xFF0D1F1C), Color(0xFF050F0D)],
        ),
      ),
    );
  }

  Widget _buildARBackground() {
    return Stack(children: [
      Container(color: const Color(0xFF1A1A2E)),
      Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.camera_alt_outlined, color: Colors.white.withOpacity(0.08), size: 80),
          const SizedBox(height: 12),
          Text('Camera feed would appear here',
              style: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 13)),
        ]),
      ),
    ]);
  }
}

class _LabelPopup extends StatelessWidget {
  final ARLabel label; final VoidCallback onClose;
  const _LabelPopup({required this.label, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.88),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryLight.withOpacity(0.4)),
      ),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: const BoxDecoration(color: AppColors.primarySurface, shape: BoxShape.circle),
          child: const Icon(Icons.info_outline, color: AppColors.primary, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label.text,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 4),
          Text(label.description,
              style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7), height: 1.4)),
        ])),
        IconButton(
          icon: const Icon(Icons.close, color: Colors.white54, size: 18),
          onPressed: onClose, padding: EdgeInsets.zero, constraints: const BoxConstraints(),
        ),
      ]),
    );
  }
}

class _ControlBtn extends StatelessWidget {
  final IconData icon; final String label; final VoidCallback onTap;
  const _ControlBtn({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56, height: 56,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}
