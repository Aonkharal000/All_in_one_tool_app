import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../bloc/password_bloc.dart';
import '../bloc/password_event.dart';
import '../bloc/password_state.dart';
import '../widgets/password_option_tile.dart';
import '../../data/models/password_model.dart';

class PasswordGeneratorScreen extends StatelessWidget {
  const PasswordGeneratorScreen({super.key});

  Color _getStrengthColor(String text) {
    String t = text.toLowerCase();
    if (t.contains("weak")) return Colors.redAccent;
    if (t.contains("medium")) return Colors.orangeAccent;
    if (t.contains("strong") || t.contains("secure")) return Colors.greenAccent.shade700;
    return Colors.blue.shade700;
  }

  @override
  Widget build(BuildContext context) {
    final List<String> themes = ["Random", "Animal", "Country", "Car", "Nature"];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        toolbarHeight: 45.h,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: const Color(0xFF1565C0), size: 20.sp),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Password Generator",
          style: GoogleFonts.inter(
              color: const Color(0xFF1565C0),
              fontWeight: FontWeight.bold,
              fontSize: 16.sp),
        ),
      ),
      body: BlocListener<PasswordBloc, PasswordState>(
        // Logic: Sirf tab listen karein jab password change ho aur wo initial text na ho
        listenWhen: (previous, current) =>
        previous.generatedPassword != current.generatedPassword &&
            current.generatedPassword != "Tap Generate Button",
        listener: (context, state) {
          // Purane Snackbar ko hata kar naya dikhayein taake overlap na ho
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Password Generated Successfully!",
                  style: GoogleFonts.inter(fontSize: 12.sp, fontWeight: FontWeight.w500)),
              backgroundColor: Colors.green.shade600,
              duration: const Duration(milliseconds: 800),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
            ),
          );
          HapticFeedback.mediumImpact(); // Thoda behtar vibration feedback
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 5.h),

                // 1. Output Card
                BlocBuilder<PasswordBloc, PasswordState>(
                  builder: (context, state) {
                    return Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20.r),
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("SECURE OUTPUT",
                              style: GoogleFonts.inter(
                                  fontSize: 10.sp,
                                  color: Colors.black45,
                                  fontWeight: FontWeight.w600)),
                          SizedBox(height: 6.h),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  state.generatedPassword,
                                  softWrap: true,
                                  maxLines: 2,
                                  style: GoogleFonts.jetBrainsMono(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF1565C0),
                                      letterSpacing: 0.5),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              GestureDetector(
                                onTap: () {
                                  Clipboard.setData(ClipboardData(text: state.generatedPassword));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text("Password copied")));
                                },
                                child: Container(
                                  padding: EdgeInsets.all(8.w),
                                  decoration: BoxDecoration(
                                      color: const Color(0xFFF3F8FF),
                                      borderRadius: BorderRadius.circular(10.r)),
                                  child: Icon(Icons.copy, color: Colors.blue.shade600, size: 18.sp),
                                ),
                              )
                            ],
                          ),
                          SizedBox(height: 10.h),
                          Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Strength", style: TextStyle(fontSize: 10.sp, color: Colors.grey)),
                                  Text(state.strengthText,
                                      style: GoogleFonts.inter(
                                          fontSize: 10.sp,
                                          color: _getStrengthColor(state.strengthText),
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                              SizedBox(height: 4.h),
                              LinearProgressIndicator(
                                value: state.strengthProgress,
                                backgroundColor: Colors.grey.shade100,
                                color: _getStrengthColor(state.strengthText),
                                minHeight: 5.h,
                                borderRadius: BorderRadius.circular(5.r),
                              ),
                            ],
                          )
                        ],
                      ),
                    );
                  },
                ),

                SizedBox(height: 12.h),

                // 2. Theme Selection
                Text(
                  "PASSWORD THEME",
                  style: GoogleFonts.inter(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade600,
                    letterSpacing: 1.1,
                  ),
                ),
                SizedBox(height: 6.h),
                BlocBuilder<PasswordBloc, PasswordState>(
                  builder: (context, state) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: themes.map((theme) {
                          bool isSelected = state.settings.selectedTheme == theme;
                          return Padding(
                            padding: EdgeInsets.only(right: 8.w),
                            child: ChoiceChip(
                              label: Text(theme, style: TextStyle(fontSize: 12.sp)),
                              selected: isSelected,
                              onSelected: (selected) {
                                // Sirf Settings update hongi
                                context.read<PasswordBloc>().add(
                                    PasswordSettingsChanged(
                                        state.settings.copyWith(selectedTheme: theme)
                                    )
                                );
                              },
                              selectedColor: const Color(0xFF1565C0),
                              backgroundColor: Colors.white,
                              labelStyle: GoogleFonts.inter(
                                color: isSelected ? Colors.white : const Color(0xFF1565C0),
                                fontWeight: FontWeight.w600,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20.r),
                                side: BorderSide(
                                  color: isSelected ? Colors.transparent : const Color(0xFFE3F2FD),
                                ),
                              ),
                              showCheckmark: false,
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),

                SizedBox(height: 12.h),

                // 3. Slider
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Password Length",
                        style: GoogleFonts.inter(
                            fontSize: 14.sp, fontWeight: FontWeight.bold)),
                    BlocBuilder<PasswordBloc, PasswordState>(
                      builder: (context, state) {
                        return Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
                          decoration: BoxDecoration(
                              color: const Color(0xFFE3F2FD),
                              borderRadius: BorderRadius.circular(10.r)),
                          child: Text("${state.settings.length}",
                              style: GoogleFonts.inter(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1565C0))),
                        );
                      },
                    ),
                  ],
                ),
                BlocBuilder<PasswordBloc, PasswordState>(
                  builder: (context, state) {
                    return Slider(
                      value: state.settings.length.toDouble(),
                      min: 8,
                      max: 32,
                      activeColor: const Color(0xFF1565C0),
                      onChanged: (value) {
                        context.read<PasswordBloc>().add(PasswordSettingsChanged(
                            state.settings.copyWith(length: value.toInt())));
                      },
                    );
                  },
                ),

                // 4. Switches
                BlocBuilder<PasswordBloc, PasswordState>(
                  builder: (context, state) {
                    return Column(
                      children: [
                        PasswordOptionTile(
                            icon: Icons.title,
                            title: "Uppercase",
                            value: state.settings.includeUppercase,
                            onChanged: (val) => context.read<PasswordBloc>().add(
                                PasswordSettingsChanged(state.settings.copyWith(includeUppercase: val)))),
                        PasswordOptionTile(
                            icon: Icons.text_fields,
                            title: "Lowercase",
                            value: state.settings.includeLowercase,
                            onChanged: (val) => context.read<PasswordBloc>().add(
                                PasswordSettingsChanged(state.settings.copyWith(includeLowercase: val)))),
                        PasswordOptionTile(
                            icon: Icons.numbers,
                            title: "Numbers",
                            value: state.settings.includeNumbers,
                            onChanged: (val) => context.read<PasswordBloc>().add(
                                PasswordSettingsChanged(state.settings.copyWith(includeNumbers: val)))),
                        PasswordOptionTile(
                            icon: Icons.alternate_email,
                            title: "Symbols",
                            value: state.settings.includeSymbols,
                            onChanged: (val) => context.read<PasswordBloc>().add(
                                PasswordSettingsChanged(state.settings.copyWith(includeSymbols: val)))),
                      ],
                    );
                  },
                ),

                SizedBox(height: 20.h),

                // 5. Generate Button
                BlocBuilder<PasswordBloc, PasswordState>(
                  builder: (context, state) {
                    return GestureDetector(
                      onTap: () => context.read<PasswordBloc>().add(GenerateNewPasswordRequested()),
                      child: Container(
                        height: 50.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D47A1),
                          borderRadius: BorderRadius.circular(15.r),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.blue.withOpacity(0.15),
                                blurRadius: 10,
                                offset: const Offset(0, 5))
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.refresh, color: Colors.white, size: 18),
                            SizedBox(width: 8.w),
                            Text("Generate Password",
                                style: GoogleFonts.inter(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                SizedBox(height: 12.h),
                Center(
                  child: Text(
                    "Locally generated. Never stored.",
                    style: GoogleFonts.inter(fontSize: 10.sp, color: Colors.grey),
                  ),
                ),
                SizedBox(height: 15.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}