class Formatters {
  Formatters._();

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String currentBillingMonth() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  static int yearFromMonth(String billingMonth) {
    final parts = billingMonth.split('-');
    if (parts.length == 2) {
      return int.tryParse(parts[0]) ?? DateTime.now().year;
    }
    return DateTime.now().year;
  }

  static String shiftMonth(String billingMonth, int deltaMonths) {
    final parts = billingMonth.split('-');
    int year = DateTime.now().year;
    int month = DateTime.now().month;
    if (parts.length == 2) {
      year = int.tryParse(parts[0]) ?? year;
      month = int.tryParse(parts[1]) ?? month;
    }
    final shifted = DateTime(year, month + deltaMonths, 1);
    return '${shifted.year}-${shifted.month.toString().padLeft(2, '0')}';
  }

  static String formatBillingMonthLabel(String billingMonth) {
    final parts = billingMonth.split('-');
    if (parts.length != 2) return billingMonth;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    if (year == null || month == null || month < 1 || month > 12) {
      return billingMonth;
    }
    return '${_monthNames[month - 1]} $year';
  }

  static String shortMonthName(int month) {
    if (month < 1 || month > 12) return '';
    return _shortMonths[month - 1];
  }

  static double toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString().replaceAll(',', '')) ?? 0.0;
  }

  static int toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  static String formatMoney(dynamic amount, {String currency = 'LKR'}) {
    final val = toDouble(amount);
    final fixed = val.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final decPart = parts[1];

    final neg = intPart.startsWith('-');
    final digits = neg ? intPart.substring(1) : intPart;
    final buf = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final posFromRight = digits.length - i;
      if (i > 0 && posFromRight % 3 == 0) {
        buf.write(',');
      }
      buf.write(digits[i]);
    }
    return '$currency ${neg ? '-' : ''}${buf.toString()}.$decPart';
  }

  static String formatCompactNumber(dynamic amount) {
    final val = toDouble(amount);
    if (val >= 1000000) {
      return '${(val / 1000000).toStringAsFixed(1)}M';
    }
    if (val >= 1000) {
      final k = val / 1000;
      return k == k.roundToDouble()
          ? '${k.toInt()}k'
          : '${k.toStringAsFixed(1)}k';
    }
    return val.toInt().toString();
  }

  static String formatPaymentType(String? type) {
    switch (type) {
      case 'full_card':
        return 'Full Card';
      case 'half_card':
        return 'Half Card';
      case 'free_card':
        return 'Free Card';
      default:
        return type ?? 'Full Card';
    }
  }

  static String formatPaymentMethod(String? method) {
    switch (method) {
      case 'cash':
        return 'Cash';
      case 'bank_transfer':
        return 'Bank Transfer';
      case 'card':
        return 'Card';
      case 'online':
        return 'Online';
      case 'free_card':
        return 'Free Card';
      default:
        return method ?? 'Cash';
    }
  }

  static String formatShortDate(String? iso) {
    if (iso == null || iso.isEmpty) return '—';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    final local = dt.toLocal();
    return '${_shortMonths[local.month - 1]} ${local.day}, ${local.year}';
  }

  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'T';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }
}
