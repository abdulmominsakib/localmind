import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_localizations.dart';

/// Steps and image size for a Stable Diffusion server on the Add Server form.
class StableDiffusionOptionsFields extends StatelessWidget {
  const StableDiffusionOptionsFields({
    super.key,
    required this.stepsController,
    required this.widthController,
    required this.heightController,
  });

  final TextEditingController stepsController;
  final TextEditingController widthController;
  final TextEditingController heightController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ExpansionTile(
      key: const ValueKey('stable_diffusion_options'),
      title: Text(l10n.stable_diffusion_options),
      subtitle: Text(l10n.stable_diffusion_options_hint),
      childrenPadding: const EdgeInsets.only(bottom: 12),
      children: [
        Row(
          children: [
            Expanded(
              child: _NumberField(
                fieldKey: const ValueKey('stable_diffusion_steps'),
                controller: stepsController,
                label: l10n.stable_diffusion_steps,
                hint: '25',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _NumberField(
                fieldKey: const ValueKey('stable_diffusion_width'),
                controller: widthController,
                label: l10n.stable_diffusion_width,
                hint: '512',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _NumberField(
                fieldKey: const ValueKey('stable_diffusion_height'),
                controller: heightController,
                label: l10n.stable_diffusion_height,
                hint: '512',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.fieldKey,
    required this.controller,
    required this.label,
    required this.hint,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String label;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: fieldKey,
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(4),
      ],
      decoration: InputDecoration(labelText: label, hintText: hint),
    );
  }
}
