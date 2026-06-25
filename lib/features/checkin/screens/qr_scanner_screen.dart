import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/widgets/app_loader.dart';
import '../cubit/checkin_cubit.dart';
import '../cubit/checkin_state.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _processing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) async {
    if (_processing) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    _processing = true;
    await context.read<CheckinCubit>().validateEntry(barcode!.rawValue!);

    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      context.read<CheckinCubit>().reset();
      _processing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Check-In Scanner'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () => _controller.toggleTorch(),
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch),
            onPressed: () => _controller.switchCamera(),
          ),
        ],
      ),
      body: BlocBuilder<CheckinCubit, CheckinState>(
        builder: (context, state) {
          return Stack(
            children: [
              MobileScanner(
                controller: _controller,
                onDetect: _onDetect,
              ),
              // Scanning frame overlay
              Center(
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              // Bottom instruction
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  color: Colors.black.withOpacity(0.7),
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Point the camera at an attendee\'s QR code',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              // Result overlay
              if (state is CheckinScanning)
                Container(
                  color: Colors.black.withOpacity(0.5),
                  child: const AppLoader.inline(),
                )
              else if (state is CheckinSuccess)
                _ResultOverlay(
                  icon: Icons.check_circle,
                  color: AppColors.success,
                  title: 'Check-In Successful!',
                  subtitle: 'Seats: ${state.booking.seats.join(', ')}',
                )
              else if (state is CheckinAlreadyDone)
                _ResultOverlay(
                  icon: Icons.warning_amber,
                  color: AppColors.warning,
                  title: 'Already Checked In',
                  subtitle: 'This ticket was already scanned.',
                )
              else if (state is CheckinError)
                _ResultOverlay(
                  icon: Icons.cancel,
                  color: AppColors.error,
                  title: 'Invalid Ticket',
                  subtitle: state.message,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ResultOverlay extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _ResultOverlay({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color.withOpacity(0.85),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 72),
            const SizedBox(height: 16),
            Text(title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(subtitle,
                style: const TextStyle(color: Colors.white70, fontSize: 15),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
