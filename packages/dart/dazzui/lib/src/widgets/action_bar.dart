import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

/// Where an [ActionBar]'s controls sit.
enum ActionBarAlign { start, end, between }

/// A row of controls.
///
/// The space between actions stays constant across control sizes.
class ActionBar extends StatelessWidget {
  const ActionBar({
    super.key,
    this.align = ActionBarAlign.start,
    required this.children,
  });

  final ActionBarAlign align;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: switch (align) {
        ActionBarAlign.start => MainAxisAlignment.start,
        ActionBarAlign.end => MainAxisAlignment.end,
        ActionBarAlign.between => MainAxisAlignment.spaceBetween,
      },
      mainAxisSize: align == ActionBarAlign.start
          ? MainAxisSize.min
          : MainAxisSize.max,
      spacing: align == ActionBarAlign.between
          ? 0
          : context.vars.spacing15,
      children: children,
    );
  }
}
