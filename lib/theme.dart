import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const Color warnaUtama = Color(0xFF153354);
const Color warnaJudul = Color(0xFF153354);
const Color warnaBorder = Color(0xFF5F6B7A);
const Color warnaLatar = Color(0xFFF4F7FB);

TextStyle teks({
  double size = 12,
  FontWeight weight = FontWeight.w400,
  Color color = warnaJudul,
  double? height,
}) {
  return GoogleFonts.poppins(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
  );
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: warnaUtama,
      primary: warnaUtama,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: warnaLatar,
  );
  return base.copyWith(
    textTheme: GoogleFonts.poppinsTextTheme(base.textTheme)
        .apply(bodyColor: warnaJudul, displayColor: warnaJudul),
  );
}
