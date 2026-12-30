/// Converts a canonical engine expression (`*`, `/`, `-`, `sqrt`) into the
/// symbols shown to the user (`×`, `÷`, `−`, `√`).
String prettyExpression(String expression) {
  return expression
      .replaceAll('*', '×')
      .replaceAll('/', '÷')
      .replaceAll('-', '−')
      .replaceAll('asin(', 'sin⁻¹(')
      .replaceAll('acos(', 'cos⁻¹(')
      .replaceAll('atan(', 'tan⁻¹(')
      .replaceAll('sqrt', '√');
}
