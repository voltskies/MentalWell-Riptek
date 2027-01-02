import 'package:material_ui/material_ui.dart';

import '../core/app_colors.dart';

class DrawingScreen extends StatefulWidget {
  const DrawingScreen({super.key});

  @override
  State<DrawingScreen> createState() => _DrawingScreenState();
}

class _DrawingScreenState extends State<DrawingScreen> {
  static const _colors = [
    Color(0xFF25304A),
    AppColors.primary,
    Color(0xFFE9573F),
    Color(0xFFF6BB42),
    Color(0xFF56B389),
    Color(0xFF5D9CEC),
    Color(0xFF967ADC),
    Color(0xFFEC87C0),
  ];

  final List<_Stroke> _strokes = [];
  Color _selectedColor = AppColors.primary;
  _DrawingTool _selectedTool = _DrawingTool.pen;
  int _revision = 0;

  double get _strokeWidth => switch (_selectedTool) {
    _DrawingTool.pen => 3,
    _DrawingTool.brush => 9,
    _DrawingTool.eraser => 22,
  };

  void _startStroke(Offset point) {
    setState(() {
      _strokes.add(
        _Stroke(
          points: [point],
          color: _selectedTool == _DrawingTool.eraser
              ? Colors.white
              : _selectedColor,
          width: _strokeWidth,
        ),
      );
      _revision++;
    });
  }

  void _addPoint(Offset point) {
    if (_strokes.isEmpty) return;
    setState(() {
      _strokes.last.points.add(point);
      _revision++;
    });
  }

  void _undo() {
    if (_strokes.isEmpty) return;
    setState(() {
      _strokes.removeLast();
      _revision++;
    });
  }

  void _clearCanvas() {
    if (_strokes.isEmpty) return;
    setState(() {
      _strokes.clear();
      _revision++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.backgroundTop, AppColors.background],
          stops: [0, 0.48],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 15,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.white, Color(0xFFB7D0FF)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 5,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Emotional Palette',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Tumpahkan pikiranmu di sini. Satu coretan sudah cukup.',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primaryLight),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 5,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanStart: (details) =>
                          _startStroke(details.localPosition),
                      onPanUpdate: (details) =>
                          _addPoint(details.localPosition),
                      child: CustomPaint(
                        painter: _DrawingPainter(
                          strokes: _strokes,
                          revision: _revision,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _ToolButton(
                    label: 'Pen',
                    icon: Icons.edit_rounded,
                    selected: _selectedTool == _DrawingTool.pen,
                    onPressed: () =>
                        setState(() => _selectedTool = _DrawingTool.pen),
                  ),
                  const SizedBox(width: 8),
                  _ToolButton(
                    label: 'Brush',
                    icon: Icons.brush_rounded,
                    selected: _selectedTool == _DrawingTool.brush,
                    onPressed: () =>
                        setState(() => _selectedTool = _DrawingTool.brush),
                  ),
                  const SizedBox(width: 8),
                  _ToolButton(
                    label: 'Eraser',
                    icon: Icons.auto_fix_normal_rounded,
                    selected: _selectedTool == _DrawingTool.eraser,
                    onPressed: () =>
                        setState(() => _selectedTool = _DrawingTool.eraser),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Undo',
                    onPressed: _strokes.isEmpty ? null : _undo,
                    icon: const Icon(Icons.undo_rounded),
                  ),
                  IconButton(
                    tooltip: 'Clear canvas',
                    onPressed: _strokes.isEmpty ? null : _clearCanvas,
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Text(
                    'Color',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _colors
                            .map(
                              (color) => Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: _ColorButton(
                                  color: color,
                                  selected: _selectedColor == color,
                                  onPressed: () => setState(() {
                                    _selectedColor = color;
                                    _selectedTool = _DrawingTool.pen;
                                  }),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: IconButton(
        style: IconButton.styleFrom(
          foregroundColor: selected ? Colors.white : AppColors.primary,
          backgroundColor: selected ? AppColors.primary : Colors.white,
        ),
        onPressed: onPressed,
        icon: Icon(icon),
      ),
    );
  }
}

class _ColorButton extends StatelessWidget {
  const _ColorButton({
    required this.color,
    required this.selected,
    required this.onPressed,
  });

  final Color color;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Select color',
      selected: selected,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: selected ? 30 : 24,
          height: selected ? 30 : 24,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? AppColors.primary : Colors.white,
              width: selected ? 3 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _DrawingTool { pen, brush, eraser }

class _Stroke {
  _Stroke({required this.points, required this.color, required this.width});

  final List<Offset> points;
  final Color color;
  final double width;
}

class _DrawingPainter extends CustomPainter {
  const _DrawingPainter({required this.strokes, required this.revision});

  final List<_Stroke> strokes;
  final int revision;

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      if (stroke.points.length == 1) {
        canvas.drawCircle(
          stroke.points.first,
          stroke.width / 2,
          paint..style = PaintingStyle.fill,
        );
        continue;
      }

      final path = Path()
        ..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (final point in stroke.points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter oldDelegate) =>
      revision != oldDelegate.revision;
}
