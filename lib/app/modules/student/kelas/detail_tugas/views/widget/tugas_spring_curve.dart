import 'package:flutter/animation.dart';

class TugasSpringCurve extends Curve {
  final double stiffness;
  final double damping;

  const TugasSpringCurve({required this.stiffness, required this.damping});

  @override
  double transformInternal(double t) {
    final sqrtOmega = stiffness.clamp(0.001, 1000.0);
    final zeta = damping / (2 * sqrtOmega);
    final omegaD =
        sqrtOmega * (zeta < 1 ? (1 - zeta * zeta).clamp(0.0, 1.0) : 0.0);

    if (zeta < 1 && omegaD > 0) {
      final decay = zeta * sqrtOmega;
      final envelope = _exp(-decay * t * 6);
      final oscillation = _cos(omegaD * t * 6);
      return 1.0 - envelope * oscillation;
    }
    final x = sqrtOmega * t * 6;
    return 1.0 - (1 + x) * _exp(-x);
  }

  static double _exp(double x) {
    if (x > 20) return 0.0;
    if (x < 0) return 1.0 / _exp(-x);
    double r = 1, term = 1;
    for (int i = 1; i <= 12; i++) {
      term *= x / i;
      r += term;
    }
    return r;
  }

  static double _cos(double x) {
    x = x % (2 * 3.14159265358979);
    double r = 1, term = 1;
    for (int i = 1; i <= 6; i++) {
      term *= -x * x / ((2 * i - 1) * (2 * i));
      r += term;
    }
    return r;
  }
}