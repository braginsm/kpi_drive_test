enum PeriodKey {
  day('day'),
  week('week'),
  month('month'),
  quarter('quarter'),
  halfYear('half_year'),
  year('year');

  final String value;
  const PeriodKey(this.value);
}
