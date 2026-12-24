import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../foundation/widget_size.dart';
import '../foundation/widget_tint.dart';
import '../foundation/widget_variant.dart';
import '../theme/theme.dart';
import 'varianted_widget_state_color.dart';

extension WidgetPropertyX on WidgetProperty {
  /// Resolves the property for the given [tint].
  T tinted<T>(WidgetTint? tint) {
    return resolveWith(const <WidgetState>{}, tint: tint);
  }

  /// Resolves the property for the given [size].
  T sized<T>(Size size) {
    if (size is! WidgetSize) {
      throw ArgumentError('size must be a WidgetSize');
    }
    return resolveWith(const <WidgetState>{}, size: size);
  }

  /// Resolves the property for the given [variant].
  T varianted<T>(
    WidgetVariant? variant,
    Set<WidgetState> states,
    Color? seedColor, {
    WidgetTint? tint,
  }) {
    final self = this;
    if (self is VariantedWidgetStateColor) {
      return self.resolveColor(
        states,
        tint: tint,
        variant: variant,
        seedColor: seedColor,
      ) as T;
    }
    return resolveWith(
      states,
      variant: variant,
      tint: tint,
      extra: seedColor == null
          ? null
          : <String, dynamic>{'seedColor': seedColor},
    );
  }

  /// Resolves the property for the given [states].
  T stated<T>({Set<WidgetState> states = const {}}) {
    return resolveWith(states);
  }
}

abstract class WidgetProperty<T> extends WidgetStateProperty<T> {
  /// Returns a value of type `T` that depends on [states] and the other
  /// properties.
  T resolveWith(
    Set<WidgetState> states, {
    WidgetTint? tint,
    WidgetVariant? variant,
    WidgetSize? size,
    Map<String, dynamic>? extra,
  });

  static WidgetProperty<T> all<T>(T value) => WidgetPropertyAll<T>(value);

  /// Creates a [SizedWidgetProperty] that resolves to a set of [Size]
  /// based on the given [baseDimension] and [sizingUnit].
  static SizedWidgetProperty<Size> sizedSize(
    double baseDimension,
    double sizingUnit, [
    double scale = 1,
  ]) {
    return SizedWidgetProperty<Size>(
      small: Size.square((baseDimension - sizingUnit) * scale),
      medium: Size.square(baseDimension * scale),
      large: Size.square((baseDimension + sizingUnit) * scale),
    );
  }

  /// Creates a [SizedWidgetProperty] that resolves to a set of [EdgeInsets]
  /// based on the given [baseDimension] and [spacingUnit].
  static SizedWidgetProperty<EdgeInsets> sizedInsets(
    double baseDimension,
    double spacingUnit, [
    double scale = 1,
  ]) {
    return SizedWidgetProperty<EdgeInsets>(
      small: EdgeInsets.all((baseDimension - spacingUnit) * scale),
      medium: EdgeInsets.all(baseDimension * scale),
      large: EdgeInsets.all((baseDimension + spacingUnit) * scale),
    );
  }
}

class WidgetPropertyAll<T> implements WidgetProperty<T> {
  /// Constructs a [WidgetProperty] that always resolves to the given
  /// value.
  const WidgetPropertyAll(this.value);

  /// The value of the property that will be used for all states.
  final T value;

  @override
  T resolve(Set<WidgetState> states) => value;

  @override
  T resolveWith(
    Set<WidgetState> states, {
    WidgetTint? tint,
    WidgetVariant? variant,
    WidgetSize? size,
    Map<String, dynamic>? extra,
    ThemeData? theme,
  }) {
    return value;
  }

  @override
  String toString() {
    if (value is double) {
      return 'WidgetPropertyAll(${debugFormatDouble(value as double)})';
    } else {
      return 'WidgetPropertyAll($value)';
    }
  }
}

class TintedWidgetProperty<T> implements WidgetProperty<T> {
  const TintedWidgetProperty({
    required this.primary,
    required this.neutral,
    required this.success,
    required this.danger,
    required this.warning,
    required this.info,
    this.debugName,
  });

  final T primary;
  final T neutral;
  final T success;
  final T danger;
  final T warning;
  final T info;

  final String? debugName;

  @override
  T resolve(Set<WidgetState> states) => resolveWith(states);

  @override
  T resolveWith(
    Set<WidgetState> states, {
    WidgetTint? tint,
    WidgetVariant? variant,
    WidgetSize? size,
    Map<String, dynamic>? extra,
  }) {
    if (tint == null) {
      throw ArgumentError(
        'tint is required for ${debugName ?? T.runtimeType} property.',
      );
    }
    return switch (tint.namedTint) {
      NamedTint.primary => primary,
      NamedTint.neutral => neutral,
      NamedTint.success => success,
      NamedTint.danger => danger,
      NamedTint.warning => warning,
      NamedTint.info => info,
    };
  }
}

class VariantedWidgetProperty<T> implements WidgetProperty<T> {
  const VariantedWidgetProperty({
    required this.normal,
    required this.filled,
    required this.tinted,
    required this.outlined,
    required this.plain,
    this.debugName,
  });

  final T normal;
  final T filled;
  final T tinted;
  final T outlined;
  final T plain;

  final String? debugName;

  @override
  T resolve(Set<WidgetState> states) => resolveWith(states);

  @override
  T resolveWith(
    Set<WidgetState> states, {
    WidgetTint? tint,
    WidgetVariant? variant,
    WidgetSize? size,
    Map<String, dynamic>? extra,
    ThemeData? theme,
  }) {
    if (variant == null) {
      throw ArgumentError(
        'variant is required for ${debugName ?? T.runtimeType} property.',
      );
    }
    return switch (variant.namedVariant) {
      NamedVariant.normal || NamedVariant.recessed => normal,
      NamedVariant.filled => filled,
      NamedVariant.tinted => tinted,
      NamedVariant.outlined => outlined,
      NamedVariant.plain => plain,
    };
  }
}

class SizedWidgetProperty<T> implements WidgetProperty<T> {
  const SizedWidgetProperty({
    required this.small,
    required this.medium,
    required this.large,
    this.debugName,
  });

  final T small;
  final T medium;
  final T large;

  final String? debugName;

  @override
  T resolve(Set<WidgetState> states) => resolveWith(states);

  @override
  T resolveWith(
    Set<WidgetState> states, {
    WidgetTint? tint,
    WidgetVariant? variant,
    WidgetSize? size,
    Map<String, dynamic>? extra,
    ThemeData? theme,
  }) {
    if (size == null) {
      throw ArgumentError(
        'size is required for ${debugName ?? T.runtimeType} property.',
      );
    }
    return switch (size.namedSize) {
      NamedSize.small => small,
      NamedSize.medium => medium,
      NamedSize.large => large,
    };
  }
}

class StatedWidgetProperty<T> implements WidgetProperty<T> {
  const StatedWidgetProperty({
    required this.normal,
    required this.hovered,
    required this.focused,
    required this.pressed,
    required this.selected,
    required this.disabled,
    this.debugName,
  });

  final T normal;
  final T? hovered;
  final T? focused;
  final T? pressed;
  final T? selected;
  final T? disabled;

  final String? debugName;

  @override
  T resolve(Set<WidgetState> states) => resolveWith(states);

  @override
  T resolveWith(
    Set<WidgetState> states, {
    WidgetTint? tint,
    WidgetVariant? variant,
    WidgetSize? size,
    Map<String, dynamic>? extra,
    ThemeData? theme,
  }) {
    if (disabled != null && states.contains(WidgetState.disabled)) {
      return disabled as T;
    }
    if (selected != null && states.contains(WidgetState.selected)) {
      return selected as T;
    }
    if (pressed != null && states.contains(WidgetState.pressed)) {
      return pressed as T;
    }
    if (focused != null && states.contains(WidgetState.focused)) {
      return focused as T;
    }
    if (hovered != null && states.contains(WidgetState.hovered)) {
      return hovered as T;
    }
    return normal;
  }
}
