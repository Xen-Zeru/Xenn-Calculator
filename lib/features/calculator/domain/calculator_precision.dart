const int kDefaultFractionDigits = 10;
const int kMinimumFractionDigits = 0;
const int kMaximumFractionDigits = 15;

/// Extra fractional digits carried through intermediate steps. The final
/// result is rounded once to the user's precision so that chained operations
/// and long constants (π, e) do not accumulate visible rounding error.
const int kGuardDigits = 5;

/// Significant digits kept when converting an IEEE-754 double into a
/// `Decimal`. A double holds 15–17 significant digits; keeping 15 removes
/// binary representation noise such as `0.49999999999999994`.
const int kDoubleSignificantDigits = 15;

/// Largest result size, in decimal digits, an exact power may produce before
/// it is reported as an overflow instead of being computed.
const int kMaximumResultDigits = 10000;

class CalculatorPrecision {
  const CalculatorPrecision({this.fractionDigits = kDefaultFractionDigits})
    : assert(
        fractionDigits >= kMinimumFractionDigits &&
            fractionDigits <= kMaximumFractionDigits,
      );

  final int fractionDigits;

  static const List<int> presets = [6, 8, 10, 12, 15];
}
