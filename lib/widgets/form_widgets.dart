import 'package:flutter/material.dart';

import '../theme.dart';

class KolomInput extends StatefulWidget {
  final String label;
  final String hint;
  final IconData ikon;
  final bool password;
  final TextEditingController controller;
  final TextInputType tipe;
  final void Function(String)? onSubmitted;

  const KolomInput({
    super.key,
    required this.label,
    required this.hint,
    required this.ikon,
    required this.controller,
    this.password = false,
    this.tipe = TextInputType.text,
    this.onSubmitted,
  });

  @override
  State<KolomInput> createState() => _KolomInputState();
}

class _KolomInputState extends State<KolomInput> {
  bool sembunyi = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: teks(size: 12, weight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextField(
          controller: widget.controller,
          keyboardType: widget.tipe,
          obscureText: widget.password && sembunyi,
          onSubmitted: widget.onSubmitted,
          style: teks(size: 12),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: teks(size: 11.5, color: Colors.grey.shade600),
            filled: true,
            fillColor: Colors.white,
            prefixIcon: Icon(widget.ikon, size: 20, color: warnaUtama),
            suffixIcon: widget.password
                ? IconButton(
                    icon: Icon(
                      sembunyi
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                      color: warnaUtama,
                    ),
                    onPressed: () => setState(() => sembunyi = !sembunyi),
                  )
                : null,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: warnaBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: warnaUtama, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

// Gaya teks tombol. Ditaruh di luar kelas karena parameter `teks` di
// TombolUtama memakai nama yang sama dengan fungsi teks() dari theme.dart.
final TextStyle _gayaTombol = teks(
  size: 14,
  weight: FontWeight.w500,
  color: Colors.white,
);

// Tombol navy lebar penuh. onPressed null = nonaktif.
class TombolUtama extends StatelessWidget {
  final String teks;
  final VoidCallback? onPressed;

  const TombolUtama({super.key, required this.teks, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: warnaUtama,
          disabledBackgroundColor: warnaUtama.withValues(alpha: 0.6),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(teks, style: _gayaTombol),
      ),
    );
  }
}
