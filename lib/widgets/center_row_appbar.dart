import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CenterTitleRow extends StatelessWidget {
  final void Function() switchBack;
  final String title;
  final TextStyle? style;

  const CenterTitleRow(
      {super.key, required this.switchBack, required this.title, this.style});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: switchBack,
          ),
        ),
        Expanded(
          flex: 10,
          child: Center(
            child: Text(
              title,
              style: style ?? Theme.of(context)
                      .textTheme
                      .displayMedium
                      ?.copyWith(color: Theme.of(context).colorScheme.primary),
            ),
          ),
        ),
        Expanded(
          flex: 1,
          child: SizedBox.shrink(),
        ),
      ],
    );
  }
}
