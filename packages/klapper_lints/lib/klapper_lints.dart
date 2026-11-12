import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart' hide LintCode;

import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';

PluginBase createPlugin() => _KlapperLints();

/// Menegakkan "Aturan besi" DESIGN.md: nilai desain hanya lewat token
/// (`lib/design_system/tokens/`), tanpa gradien/glass/bayangan inline.
class _KlapperLints extends PluginBase {
  @override
  List<LintRule> getLintRules(CustomLintConfigs configs) => const [
    NoRawColor(),
    NoGradientOrGlass(),
    NoInlineShadow(),
    NoHardcodedDesignValue(),
  ];
}

/// Semua kode di luar token — data/model boleh dibaca, warna tidak.
/// Path bisa relatif (`lib/...`) atau absolut, jadi jangan andalkan awalan `/`.
bool _isInLib(String path) => RegExp(r'(^|/)lib/').hasMatch(path);

bool _isDesignFile(String path) => _isInLib(path) && !path.contains('/tokens/');

/// File widget: komponen, pattern, layar, app root.
bool _isWidgetFile(String path) =>
    _isDesignFile(path) &&
    (path.contains('/design_system/components/') ||
        path.contains('/design_system/patterns/') ||
        path.contains('/screens/') ||
        path.endsWith('/lib/main.dart'));

/// Angka anonim di dalam pohon widget harus lewat token. Konstanta bernama
/// punya tempatnya sendiri: `lib/design_system/tokens/`.
///
/// String yang bukan desain (mis. `'0'` untuk padLeft) tidak diperiksa.
String _callee(InstanceCreationExpression node) =>
    node.constructorName.toString();

class NoRawColor extends DartLintRule {
  const NoRawColor() : super(code: _code);

  static const _code = LintCode(
    name: 'klapper_no_raw_color',
    problemMessage:
        'Warna hardcoded di luar token. Pakai KlapperPalette atau ColorScheme.',
    errorSeverity: DiagnosticSeverity.ERROR,
  );

  static const _banned = {'Color', 'Color.fromARGB', 'Color.fromRGBO'};

  @override
  void run(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    if (!_isDesignFile(resolver.path)) return;

    context.registry.addInstanceCreationExpression((node) {
      if (_banned.contains(_callee(node))) reporter.atNode(node, _code);
    });

    // Colors.<nama> — transparent diizinkan (bukan warna palet, tapi ketiadaan).
    context.registry.addPrefixedIdentifier((node) {
      if (node.prefix.name != 'Colors') return;
      if (node.identifier.name == 'transparent') return;
      reporter.atNode(node, _code);
    });

    context.registry.addMethodInvocation((node) {
      switch (node.methodName.name) {
        case 'withOpacity':
        case 'withValues':
        case 'withAlpha':
        case 'withRed':
        case 'withGreen':
        case 'withBlue':
        case 'withHue':
        case 'withSaturation':
        case 'withLightness':
          reporter.atNode(node, _code);
        default:
      }
    });
  }
}

class NoGradientOrGlass extends DartLintRule {
  const NoGradientOrGlass() : super(code: _code);

  static const _code = LintCode(
    name: 'klapper_no_gradient_or_glass',
    problemMessage:
        'Gradien dan glassmorphism dilarang (§1.4, §13: tanpa gradien, tanpa '
        'blur latar).',
    errorSeverity: DiagnosticSeverity.ERROR,
  );

  static const _banned = {
    'LinearGradient',
    'RadialGradient',
    'SweepGradient',
    'ui.Gradient.linear',
    'ui.Gradient.radial',
    'BackdropFilter',
  };

  @override
  void run(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    if (!_isDesignFile(resolver.path)) return;

    context.registry.addInstanceCreationExpression((node) {
      if (_banned.contains(_callee(node))) reporter.atNode(node, _code);
    });
  }
}

class NoInlineShadow extends DartLintRule {
  const NoInlineShadow() : super(code: _code);

  static const _code = LintCode(
    name: 'klapper_no_inline_shadow',
    problemMessage:
        'Bayangan hanya untuk sheet/modal, lewat KlapperElevation (§4).',
    errorSeverity: DiagnosticSeverity.ERROR,
  );

  @override
  void run(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    if (!_isDesignFile(resolver.path)) return;

    context.registry.addInstanceCreationExpression((node) {
      if (_callee(node) == 'BoxShadow') reporter.atNode(node, _code);
    });
  }
}

/// Angka anonim (ukuran, radius, durasi) di pohon widget harus lewat token.
class NoHardcodedDesignValue extends DartLintRule {
  const NoHardcodedDesignValue() : super(code: _code);

  static const _code = LintCode(
    name: 'klapper_no_hardcoded_design_value',
    problemMessage:
        'Nilai desain anonim di widget. Ambil dari KlapperSpacing, KlapperRadii, '
        'KlapperTypography, KlapperMotion, atau KlapperResponsive.',
    errorSeverity: DiagnosticSeverity.ERROR,
  );

  static const _bannedParams = {
    'fontSize',
    'letterSpacing',
    'height',
    'width',
    'elevation',
    'scrolledUnderElevation',
    'indicatorWeight',
    'blurRadius',
    'spreadRadius',
    'strokeWidth',
    'thickness',
    'minHeight',
    'maxHeight',
    'maxWidth',
    'minWidth',
    'horizontal',
    'vertical',
    'top',
    'bottom',
    'left',
    'right',
    'radius',
    'size',
    'spacing',
    'runSpacing',
    'gap',
    'milliseconds',
    'seconds',
  };

  @override
  void run(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    if (!_isWidgetFile(resolver.path)) return;

    context.registry.addNamedExpression((node) {
      if (!_bannedParams.contains(node.name.label.name)) return;
      final value = switch (node.expression) {
        DoubleLiteral(:final value) => value,
        IntegerLiteral(:final value?) => value.toDouble(),
        _ => null,
      };
      if (value == null) return;
      // 0 dan 1 bukan nilai desain; tidak ada token untuk itu.
      if (value == 0 || value == 1) return;
      reporter.atNode(node, _code);
    });
  }
}
