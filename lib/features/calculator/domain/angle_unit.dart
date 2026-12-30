enum AngleUnit { degrees, radians }

extension AngleUnitLabel on AngleUnit {
  String get label => switch (this) {
    AngleUnit.degrees => 'DEG',
    AngleUnit.radians => 'RAD',
  };
}
