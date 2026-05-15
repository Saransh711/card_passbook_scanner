bool isValidCard(String cardNumber) {
  final digits = cardNumber.replaceAll(RegExp(r'\D'), '');
  if (digits.length < 13 || digits.length > 19) {
    return false;
  }

  var sum = 0;
  var positionFromRight = 1;
  for (var i = digits.length - 1; i >= 0; i--) {
    final parsed = int.tryParse(digits[i]);
    if (parsed == null) {
      return false;
    }
    var value = parsed;
    if (positionFromRight.isEven) {
      value *= 2;
      if (value > 9) {
        value -= 9;
      }
    }
    sum += value;
    positionFromRight++;
  }
  return sum % 10 == 0;
}
