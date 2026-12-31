import 'package:material_ui/material_ui.dart';

extension AppTypographyContext on BuildContext {
  AppTypography get appTypography => AppTypography._(this);
}

/// Resolves semantic roles from the active, localized Flutter theme.
/// Flutter applies the platform's text scaler when it lays out the text.
final class AppTypography {
  AppTypography._(BuildContext context)
    : _theme = Theme.of(context),
      _isArabic = Localizations.localeOf(context).languageCode == 'ar';

  final ThemeData _theme;
  final bool _isArabic;

  TextStyle get pageTitle => _theme.textTheme.headlineLarge!.copyWith(
    fontWeight: FontWeight.w800,
    height: _isArabic ? 1.3 : 1.14,
    color: _theme.colorScheme.onSurface,
  );

  TextStyle get supportingBody => _theme.textTheme.bodyLarge!.copyWith(
    height: _isArabic ? 1.6 : 1.45,
    color: _theme.colorScheme.onSurfaceVariant,
  );

  TextStyle get buttonLabel => _theme.textTheme.labelLarge!.copyWith(
    fontWeight: FontWeight.w700,
    height: _isArabic ? 1.35 : 1.2,
  );

  TextStyle get toolbarActionLabel => _theme.textTheme.labelLarge!;

  TextStyle get summaryLabel => _theme.textTheme.labelLarge!;

  TextStyle get summaryValue => _theme.textTheme.headlineSmall!;

  TextStyle get summaryDetail => _theme.textTheme.bodySmall!.copyWith(
    color: _theme.colorScheme.onSurfaceVariant,
  );

  TextStyle get wheelValue => _theme.textTheme.titleMedium!;

  TextStyle get catalogSectionTitle => _theme.textTheme.titleMedium!.copyWith(
    color: _theme.colorScheme.primary,
    fontWeight: FontWeight.w700,
  );

  TextStyle get catalogCardTitle =>
      _theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700);

  TextStyle get catalogCardLabel => _theme.textTheme.labelMedium!;

  TextStyle get navigationLabel => _theme.textTheme.labelMedium!.copyWith(
    fontWeight: FontWeight.w600,
    height: _isArabic ? 1.25 : 1.15,
  );

  TextStyle get appBarTitle => _theme.textTheme.titleLarge!.copyWith(
    color: _theme.colorScheme.onSurface,
    fontWeight: FontWeight.w700,
  );

  TextStyle get routeHeaderTitle =>
      _theme.textTheme.titleLarge!.copyWith(fontWeight: FontWeight.w700);

  TextStyle get routineSectionTitle =>
      _theme.textTheme.headlineSmall!.copyWith(fontWeight: FontWeight.w800);

  TextStyle get routineCardTitle =>
      _theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold);

  TextStyle get weightPickerValue => _theme.textTheme.headlineMedium!.copyWith(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  TextStyle get weightPickerUnit => _theme.textTheme.titleMedium!.copyWith(
    fontSize: 18,
    color: _theme.colorScheme.primary,
  );
}
