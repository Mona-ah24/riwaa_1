String searchKey(String input) => input
    .replaceAll(
      RegExp(r'[\u0610-\u061a\u0640\u064b-\u065f\u0670\u06d6-\u06ed]'),
      '',
    )
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAllMapped(
      RegExp('[٠-٩۰-۹]'),
      (m) =>
          ((m[0]!.codeUnitAt(0) < 0x06f0
                  ? m[0]!.codeUnitAt(0) - 0x0660
                  : m[0]!.codeUnitAt(0) - 0x06f0))
              .toString(),
    )
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim()
    .toLowerCase();
