import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import 'message_draft_controller.dart';

class MessageDraftPages extends StatelessWidget {
  const MessageDraftPages({super.key, required this.controller});

  final MessageDraftController controller;

  @override
  Widget build(BuildContext context) {
    final labels = MaterialLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final current = controller.page;
        final count = controller.pageCount;
        if (count <= 1) return const SizedBox.shrink();
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: labels.previousPageTooltip,
              onPressed: current == 0
                  ? null
                  : () => controller.showPage(current - 1),
              icon: HugeIcon(
                icon: rtl
                    ? HugeIcons.strokeRoundedArrowRight01
                    : HugeIcons.strokeRoundedArrowLeft01,
                size: 18,
              ),
            ),
            Flexible(
              child: Text(
                '${current + 1} / $count',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
            IconButton(
              tooltip: labels.nextPageTooltip,
              onPressed: current + 1 == count
                  ? null
                  : () => controller.showPage(current + 1),
              icon: HugeIcon(
                icon: rtl
                    ? HugeIcons.strokeRoundedArrowLeft01
                    : HugeIcons.strokeRoundedArrowRight01,
                size: 18,
              ),
            ),
          ],
        );
      },
    );
  }
}
