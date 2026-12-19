final earliestBusinessDate = DateTime(2000, 1, 1);

DateTime clampToBusinessDate(DateTime value) {
  final date = DateTime(value.year, value.month, value.day);
  return date.isBefore(earliestBusinessDate) ? earliestBusinessDate : date;
}

DateTime get businessToday => clampToBusinessDate(DateTime.now());

DateTime businessDatePickerLastDate({Duration futureWindow = Duration.zero}) =>
    clampToBusinessDate(DateTime.now().add(futureWindow));
