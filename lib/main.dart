import 'dart:js_interop';
import 'package:flutter/material.dart';

@JS('placaCoordinate')
external double coordinate(
  int axis,
  double ax,
  double ay,
  double bx,
  double by,
  double x,
  double y,
);

const pine = Color(0xff16372e);
const gold = Color(0xffffce73);
const mint = Color(0xffa1f3bc);
const paper = Color(0xfff3f4ed);
const names = ['A', 'B', 'C'];
const defaults = [Offset(20, 20), Offset(80, 20), Offset(50, 40)];
String mm(double value) => value.toStringAsFixed(2).replaceAll('.', ',');

void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: pine),
      scaffoldBackgroundColor: paper,
    ),
    home: const Calibration(),
  ),
);

class Calibration extends StatefulWidget {
  const Calibration({super.key});
  @override
  State<Calibration> createState() => _CalibrationState();
}

class _CalibrationState extends State<Calibration> {
  var points = [...defaults];
  int selected = 0;
  int? dragging;

  void move(int index, Offset value) {
    setState(
      () => points[index] = Offset(
        value.dx.clamp(0, 100).toDouble(),
        value.dy.clamp(0, 60).toDouble(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = points[0], b = points[1];
    final predicted = Offset(
      coordinate(0, a.dx, a.dy, b.dx, b.dy, 50, 40),
      coordinate(1, a.dx, a.dy, b.dx, b.dy, 50, 40),
    );
    final error = (predicted - points[2]).distance;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 970),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Text(
                  'Coordenadas de placa',
                  style: TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w700,
                    color: pine,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Arraste A e B para calibrar a placa. Posicione C no ponto de referência medido para conferir o desvio.',
                ),
                const SizedBox(height: 22),
                LayoutBuilder(
                  builder: (context, box) {
                    final size = Size(box.maxWidth, box.maxWidth * 0.5 + 40);
                    final plot = Rect.fromLTWH(
                      25,
                      20,
                      size.width - 50,
                      size.height - 40,
                    );
                    Offset screen(Offset p) => Offset(
                      plot.left + p.dx * plot.width / 100,
                      plot.bottom - p.dy * plot.height / 60,
                    );
                    Offset world(Offset p) => Offset(
                      (p.dx - plot.left) * 100 / plot.width,
                      (plot.bottom - p.dy) * 60 / plot.height,
                    );
                    return GestureDetector(
                      onPanDown: (event) {
                        dragging = null;
                        double nearest = 28;
                        for (int i = 0; i < 3; i++) {
                          final d = (event.localPosition - screen(points[i]))
                              .distance;
                          if (d < nearest) {
                            nearest = d;
                            dragging = i;
                          }
                        }
                        if (dragging != null)
                          setState(() => selected = dragging!);
                      },
                      onPanUpdate: (event) {
                        if (dragging != null)
                          move(dragging!, world(event.localPosition));
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: CustomPaint(
                          size: size,
                          painter: Board(
                            plot,
                            points.map(screen).toList(),
                            predicted.isFinite ? screen(predicted) : null,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('Ajustar ponto'),
                    SegmentedButton<int>(
                      segments: List.generate(
                        3,
                        (i) => ButtonSegment(value: i, label: Text(names[i])),
                      ),
                      selected: {selected},
                      onSelectionChanged: (s) =>
                          setState(() => selected = s.first),
                    ),
                    TextButton(
                      onPressed: () => setState(() {
                        points = [...defaults];
                        selected = 0;
                      }),
                      child: const Text('Restaurar exemplo'),
                    ),
                  ],
                ),
                for (final horizontal in [true, false])
                  Row(
                    children: [
                      SizedBox(
                        width: 105,
                        child: Text(
                          '${horizontal ? 'X' : 'Y'}   ${mm(horizontal ? points[selected].dx : points[selected].dy)} mm',
                        ),
                      ),
                      Expanded(
                        child: Slider(
                          value: horizontal
                              ? points[selected].dx
                              : points[selected].dy,
                          max: horizontal ? 100 : 60,
                          divisions: horizontal ? 1000 : 600,
                          onChanged: (v) => move(
                            selected,
                            horizontal
                                ? Offset(v, points[selected].dy)
                                : Offset(points[selected].dx, v),
                          ),
                        ),
                      ),
                    ],
                  ),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  error.isFinite
                      ? 'Desvio   ${mm(error)} mm'
                      : 'Calibração inválida',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: pine,
                  ),
                ),
                Text(
                  error.isFinite
                      ? 'C previsto   X ${mm(predicted.dx)} · Y ${mm(predicted.dy)} mm'
                      : 'Separe os fiduciais A e B para calcular a transformação.',
                ),
                const SizedBox(height: 12),
                const Text(
                  'A e B definem translação, rotação e escala uniforme. O anel amarelo marca a previsão para C. A distância até C medido é o desvio.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Board extends CustomPainter {
  final Rect plot;
  final List<Offset> marks;
  final Offset? predicted;
  Board(this.plot, this.marks, this.predicted);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(pine, BlendMode.src);
    final pen = Paint()..color = const Color(0xff34574b);
    for (int i = 0; i <= 10; i++) {
      final x = plot.left + plot.width * i / 10;
      canvas.drawLine(Offset(x, plot.top), Offset(x, plot.bottom), pen);
    }
    for (int i = 0; i <= 6; i++) {
      final y = plot.top + plot.height * i / 6;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), pen);
    }
    canvas.drawLine(
      marks[0],
      marks[1],
      pen
        ..color = mint
        ..strokeWidth = 2,
    );
    for (int i = 0; i < 3; i++) {
      canvas.drawCircle(marks[i], 7, pen..color = i == 2 ? Colors.white : mint);
      final label = TextPainter(
        text: TextSpan(
          text: names[i],
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, marks[i] + const Offset(9, -17));
    }
    if (predicted != null) {
      pen
        ..color = gold
        ..strokeWidth = 2;
      canvas.drawLine(marks[2], predicted!, pen);
      canvas.drawCircle(predicted!, 11, pen..style = PaintingStyle.stroke);
    }
  }

  @override
  bool shouldRepaint(Board oldDelegate) => true;
}
