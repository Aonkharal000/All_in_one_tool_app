import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/currency_card.dart';
import '../bloc/currency_bloc.dart';
import '../bloc/currency_event.dart';
import '../bloc/currency_state.dart';
import '../../domain/entities/currency_entity.dart';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  late TextEditingController _amountController;
  final FocusNode _amountFocusNode = FocusNode();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _amountFocusNode.canRequestFocus = false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CurrencyBloc>().add(const FetchLiveRates());
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _amountFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CurrencyBloc, CurrencyState>(
      listener: (context, state) {
        if (_amountController.text != state.amount) {
          _amountController.value = TextEditingValue(
            text: state.amount,
            selection: TextSelection.collapsed(offset: state.amount.length),
          );
        }

        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        return GestureDetector(
          onTap: () => setState(() => _isEditing = false),
          child: Scaffold(
            backgroundColor: const Color(0xFFF8FBFF),
            appBar: _buildAppBar(),
            body: state.isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF1565C0)))
                : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    child: Column(
                      children: [
                        CurrencyCard(
                          label: "From",
                          currencyCode: state.fromCurrency,
                          currencyName: _getName(state.fromCurrency, state.currencies),
                          flag: state.fromFlag,
                          controller: _amountController,
                          focusNode: _amountFocusNode,
                          showCursor: _isEditing,
                          onCurrencyTap: () => _showCurrencyPicker(context, true, state.fromCurrency, state.currencies),
                          onAmountTap: () => setState(() => _isEditing = true),
                        ),

                        _buildSwapIcon(),

                        CurrencyCard(
                          label: "To",
                          currencyCode: state.toCurrency,
                          currencyName: _getName(state.toCurrency, state.currencies),
                          flag: state.toFlag,
                          controller: TextEditingController(text: state.convertedAmount),
                          focusNode: FocusNode(),
                          showCursor: false,
                          onCurrencyTap: () => _showCurrencyPicker(context, false, state.toCurrency, state.currencies),
                          onAmountTap: () {},
                        ),

                        SizedBox(height: 12.h),

                        _buildExchangeRateInfo(state),
                        if (_isEditing) SizedBox(height: 10.h),
                      ],
                    ),
                  ),
                ),
                _buildKeypad(),
              ],
            ),
          ),
        );
      },
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      toolbarHeight: 45.h,
      title: Text("Currency Converter",
          style: GoogleFonts.inter(
              fontWeight: FontWeight.w800,
              color: const Color(0xFF1565C0),
              fontSize: 15.sp)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 16),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.refresh_rounded, color: const Color(0xFF1565C0), size: 20.sp),
          onPressed: () => context.read<CurrencyBloc>().add(const FetchLiveRates()),
        )
      ],
    );
  }

  Widget _buildSwapIcon() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: InkWell(
        onTap: () {
          HapticFeedback.mediumImpact();
          context.read<CurrencyBloc>().add(const CurrenciesSwapped());
        },
        child: Container(
          padding: EdgeInsets.all(6.r),
          decoration: const BoxDecoration(color: Color(0xFF1565C0), shape: BoxShape.circle),
          child: Icon(Icons.swap_vert_rounded, color: Colors.white, size: 18.sp),
        ),
      ),
    );
  }

  Widget _buildExchangeRateInfo(CurrencyState state) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD).withOpacity(0.5),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.insights_rounded, size: 14.sp, color: const Color(0xFF1565C0)),
          SizedBox(width: 8.w),
          Text(
            "1 ${state.fromCurrency} = ${state.exchangeRate.toStringAsFixed(4)} ${state.toCurrency}",
            style: GoogleFonts.inter(
                fontWeight: FontWeight.w700,
                fontSize: 12.sp,
                color: const Color(0xFF1565C0)),
          ),
        ],
      ),
    );
  }

  // --- UPDATED KEYPAD (Bara Dialer) ---
  Widget _buildKeypad() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      // Height barha di gayi hai (280 se 340)
      height: _isEditing ? 340.h : 85.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.r)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -3))
        ],
      ),
      child: Column(
        children: [
          if (_isEditing) ...[
            SizedBox(height: 10.h),
            Container(width: 40.w, height: 4.h, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10))),
            Expanded(
              child: GridView.builder(
                padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 15.h),
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  // Aspect ratio kam kiya taake buttons verticaly bare hon (2.5 se 1.8)
                  childAspectRatio: 1.8,
                  mainAxisSpacing: 10.h,
                  crossAxisSpacing: 15.w,
                ),
                itemCount: 12,
                itemBuilder: (context, index) {
                  List<String> keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '.', '0', 'back'];
                  return _keypadButton(keys[index], isIcon: keys[index] == 'back');
                },
              ),
            ),
          ],
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 15.h),
            child: _buildConvertButton(),
          ),
        ],
      ),
    );
  }

  Widget _keypadButton(String val, {bool isIcon = false}) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        _handleInput(val);
      },
      onLongPress: isIcon ? () => context.read<CurrencyBloc>().add(const UpdateAmount("0")) : null,
      borderRadius: BorderRadius.circular(15.r),
      child: Container(
        // Key ko background diya taake dialer bara aur solid lage
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(15.r),
        ),
        child: Center(
          child: isIcon
              ? Icon(Icons.backspace_rounded, color: Colors.redAccent.withOpacity(0.8), size: 22.sp)
              : Text(val, style: GoogleFonts.inter(fontSize: 22.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
        ),
      ),
    );
  }

  Widget _buildConvertButton() {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: ElevatedButton(
        onPressed: () {
          setState(() => _isEditing = false);
          HapticFeedback.lightImpact();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1565C0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
          elevation: 0,
        ),
        child: Text(_isEditing ? "Done" : "Convert Now",
            style: GoogleFonts.inter(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }

  void _handleInput(String val) {
    String current = _amountController.text;
    if (val == 'back') {
      if (current.isNotEmpty) current = current.substring(0, current.length - 1);
    } else {
      if (val == '.' && current.contains('.')) return;
      if (current == "0" && val != ".") current = val;
      else current += val;
    }
    context.read<CurrencyBloc>().add(UpdateAmount(current.isEmpty ? "0" : current));
  }

  void _showCurrencyPicker(BuildContext ctx, bool isFrom, String selectedCode, List<CurrencyEntity> currencies) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CurrencySelectionSheet(
        currencies: currencies,
        selected: selectedCode,
        onSelect: (code, flag) {
          ctx.read<CurrencyBloc>().add(CurrencySelected(code: code, flag: flag, isFrom: isFrom));
          Navigator.pop(ctx);
        },
      ),
    );
  }

  String _getName(String code, List<CurrencyEntity> currencies) {
    try {
      return currencies.firstWhere((e) => e.code == code).name;
    } catch (_) {
      return "Select Currency";
    }
  }
}

class _CurrencySelectionSheet extends StatefulWidget {
  final List<CurrencyEntity> currencies;
  final String selected;
  final Function(String, String) onSelect;

  const _CurrencySelectionSheet({super.key, required this.currencies, required this.selected, required this.onSelect});

  @override
  State<_CurrencySelectionSheet> createState() => _CurrencySelectionSheetState();
}

class _CurrencySelectionSheetState extends State<_CurrencySelectionSheet> {
  late List<CurrencyEntity> filteredList;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    filteredList = widget.currencies;
  }

  void _filterSearch(String query) {
    setState(() {
      filteredList = widget.currencies
          .where((c) => c.code.toLowerCase().contains(query.toLowerCase()) ||
          c.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 0.85.sh,
      decoration: BoxDecoration(
          color: const Color(0xFFF8FBFF),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30.r))),
      child: Column(
        children: [
          SizedBox(height: 12.h),
          Container(width: 40.w, height: 4.h, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
          Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              children: [
                Text("Select Currency", style: GoogleFonts.inter(fontSize: 18.sp, fontWeight: FontWeight.w800)),
                SizedBox(height: 15.h),
                TextField(
                  controller: _searchController,
                  onChanged: _filterSearch,
                  decoration: InputDecoration(
                    hintText: "Search currency name or code...",
                    prefixIcon: const Icon(Icons.search, color: Color(0xFF1565C0)),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: EdgeInsets.zero,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15.r), borderSide: BorderSide.none),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              itemCount: filteredList.length,
              itemBuilder: (context, index) {
                final c = filteredList[index];
                bool isSel = widget.selected == c.code;
                return GestureDetector(
                  onTap: () => widget.onSelect(c.code, c.flag),
                  child: Container(
                    margin: EdgeInsets.only(bottom: 10.h),
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: isSel ? const Color(0xFFE3F2FD) : Colors.white,
                      borderRadius: BorderRadius.circular(18.r),
                      boxShadow: [if(!isSel) BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5, offset: const Offset(0, 2))],
                      border: Border.all(color: isSel ? const Color(0xFF1565C0).withOpacity(0.3) : Colors.transparent),
                    ),
                    child: Row(
                      children: [
                        Text(c.flag, style: TextStyle(fontSize: 22.sp)),
                        SizedBox(width: 15.w),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.code, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15.sp)),
                                Text(c.name, style: GoogleFonts.inter(color: Colors.grey[600], fontSize: 11.sp)),
                              ]),
                        ),
                        if (isSel) const Icon(Icons.check_circle_rounded, color: Color(0xFF1565C0), size: 22),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}