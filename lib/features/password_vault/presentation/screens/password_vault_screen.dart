import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/password_model.dart';
import '../bloc/vault_bloc.dart';
import '../bloc/vault_event.dart';
import '../bloc/vault_state.dart';
import 'add_password_screen.dart';

class PasswordVaultScreen extends StatelessWidget {
  const PasswordVaultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(6.r),
              decoration: BoxDecoration(
                color: const Color(0xFF0056A7).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(Icons.shield_outlined,
                  color: const Color(0xFF0056A7), size: 20.sp),
            ),
            SizedBox(width: 10.w),
            Text(
              "Password Vault",
              style: GoogleFonts.inter(
                color: const Color(0xFF0056A7),
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
              ),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10.h),
            _buildVaultHeader(),
            SizedBox(height: 15.h),
            Expanded(
              child: BlocBuilder<VaultBloc, VaultState>(
                builder: (context, state) {
                  if (state is VaultLoading) {
                    return const Center(
                        child: CircularProgressIndicator(color: Color(0xFF0056A7)));
                  }

                  if (state is VaultLoaded) {
                    if (state.passwords.isEmpty) {
                      return _buildEmptyState();
                    }

                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: state.passwords.length,
                      padding: EdgeInsets.only(bottom: 80.h),
                      itemBuilder: (context, index) {
                        final item = state.passwords[index];
                        return _PasswordCard(
                          key: ValueKey(item.id),
                          passwordModel: item,
                          onDelete: () => _handleDelete(context, item),
                        );
                      },
                    );
                  }

                  if (state is VaultError) {
                    return Center(
                        child: Text(state.message,
                            style: const TextStyle(color: Colors.red)));
                  }

                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0056A7),
        elevation: 4,
        onPressed: () => _goToAddScreen(context),
        label: Text("Add New",
            style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
        icon: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // --- STRICT 5-SECOND AUTO-DISMISS LOGIC ---
  void _handleDelete(BuildContext context, PasswordModel item) {
    final vaultBloc = context.read<VaultBloc>();
    final messenger = ScaffoldMessenger.of(context);

    // 1. UI se item foran hatao
    vaultBloc.add(DeletePassword(item.id));

    // 2. Pehle se mujood saari line (queue) saaf karo
    messenger.clearSnackBars();

    // 3. SnackBar dikhao
    final snackBar = SnackBar(
      content: Text("Removed ${item.serviceName}"),
      backgroundColor: const Color(0xFF1E293B),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      margin: EdgeInsets.all(15.w),
      duration: const Duration(seconds: 5), // System timer

    );

    messenger.showSnackBar(snackBar);

    // --- FORCE DISMISS LOGIC (Backup Plan) ---
    // Agar 5 second baad bhi SnackBar dheet ban kar khara raha,
    // toh ye Future usay dhakka de kar band kar dega.
    Future.delayed(const Duration(seconds: 5), () {
      if (context.mounted) {
        messenger.hideCurrentSnackBar();
      }
    });
  }

  Widget _buildVaultHeader() {
    return BlocBuilder<VaultBloc, VaultState>(
      builder: (context, state) {
        int count = (state is VaultLoaded) ? state.passwords.length : 0;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Secured Assets",
              style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).textTheme.bodyLarge?.color),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: const Color(0xFF0056A7).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                "$count Entries",
                style: GoogleFonts.inter(
                    fontSize: 11.sp,
                    color: const Color(0xFF0056A7),
                    fontWeight: FontWeight.w900),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shield_moon_outlined, size: 70.sp, color: Colors.blueGrey[50]),
          SizedBox(height: 16.h),
          Text("Vault is Empty",
              style: GoogleFonts.inter(color: Colors.blueGrey[200], fontSize: 16.sp, fontWeight: FontWeight.w600)),
          SizedBox(height: 4.h),
          Text("No passwords stored yet.",
              style: GoogleFonts.inter(color: Colors.blueGrey[100], fontSize: 12.sp)),
        ],
      ),
    );
  }

  void _goToAddScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<VaultBloc>(),
          child: const AddPasswordScreen(),
        ),
      ),
    );
  }
}

class _PasswordCard extends StatefulWidget {
  final PasswordModel passwordModel;
  final VoidCallback onDelete;

  const _PasswordCard({super.key, required this.passwordModel, required this.onDelete});

  @override
  State<_PasswordCard> createState() => _PasswordCardState();
}

class _PasswordCardState extends State<_PasswordCard> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    final data = widget.passwordModel;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF0056A7).withOpacity(isDark ? 0.0 : 0.03),
              blurRadius: 15, offset: const Offset(0, 5))
        ],
        border: Border.all(color: const Color(0xFF0056A7).withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _buildIcon(data.serviceName),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(data.serviceName,
                        style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 14.sp)),
                    Text(data.userName.isEmpty ? "No Username" : data.userName,
                        style: GoogleFonts.inter(color: Colors.blueGrey[400], fontSize: 11.sp)),
                  ],
                ),
              ),
              IconButton(
                onPressed: widget.onDelete,
                icon: Icon(Icons.delete_outline_rounded, color: Colors.red[300], size: 18.sp),
              )
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: Divider(height: 1, color: Colors.blueGrey.withOpacity(0.1)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: _obscurePassword
                    ? Text("••••••••",
                    style: TextStyle(letterSpacing: 4.w, color: Colors.blueGrey[100], fontSize: 12.sp))
                    : Text(data.password,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.firaCode(fontSize: 13.sp, color: const Color(0xFF0056A7), fontWeight: FontWeight.w600)),
              ),
              Row(
                children: [
                  _buildActionIcon(
                    icon: _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    onTap: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  SizedBox(width: 8.w),
                  _buildActionIcon(
                    icon: Icons.copy_all_rounded,
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: data.password));
                      HapticFeedback.lightImpact();
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("${data.serviceName} copied!"),
                            duration: const Duration(seconds: 1),
                            behavior: SnackBarBehavior.floating,
                            width: 160.w,
                          )
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionIcon({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: EdgeInsets.all(6.r),
        decoration: BoxDecoration(
            color: const Color(0xFF0056A7).withOpacity(0.05),
            borderRadius: BorderRadius.circular(8.r)),
        child: Icon(icon, size: 16.sp, color: const Color(0xFF0056A7)),
      ),
    );
  }

  Widget _buildIcon(String name) {
    String n = name.toLowerCase();
    IconData iconData = Icons.security_rounded;
    Color color = const Color(0xFF0056A7);

    if (n.contains("google")) { iconData = Icons.g_mobiledata; color = Colors.red; }
    else if (n.contains("facebook")) { iconData = Icons.facebook; color = const Color(0xFF1877F2); }
    else if (n.contains("netflix")) { iconData = Icons.movie_filter_rounded; color = const Color(0xFFE50914); }
    else if (n.contains("apple")) { iconData = Icons.apple; color = Colors.grey; }

    return Container(
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(12.r)),
      child: Icon(iconData, color: color, size: 22.sp),
    );
  }
}