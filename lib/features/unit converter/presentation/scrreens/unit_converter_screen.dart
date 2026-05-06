import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

// FIX: Folder structure naming logic updated based on your project files
import '../bloc/unit_bloc.dart';
import '../bloc/unit_event.dart';
import '../bloc/unit_state.dart';
import '../widgets/unit_input_field.dart';

class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({super.key});

  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  final FocusNode _inputFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Screen load hote hi system keyboard block karein
    WidgetsBinding.instance.addPostFrameCallback((_) => _hideKeyboard());
  }

  @override
  void dispose() {
    _inputFocusNode.dispose();
    super.dispose();
  }

  void _hideKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
    // Keypad state ko Bloc ke zariye handle karein
    context.read<UnitBloc>().add(const ToggleKeypad(false));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UnitBloc, UnitState>(
      builder: (context, state) {
        return GestureDetector(
          onTap: _hideKeyboard, // Bahar tap karne par keypad band ho jaye
          child: Scaffold(
            backgroundColor: const Color(0xFFF7F9FC),
            resizeToAvoidBottomInset: false, // Keypad layout ko push nahi karega
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Color(0xFF1565C0)),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(
                "Unit Converter",
                style: GoogleFonts.inter(
                  color: const Color(0xFF1565C0),
                  fontWeight: FontWeight.bold,
                  fontSize: 18.sp,
                ),
              ),
            ),
            body: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        children: [
                          SizedBox(height: 10.h),
                          _buildCategoryTabs(context, state),
                          SizedBox(height: 25.h),

                          // FROM Field
                          UnitInputField(
                            label: "FROM",
                            selectedUnit: state.fromUnit,
                            value: state.inputValue,
                            isInput: true,
                            focusNode: _inputFocusNode,
                            onTap: () => context.read<UnitBloc>().add(const ToggleKeypad(true)),
                            onUnitTap: () => _showUnitPicker(context, "from", state),
                          ),

                          _buildSwapButton(context),

                          // TO Field
                          UnitInputField(
                            label: "TO",
                            selectedUnit: state.toUnit,
                            value: state.outputValue,
                            isInput: false,
                            onUnitTap: () => _showUnitPicker(context, "to", state),
                          ),
                          SizedBox(height: 20.h),
                        ],
                      ),
                    ),
                  ),
                ),

                // Custom Keypad with Animation
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) => SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(animation),
                    child: child,
                  ),
                  child: state.isKeypadVisible
                      ? _buildCustomKeypad(context)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Custom Numeric Keypad UI
  Widget _buildCustomKeypad(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(bottom: 20.h, left: 15.w, right: 15.w, top: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 5)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag Handle bar
          Container(
            width: 40.w,
            height: 4.h,
            margin: EdgeInsets.only(bottom: 15.h),
            decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
          ),
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 3,
            childAspectRatio: 1.8,
            mainAxisSpacing: 10.h,
            crossAxisSpacing: 10.w,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              ...['1', '2', '3', '4', '5', '6', '7', '8', '9', '.', '0'].map((val) => _keypadButton(val, context)),
              _keypadIconButton(Icons.backspace_outlined, context, isDelete: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _keypadButton(String text, BuildContext context) {
    return InkWell(
      onTap: () => context.read<UnitBloc>().add(NumberPressed(text)), //
      borderRadius: BorderRadius.circular(15.r),
      child: Container(
        decoration: BoxDecoration(color: const Color(0xFFF7F9FC), borderRadius: BorderRadius.circular(15.r)),
        child: Center(
          child: Text(
            text,
            style: GoogleFonts.inter(fontSize: 20.sp, fontWeight: FontWeight.bold, color: const Color(0xFF2D3142)),
          ),
        ),
      ),
    );
  }

  Widget _keypadIconButton(IconData icon, BuildContext context, {bool isDelete = false}) {
    return InkWell(
      onTap: () => context.read<UnitBloc>().add(isDelete ? const DeletePressed() : const ToggleKeypad(false)), //
      borderRadius: BorderRadius.circular(15.r),
      child: Container(
        decoration: BoxDecoration(
          color: isDelete ? const Color(0xFFFFEBEE) : const Color(0xFFF7F9FC),
          borderRadius: BorderRadius.circular(15.r),
        ),
        child: Center(child: Icon(icon, color: isDelete ? Colors.red : const Color(0xFF1565C0), size: 22.sp)),
      ),
    );
  }

  Widget _buildSwapButton(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Center(
        child: GestureDetector(
          onTap: () {
            _hideKeyboard();
            context.read<UnitBloc>().add(const UnitsSwapped());
          },
          child: Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: const Color(0xFF1565C0),
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: const Color(0xFF1565C0).withOpacity(0.3), blurRadius: 10)],
            ),
            child: Icon(Icons.swap_vert, color: Colors.white, size: 22.sp),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryTabs(BuildContext context, UnitState state) {
    final categories = ['Length', 'Weight', 'Temperature'];
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25.r)),
      child: Row(
        children: categories.map((cat) {
          bool isSelected = state.category == cat;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                _hideKeyboard();
                context.read<UnitBloc>().add(CategoryChanged(cat));
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF1565C0) : Colors.transparent,
                  borderRadius: BorderRadius.circular(22.r),
                ),
                child: Center(
                  child: Text(
                    cat,
                    style: GoogleFonts.inter(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : Colors.black45,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showUnitPicker(BuildContext context, String type, UnitState state) {
    final unitBloc = context.read<UnitBloc>();
    _hideKeyboard();

    List<String> units = [];
    if (state.category == 'Length') {
      units = ["Meters", "Kilometers", "Feet", "Inches", "Centimeters"];
    } else if (state.category == 'Weight') {
      units = ["Kilograms", "Grams", "Pounds", "Ounces"];
    } else {
      units = ["Celsius", "Fahrenheit", "Kelvin"];
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25.r))),
      builder: (modalContext) => BlocProvider.value(
        value: unitBloc,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20.h),
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: units.length,
            itemBuilder: (context, index) {
              final unit = units[index];
              bool isSelected = (type == "from" ? state.fromUnit : state.toUnit) == unit;
              return ListTile(
                title: Text(unit, style: GoogleFonts.inter(color: isSelected ? const Color(0xFF1565C0) : Colors.black87)),
                trailing: isSelected ? const Icon(Icons.check_circle, color: Color(0xFF1565C0)) : null,
                onTap: () {
                  unitBloc.add(type == "from" ? FromUnitChanged(unit) : ToUnitChanged(unit));
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}