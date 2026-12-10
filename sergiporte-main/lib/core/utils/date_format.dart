/// Dates and times in Brazilian Portuguese, without an extra package.
abstract final class DateFormatBr {
  static const List<String> _months = <String>[
    'janeiro',
    'fevereiro',
    'março',
    'abril',
    'maio',
    'junho',
    'julho',
    'agosto',
    'setembro',
    'outubro',
    'novembro',
    'dezembro',
  ];

  /// "9 de dezembro de 2026".
  static String long(DateTime date) => '${date.day} de ${_months[date.month - 1]} de ${date.year}';

  /// "09/12/2026".
  static String short(DateTime date) => '${_two(date.day)}/${_two(date.month)}/${date.year}';

  /// "14:05".
  static String time(DateTime date) => '${_two(date.hour)}:${_two(date.minute)}';

  /// "dezembro de 2026", used to group the diary by month.
  static String monthYear(DateTime date) => '${_months[date.month - 1]} de ${date.year}';

  static String _two(int value) => value.toString().padLeft(2, '0');
}
