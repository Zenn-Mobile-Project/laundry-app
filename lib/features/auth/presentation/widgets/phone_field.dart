import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';

/// Egyptian phone field as in the mockups: flag +20 prefix, digits only.
/// Returns the national number (10-11 digits, optional leading 20 stripped)
/// or null when invalid.
String? validateEgyptianPhone(String raw) {
  var digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('20') && digits.length == 12) {
    digits = digits.substring(2);
  } else if (digits.startsWith('0')) {
    digits = digits.substring(1); // strip trunk zero: 0100... -> 100...
  }
  if (digits.length != 10 || !digits.startsWith('1')) return null;
  return digits;
}

class PhoneField extends StatelessWidget {
  const PhoneField({
    super.key,
    required this.controller,
    this.errorText,
    this.onChanged,
  });

  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 56,
          decoration: BoxDecoration(
            border: Border.all(color: hasError ? Colors.red : Colors.grey.shade300),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const SizedBox(width: 12),
              ClipOval(
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: Column(
                    children: [
                      Expanded(child: Container(color: const Color(0xFFCE1126))),
                      Expanded(child: Container(color: Colors.white)),
                      Expanded(child: Container(color: const Color(0xFF111111))),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Text('+20', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
              const Icon(Icons.arrow_drop_down, color: AppColors.textGrey),
              Container(width: 1, height: 30, color: Colors.grey.shade300),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(11),
                  ],
                  onChanged: onChanged,
                  decoration: const InputDecoration(
                    hintText: 'Phone Number',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Text(errorText!, style: const TextStyle(color: Colors.red, fontSize: 12.5)),
        ],
      ],
    );
  }
}
