import 'package:material_ui/material_ui.dart';

abstract final class StyleGuide {
  static const primaryColor = Color(0xFF0867EF);
  static const brightBlueColor = Color(0xFF0A84FF);
  static const primaryContainerColor = Color(0xFFEAF3FF);
  static const backgroundColor = Color(0xFFF5F9FF);
  static const headerSkyColor = Color(0xFFD7EBFF);
  static const surfaceColor = Color(0xFFFFFFFF);
  static const textColor = Color(0xFF0B1F3B);
  static const brandColor = Color(0xFFE30613);
  static const successColor = Color(0xFF087A32);
  static const successContainerColor = Color(0xFFE8F8EE);
  static const errorColor = Color(0xFFE84040);
  static const errorContainerColor = Color(0xFFFFEEEE);
  static const borderColor = Color(0xFFC9D9ED);
  static const mutedTextColor = Color(0xFF425575);
  static const iconMutedColor = Color(0xFF8AA0B8);
  static const cardRadius = BorderRadius.all(Radius.circular(20));
  static const fieldRadius = BorderRadius.all(Radius.circular(14));
  static const carouselRadius = BorderRadius.all(Radius.circular(16));
  static const sectionSpacing = 24.0;
  static const cardPadding = EdgeInsets.all(16);
  static const primaryGradient = LinearGradient(
    colors: [brightBlueColor, Color(0xFF075BD8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const cardShadow = BoxShadow(
    color: Color(0x140B1F3B),
    blurRadius: 16,
    offset: Offset(0, 6),
  );
}
