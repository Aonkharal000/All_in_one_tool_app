import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/password_model.dart';
import '../bloc/vault_bloc.dart';
import '../bloc/vault_event.dart';
import '../bloc/vault_state.dart';

class AddPasswordScreen extends StatefulWidget {
  const AddPasswordScreen({super.key});

  @override
  State<AddPasswordScreen> createState() => _AddPasswordScreenState();
}

class _AddPasswordScreenState extends State<AddPasswordScreen> {
  final _serviceController = TextEditingController();
  final _userController = TextEditingController();
  final _passController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _serviceController.dispose();
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VaultBloc, VaultState>(
      // Jab state change ho (Success ya Error)
      listener: (context, state) {
        if (state is VaultLoaded) {
          // Success: Screen band karo aur feedback do
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF0056A7),
              content: Text("Credentials saved securely!",
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.white)),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              margin: EdgeInsets.all(20.w),
              duration: const Duration(seconds: 2),
            ),
          );
        } else if (state is VaultError) {
          // Error: User ko wajah batao
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.redAccent,
              content: Text(state.message),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18.sp),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text("New Credentials",
              style: GoogleFonts.inter(color: Colors.black, fontWeight: FontWeight.w700, fontSize: 16.sp)),
          elevation: 0,
          backgroundColor: Colors.white,
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10.h),
              Text("Vault Security",
                  style: GoogleFonts.inter(fontSize: 26.sp, fontWeight: FontWeight.w800, color: const Color(0xFF1A1C1E))),
              SizedBox(height: 8.h),
              Text("Encrypted storage for your digital life.",
                  style: GoogleFonts.inter(fontSize: 13.sp, color: Colors.blueGrey[400])),

              SizedBox(height: 35.h),

              // Inputs
              _buildTextField("SERVICE NAME", "e.g. Netflix, Amazon", Icons.apps_rounded, _serviceController),
              SizedBox(height: 20.h),
              _buildTextField("USERNAME / EMAIL", "yourname@mail.com", Icons.alternate_email_rounded, _userController),
              SizedBox(height: 20.h),
              _buildTextField(
                "SECURE PASSWORD",
                "Minimum 8 characters",
                _isPasswordVisible ? Icons.visibility_off_outlined : Icons.lock_outline_rounded,
                _passController,
                isPassword: !_isPasswordVisible,
                onIconPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
              ),

              SizedBox(height: 30.h),
              _buildInfoCard(Icons.security_rounded, "Offline Encryption", "Passwords never leave your device."),

              SizedBox(height: 40.h),
              _buildSaveButton(),
              SizedBox(height: 30.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return BlocBuilder<VaultBloc, VaultState>(
      builder: (context, state) {
        bool isLoading = state is VaultLoading;
        return SizedBox(
          width: double.infinity,
          height: 58.h,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0056A7),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
            ),
            onPressed: isLoading ? null : () => _saveData(context),
            child: isLoading
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Lock in Vault", style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16.sp)),
                SizedBox(width: 10.w),
                Icon(Icons.lock_open_rounded, size: 18.sp),
              ],
            ),
          ),
        );
      },
    );
  }

  void _saveData(BuildContext context) {
    final service = _serviceController.text.trim();
    final user = _userController.text.trim();
    final pass = _passController.text.trim();

    // Validation: Agar fields khali hain toh agay mat barho
    if (service.isEmpty || pass.isEmpty) {
      HapticFeedback.vibrate(); // Error feedback
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Service and Password are required!"),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.orangeAccent,
        ),
      );
      return;
    }

    // Naya Model Instance
    final newPassword = PasswordModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(), // Database Primary Key
      serviceName: service,
      userName: user,
      password: pass,
      createdAt: DateTime.now(),
    );

    // Vibration for feedback
    HapticFeedback.mediumImpact();

    // BLoC Event add karo
    context.read<VaultBloc>().add(AddPassword(newPassword));
  }

  Widget _buildTextField(String label, String hint, IconData icon, TextEditingController controller, {bool isPassword = false, VoidCallback? onIconPressed}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 11.sp, fontWeight: FontWeight.w800, color: const Color(0xFF0056A7), letterSpacing: 0.5)),
        SizedBox(height: 10.h),
        TextField(
          controller: controller,
          obscureText: isPassword,
          style: GoogleFonts.inter(fontSize: 15.sp, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.inter(color: Colors.grey[400], fontSize: 14.sp),
            prefixIcon: Icon(icon, size: 18.sp, color: const Color(0xFF0056A7)),
            suffixIcon: onIconPressed != null
                ? IconButton(
                icon: Icon(isPassword ? Icons.visibility_rounded : Icons.visibility_off_rounded, size: 18.sp, color: Colors.grey),
                onPressed: onIconPressed)
                : null,
            filled: true,
            fillColor: const Color(0xFFF8FBFF),
            contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: Colors.blue.withOpacity(0.1))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: const BorderSide(color: Color(0xFF0056A7), width: 1.5)),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(IconData icon, String title, String sub) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
          color: const Color(0xFFF1F6FF),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Colors.blue.withOpacity(0.1))
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF0056A7), size: 24.sp),
          SizedBox(width: 15.w),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 14.sp, color: const Color(0xFF1A1C1E))),
              Text(sub, style: GoogleFonts.inter(fontSize: 12.sp, color: Colors.blueGrey[500])),
            ]),
          ),
        ],
      ),
    );
  }
}