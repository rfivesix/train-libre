import 'dart:math' as math;

/// The rightmost column is anchored to the end of the fill.
class GoalPixelGrid {
  static const pitch = 8.0;
  static const side = 6.0;
  static const inset = (pitch - side) / 2;
  final double height;
  GoalPixelGrid(this.height);
  late final rows = (height / pitch).round();
  late final rowPitch = rows > 1 ? (height - pitch) / (rows - 1) : pitch;
  late final top = rows > 1 ? inset : (height - side) / 2;

  static final _cells = () {
    final random = math.Random(42);
    return List.generate(
      16384,
      (_) => (
        phase: random.nextDouble() * 2 * math.pi,
        cycles: 4 + random.nextInt(3),
        strength: random.nextDouble(),
      ),
    );
  }();

  static ({double phase, int cycles, double strength}) cell(int col, int row) =>
      _cells[(col * 131 + row) % _cells.length];
}
