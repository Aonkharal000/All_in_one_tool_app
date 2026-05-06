import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// --- AD MANAGER & DI ---
import '../../../../ad_manager.dart';
import '../../../../injection_container.dart';

// --- THEME ---
import '../../../theme/presentation/bloc/theme_bloc.dart';
import '../../../theme/presentation/bloc/theme_event.dart';

// --- TOOLS IMPORTS ---
import '../../../bmi calculator/presentation/bloc/bmi_bloc.dart';
import '../../../bmi calculator/presentation/screens/bmi_screen.dart';
import '../../../calculator/presentation/bloc/calculator_bloc.dart';
import '../../../calculator/presentation/screens/calculator_screen.dart';
import '../../../compass/presentation/bloc/compass_bloc.dart';
import '../../../compass/presentation/bloc/compass_event.dart';
import '../../../compass/presentation/screens/compass_screen.dart';
import '../../../password generation/presentation/bloc/password_bloc.dart';
import '../../../password generation/presentation/screens/password_generator_screen.dart';
import '../../../currency/presentation/bloc/currency_bloc.dart';
import '../../../currency/presentation/screens/currency_screen.dart';
import '../../../qr scanner/presentation/bloc/qr_bloc.dart';
import '../../../qr scanner/presentation/screens/qr_scanner_screen.dart';
import '../../../qr generator/presentation/bloc/qr_bloc.dart' as gen; // Alias for naming conflict
import '../../../qr generator/presentation/screens/qr_generator_screen.dart';
import '../../../timer/presentation/bloc/timer_bloc.dart';
import '../../../timer/presentation/screens/timer_screen.dart';
import '../../../flashlight/presentation/bloc/flashlight_bloc.dart';
import '../../../flashlight/presentation/screens/flashlight_screen.dart';
import '../../../notes/presentation/bloc/notes_bloc.dart';
import '../../../notes/presentation/bloc/notes_event.dart';
import '../../../notes/presentation/screens/notes_screen.dart';
import '../../../password_vault/presentation/bloc/vault_bloc.dart';
import '../../../password_vault/presentation/bloc/vault_event.dart';
import '../../../password_vault/presentation/screens/password_vault_screen.dart';
import '../../../unit converter/presentation/bloc/unit_bloc.dart';
import '../../../unit converter/presentation/scrreens/unit_converter_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final String appName = "All-in-One Tools";
  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;
  final String bannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';

  final List<Map<String, dynamic>> allTools = [
    {'name': 'Calculator', 'desc': 'Precision math interface.', 'icon': Icons.calculate_outlined, 'color': const Color(0xFFE3F2FD)},
    {'name': 'Currency', 'desc': 'Live rates for 150+ currencies.', 'icon': Icons.currency_exchange_outlined, 'color': const Color(0xFFE8F5E9)},
    {'name': 'Save Passwords', 'desc': 'Securely store credentials.', 'icon': Icons.lock_outline_rounded, 'color': const Color(0xFFE3F2FD)},
    {'name': 'Unit Converter', 'desc': 'Convert length, weight, volume.', 'icon': Icons.swap_horiz_outlined, 'color': const Color(0xFFE8EAF6)},
    {'name': 'Passwords Gen', 'desc': 'Generate secure strings.', 'icon': Icons.password_outlined, 'color': const Color(0xFFF1F8E9)},
    {'name': 'QR Scanner', 'desc': 'Instant recognition & history.', 'icon': Icons.qr_code_scanner_outlined, 'color': const Color(0xFFF3E5F5)},
    {'name': 'Timer', 'desc': 'Focus intervals & stopwatch.', 'icon': Icons.timer_outlined, 'color': const Color(0xFFECEFF1)},
    {'name': 'QR Generator', 'desc': 'Create custom QR codes.', 'icon': Icons.qr_code_2_rounded, 'color': const Color(0xFFF3E5F5)},
    {'name': 'Compass', 'desc': 'Navigate and find north.', 'icon': Icons.explore_outlined, 'color': const Color(0xFFE3F2FD)},
    {'name': 'Flashlight', 'desc': 'Strobe modes & brightness.', 'icon': Icons.flashlight_on_outlined, 'color': const Color(0xFFFFF3E0)},
    {'name': 'Notes', 'desc': 'Elegant quick thoughts.', 'icon': Icons.notes_outlined, 'color': const Color(0xFFFFFDE7)},
    {'name': 'BMI Calc', 'desc': 'Health metrics simplified.', 'icon': Icons.monitor_weight_outlined, 'color': const Color(0xFFE1F5FE)},
  ];

  List<Map<String, dynamic>> filteredTools = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    filteredTools = allTools;
    _loadBannerAd();
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: bannerAdUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) => setState(() => _isBannerLoaded = true),
        onAdFailedToLoad: (ad, err) {
          debugPrint('BannerAd failed to load: $err');
          ad.dispose();
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _filterTools(String query) {
    setState(() {
      filteredTools = allTools
          .where((tool) => tool['name'].toString().toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F1012) : const Color(0xFFF3F7FA),
      bottomNavigationBar: _isBannerLoaded && _bannerAd != null
          ? SizedBox(
        height: _bannerAd!.size.height.toDouble(),
        child: AdWidget(ad: _bannerAd!),
      )
          : null,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            children: [
              SizedBox(height: 15.h),
              _buildHeader(context, isDark),
              SizedBox(height: 20.h),
              _buildSearchBar(isDark),
              SizedBox(height: 20.h),
              Expanded(
                child: filteredTools.isEmpty
                    ? Center(child: Text("No tools found!", style: GoogleFonts.inter(color: Colors.grey)))
                    : GridView.builder(
                  physics: const BouncingScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16.w,
                    mainAxisSpacing: 16.h,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: filteredTools.length,
                  itemBuilder: (context, index) {
                    final tool = filteredTools[index];
                    return ToolCard(
                      name: tool['name'],
                      desc: tool['desc'],
                      icon: tool['icon'],
                      color: tool['color'],
                      isDark: isDark,
                      onTap: () => _handleNavigation(context, tool['name']),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.r),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF1565C0), Color(0xFF1E88E5)]),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(Icons.auto_awesome_mosaic_rounded, color: Colors.white, size: 20.sp),
            ),
            SizedBox(width: 12.w),
            Text(appName,
                style: GoogleFonts.inter(
                    fontSize: 20.sp, fontWeight: FontWeight.w900, color: isDark ? Colors.white : const Color(0xFF1565C0))),
          ],
        ),
        IconButton(
          onPressed: () {
            HapticFeedback.lightImpact();
            context.read<ThemeBloc>().add(ToggleThemeEvent());
          },
          icon: BlocBuilder<ThemeBloc, ThemeMode>(
            builder: (context, mode) => Icon(
              mode == ThemeMode.dark ? Icons.nights_stay_rounded : Icons.wb_sunny_rounded,
              color: mode == ThemeMode.dark ? Colors.amber : Colors.orangeAccent,
              size: 24.sp,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Container(
      height: 48.h,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(15.r),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _filterTools,
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.search_rounded, color: const Color(0xFF1565C0), size: 20.sp),
          hintText: "Search tool...",
          hintStyle: GoogleFonts.inter(color: Colors.grey, fontSize: 14.sp),
          border: InputBorder.none,
        ),
      ),
    );
  }

  void _handleNavigation(BuildContext context, String toolName) {
    // 1. Show Interstitial Ad (with safety)
    try {
      AdManager.showInterstitialAd();
    } catch (e) {
      debugPrint("Ad error: $e");
    }

    HapticFeedback.mediumImpact();

    Widget? nextScreen;

    // Helper to get Bloc safely from GetIt
    T getSafeBloc<T extends BlocBase<Object?>>() {
      if (sl.isRegistered<T>()) {
        return sl<T>();
      } else {
        throw Exception("Bloc $T is not registered in injection_container.dart");
      }
    }

    try {
      switch (toolName) {
        case 'Calculator':
          nextScreen = BlocProvider(create: (_) => getSafeBloc<CalculatorBloc>(), child: const CalculatorScreen());
          break;
        case 'Currency':
          nextScreen = BlocProvider(create: (_) => getSafeBloc<CurrencyBloc>(), child: const CurrencyScreen());
          break;
        case 'Unit Converter':
          nextScreen = BlocProvider(create: (_) => getSafeBloc<UnitBloc>(), child: const UnitConverterScreen());
          break;
        case 'Passwords Gen':
          nextScreen = BlocProvider(create: (_) => getSafeBloc<PasswordBloc>(), child: const PasswordGeneratorScreen());
          break;
        case 'QR Scanner':
          nextScreen = BlocProvider(create: (_) => getSafeBloc<QrBloc>(), child: const QrScannerScreen());
          break;
        case 'QR Generator':
          nextScreen = BlocProvider(create: (_) => getSafeBloc<gen.QRBloc>(), child: const QRGeneratorScreen());
          break;
        case 'Timer':
          nextScreen = BlocProvider(create: (_) => getSafeBloc<TimerBloc>(), child: const TimerScreen());
          break;
        case 'Compass':
          nextScreen = BlocProvider(create: (_) => getSafeBloc<CompassBloc>()..add(StartListeningCompass()), child: const CompassScreen());
          break;
        case 'Flashlight':
          nextScreen = BlocProvider(create: (_) => getSafeBloc<FlashlightBloc>(), child: const FlashlightScreen());
          break;
        case 'Notes':
          nextScreen = BlocProvider(create: (_) => getSafeBloc<NotesBloc>()..add(FetchNotes()), child: const NotesScreen());
          break;
        case 'BMI Calc':
          nextScreen = BlocProvider(create: (_) => getSafeBloc<BMIBloc>(), child: const BMIScreen());
          break;
        case 'Save Passwords':
          nextScreen = BlocProvider(create: (_) => getSafeBloc<VaultBloc>()..add(LoadVault()), child: const PasswordVaultScreen());
          break;
      }

      if (nextScreen != null) {
        Navigator.push(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 300),
            pageBuilder: (context, animation, secondaryAnimation) => nextScreen!,
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(begin: const Offset(0.05, 0), end: Offset.zero).animate(animation),
                  child: child,
                ),
              );
            },
          ),
        );
      }
    } catch (e) {
      debugPrint("Navigation Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: Module $toolName not ready."), backgroundColor: Colors.redAccent),
      );
    }
  }
}

class ToolCard extends StatelessWidget {
  final String name, desc;
  final IconData icon;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const ToolCard({super.key, required this.name, required this.desc, required this.icon, required this.color, required this.onTap, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24.r),
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E22) : Colors.white,
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
          border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                color: color.withOpacity(isDark ? 0.15 : 0.4),
                borderRadius: BorderRadius.circular(15.r),
              ),
              child: Icon(icon, color: const Color(0xFF1565C0), size: 24.sp),
            ),
            const Spacer(),
            Text(name, style: GoogleFonts.inter(fontSize: 15.sp, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
            SizedBox(height: 4.h),
            Text(desc, maxLines: 2, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(fontSize: 11.sp, color: Colors.grey, height: 1.2)),
          ],
        ),
      ),
    );
  }
}