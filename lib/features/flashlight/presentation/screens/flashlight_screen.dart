import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../bloc/flashlight_bloc.dart';
import '../bloc/flashlight_event.dart';
import '../bloc/flashlight_state.dart';
import '../widgets/torch_button.dart';

class FlashlightScreen extends StatelessWidget {
  const FlashlightScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Primary color definition
    const Color primaryColor = Color(0xFF0061BC);

    return BlocConsumer<FlashlightBloc, FlashlightState>(
      listener: (context, state) {
        if (!state.hasHardware && state.isOn) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Flashlight hardware is not available"),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      },
      builder: (context, state) {
        // --- AUTO-OFF LOGIC ON BACK ---
        return PopScope(
          canPop: true, // Allow screen to close
          onPopInvokedWithResult: (didPop, result) {
            // Agar flashlight On hai ya Blinking mode mein hai, toh band kar do
            if (state.isOn || state.isBlinking) {
              // Aapke bloc mein agar "TurnOff" ka alag event hai toh wo use karein
              // Warna toggle/blink stop events bhej dein
              if (state.isBlinking) {
                context.read<FlashlightBloc>().add(const ToggleBlinkEvent());
              }
              if (state.isOn) {
                context.read<FlashlightBloc>().add(const ToggleFlashlightEvent());
              }
            }
          },
          child: Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: primaryColor),
                onPressed: () => Navigator.pop(context),
              ),
              title: const Text(
                "Flash Light",
                style: TextStyle(color: primaryColor, fontWeight: FontWeight.w600),
              ),
            ),
            body: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 1),

                  // Status Text
                  Text(
                    state.isBlinking
                        ? "Strobe Mode"
                        : (!state.isOn
                        ? "Beam Off"
                        : (state.intensity == 1 ? "Low Beam" : "Medium Beam")),
                    style: TextStyle(
                      fontSize: 32.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D3238),
                    ),
                  ),

                  SizedBox(height: 30.h),

                  // MAIN CONTROL SECTION
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      if (state.isOn)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: (220 + (state.intensity * 30)).w,
                          height: (220 + (state.intensity * 30)).w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.yellow.withOpacity(state.intensity == 1 ? 0.1 : 0.2),
                                blurRadius: 40,
                                spreadRadius: 20,
                              )
                            ],
                          ),
                        ),

                      TorchButton(
                        isOn: state.isOn,
                        onTap: () {
                          if (!state.isOn) {
                            context.read<FlashlightBloc>().add(const ToggleFlashlightEvent());
                            context.read<FlashlightBloc>().add(const ChangeIntensityEvent(1));
                          } else if (state.intensity == 1) {
                            context.read<FlashlightBloc>().add(const ChangeIntensityEvent(2));
                          } else {
                            context.read<FlashlightBloc>().add(const ToggleFlashlightEvent());
                          }
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: 60.h),

                  // BLINK MODE
                  GestureDetector(
                    onTap: () => context.read<FlashlightBloc>().add(const ToggleBlinkEvent()),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                      decoration: BoxDecoration(
                        color: state.isBlinking ? Colors.orange.withOpacity(0.1) : Colors.white,
                        borderRadius: BorderRadius.circular(30.r),
                        border: Border.all(
                          color: state.isBlinking ? Colors.orange : Colors.grey.withOpacity(0.2),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            state.isBlinking ? Icons.stop_circle : Icons.wb_iridescent,
                            color: state.isBlinking ? Colors.orange : primaryColor,
                          ),
                          SizedBox(width: 10.w),
                          Text(
                            state.isBlinking ? "STOP BLINKING" : "BLINK MODE",
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: state.isBlinking ? Colors.orange : primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(flex: 2),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}