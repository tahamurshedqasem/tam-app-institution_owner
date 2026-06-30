// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// // import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:flutter/foundation.dart' show kIsWeb;
// import 'customer_verification_screen.dart';
// class ScanQrScreen extends StatefulWidget {
//   const ScanQrScreen({super.key});

//   @override
//   State<ScanQrScreen> createState() => _ScanQrScreenState();
// }

// class _ScanQrScreenState extends State<ScanQrScreen>
//     with SingleTickerProviderStateMixin {
//   // late MobileScannerController scannerController;
//   late AnimationController _animationController;
//   late Animation<double> _scanAnimation;
//   bool isScanning = true;
//   bool hasTorch = false;
//   bool isTorchOn = false;
//   String? scannedData;
//   Timer? _timer;

//   @override
//   void initState() {
//     super.initState();
//     _initScanner();
//     _setupAnimations();
//     _checkTorchAvailability();
//   }

//   // void _initScanner() {
//   //   scannerController = MobileScannerController(
//   //     detectionSpeed: DetectionSpeed.noDuplicates,
//   //     returnImage: false,
//   //     facing: CameraFacing.back,
//   //   );
//   // }

//   void _setupAnimations() {
//     _animationController = AnimationController(
//       duration: const Duration(seconds: 2),
//       vsync: this,
//     );

//     _scanAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.linear),
//     );

//     _animationController.repeat(reverse: true);
//   }

//   Future<void> _checkTorchAvailability() async {
//     // الـ Torch غير متوفر على الـ Web
//     if (kIsWeb) {
//       if (mounted) {
//         setState(() {
//           hasTorch = false;
//         });
//       }
//       return;
//     }

//     try {
//       // محاولة تشغيل وإطفاء الـ Torch للتحقق من توافره
//       await scannerController.toggleTorch();
//       await scannerController.toggleTorch();
//       if (mounted) {
//         setState(() {
//           hasTorch = true;
//         });
//       }
//     } catch (e) {
//       // Torch غير متوفر على هذا الجهاز
//       if (mounted) {
//         setState(() {
//           hasTorch = false;
//         });
//       }
//     }
//   }

//   @override
//   void dispose() {
//     _timer?.cancel();
//     _animationController.dispose();
//     // ✅ تأكد من إيقاف الـ Scanner قبل التخلص منه
//     scannerController.stop();
//     scannerController.dispose();
//     super.dispose();
//   }

//   void _handleBarcode(BarcodeCapture capture) {
//     if (!isScanning) return;

//     try {
//       final String? code = capture.barcodes.first.rawValue;
//       if (code != null && code.isNotEmpty) {
//         setState(() {
//           isScanning = false;
//           scannedData = code;
//         });

//         // اهتزاز عند المسح الناجح
//         HapticFeedback.vibrate();

//         // التنقل إلى شاشة التحقق بعد تأخير بسيط
//         _timer = Timer(const Duration(milliseconds: 800), () {
//           if (mounted) {
//             // ✅ تمرير البيانات إلى شاشة التحقق
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(
//                 builder: (_) =>
//                     CustomerVerificationScreen(customerNumber: code),
//               ),
//             );
//           }
//         });
//       }
//     } catch (e) {
//       debugPrint('❌ Error handling barcode: $e');
//     }
//   }

//   Future<void> _toggleTorch() async {
//     if (kIsWeb) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('الإضاءة غير متوفرة على المتصفح'),
//           behavior: SnackBarBehavior.floating,
//           duration: Duration(seconds: 2),
//         ),
//       );
//       return;
//     }

//     try {
//       await scannerController.toggleTorch();
//       setState(() {
//         isTorchOn = !isTorchOn;
//       });
//     } catch (e) {
//       debugPrint('❌ Error toggling torch: $e');
//     }
//   }

//   Future<void> _switchCamera() async {
//     try {
//       await scannerController.switchCamera();
//       setState(() {});
//     } catch (e) {
//       debugPrint('❌ Error switching camera: $e');
//     }
//   }

//   void _showManualEntryDialog() {
//     final TextEditingController numberController = TextEditingController();

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: const Text("إدخال رقم العميل يدوياً"),
//         content: TextField(
//           controller: numberController,
//           keyboardType: TextInputType.number,
//           inputFormatters: [
//             FilteringTextInputFormatter.digitsOnly,
//             LengthLimitingTextInputFormatter(15),
//           ],
//           decoration: InputDecoration(
//             hintText: "رقم العضوية",
//             prefixIcon: const Icon(Icons.numbers),
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//           ),
//           autofocus: true,
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("إلغاء"),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               final number = numberController.text.trim();
//               if (number.isNotEmpty) {
//                 Navigator.pop(context);
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) =>
//                         CustomerVerificationScreen(customerNumber: number),
//                   ),
//                 );
//               }
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.blue,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//             ),
//             child: const Text("تحقق"),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       appBar: AppBar(
//         title: const Text("مسح رمز QR", style: TextStyle(color: Colors.white)),
//         centerTitle: true,
//         backgroundColor: Colors.black,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//         actions: [
//           // ✅ زر الإدخال اليدوي
//           IconButton(
//             icon: const Icon(Icons.edit_note, color: Colors.white),
//             onPressed: _showManualEntryDialog,
//             tooltip: 'إدخال يدوي',
//           ),
//         ],
//       ),
//       body: Stack(
//         children: [
//           // ✅ QR Scanner
//           MobileScanner(
//             controller: scannerController,
//             onDetect: _handleBarcode,
//             errorBuilder: (context, error, child) {
//               return Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Icons.qr_code_scanner,
//                       size: 80,
//                       color: Colors.grey.shade600,
//                     ),
//                     const SizedBox(height: 16),
//                     Text(
//                       'خطأ في الكاميرا',
//                       style: TextStyle(
//                         color: Colors.grey.shade600,
//                         fontSize: 16,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'يرجى التحقق من صلاحيات الكاميرا',
//                       style: TextStyle(
//                         color: Colors.grey.shade500,
//                         fontSize: 14,
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     ElevatedButton(
//                       onPressed: () {
//                         _initScanner();
//                         setState(() {});
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.blue,
//                       ),
//                       child: const Text('إعادة المحاولة'),
//                     ),
//                   ],
//                 ),
//               );
//             },
//           ),

//           // ✅ Scanning Overlay
//           CustomPaint(
//             painter: ScannerOverlayPainter(),
//             child: Container(width: double.infinity, height: double.infinity),
//           ),

//           // ✅ Animated Scan Line
//           AnimatedBuilder(
//             animation: _scanAnimation,
//             builder: (context, child) {
//               final screenHeight = MediaQuery.of(context).size.height;
//               final scanHeight = 250.0;
//               final startY = (screenHeight / 2) - (scanHeight / 2);
//               final endY = startY + scanHeight;
//               final currentY = startY + (endY - startY) * _scanAnimation.value;

//               return Positioned(
//                 left: 50,
//                 right: 50,
//                 top: currentY - 2,
//                 child: Container(
//                   height: 3,
//                   decoration: BoxDecoration(
//                     gradient: const LinearGradient(
//                       colors: [
//                         Colors.transparent,
//                         Colors.blue,
//                         Colors.cyan,
//                         Colors.transparent,
//                       ],
//                     ),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.blue.withOpacity(0.5),
//                         blurRadius: 8,
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),

//           // ✅ Top Instructions
//           Positioned(
//             top: 80,
//             left: 0,
//             right: 0,
//             child: Column(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 20,
//                     vertical: 10,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.black.withOpacity(0.7),
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                   child: const Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(Icons.qr_code, color: Colors.white, size: 20),
//                       SizedBox(width: 8),
//                       Text(
//                         "ضع رمز QR داخل الإطار",
//                         style: TextStyle(color: Colors.white, fontSize: 14),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // ✅ Corner Frames
//           _buildCornerFrame(Alignment.topLeft),
//           _buildCornerFrame(Alignment.topRight),
//           _buildCornerFrame(Alignment.bottomLeft),
//           _buildCornerFrame(Alignment.bottomRight),

//           // ✅ Bottom Controls
//           Positioned(
//             bottom: 30,
//             left: 0,
//             right: 0,
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: [
//                   // ✅ Torch Button
//                   if (hasTorch)
//                     _buildControlButton(
//                       icon: isTorchOn ? Icons.flash_on : Icons.flash_off,
//                       label: isTorchOn ? 'إطفاء' : 'إضاءة',
//                       onPressed: _toggleTorch,
//                     ),

//                   // ✅ Switch Camera Button
//                   _buildControlButton(
//                     icon: Icons.cameraswitch,
//                     label: 'تبديل',
//                     onPressed: _switchCamera,
//                   ),

//                   // ✅ Manual Entry Button
//                   _buildControlButton(
//                     icon: Icons.edit_note,
//                     label: 'إدخال يدوي',
//                     onPressed: _showManualEntryDialog,
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           // ✅ Scanning Status (Success overlay)
//           if (!isScanning && scannedData != null)
//             Container(
//               color: Colors.black.withOpacity(0.9),
//               child: Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Icon(
//                       Icons.check_circle,
//                       size: 70,
//                       color: Colors.green,
//                     ),
//                     const SizedBox(height: 20),
//                     const Text(
//                       'تم مسح الرمز بنجاح',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 16,
//                         vertical: 8,
//                       ),
//                       decoration: BoxDecoration(
//                         color: Colors.white.withOpacity(0.2),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Text(
//                         scannedData!,
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 16,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 30),
//                     const SizedBox(
//                       width: 40,
//                       height: 40,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 3,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCornerFrame(Alignment alignment) {
//     return Align(
//       alignment: alignment,
//       child: Padding(
//         padding: const EdgeInsets.all(50),
//         child: Container(
//           width: 45,
//           height: 45,
//           decoration: BoxDecoration(
//             border: Border(
//               top: const BorderSide(color: Colors.white, width: 4),
//               left: alignment.x == -1
//                   ? const BorderSide(color: Colors.white, width: 4)
//                   : BorderSide.none,
//               right: alignment.x == 1
//                   ? const BorderSide(color: Colors.white, width: 4)
//                   : BorderSide.none,
//               bottom: alignment.y == 1
//                   ? const BorderSide(color: Colors.white, width: 4)
//                   : BorderSide.none,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildControlButton({
//     required IconData icon,
//     required String label,
//     required VoidCallback onPressed,
//   }) {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Container(
//           decoration: BoxDecoration(
//             color: Colors.white.withOpacity(0.2),
//             shape: BoxShape.circle,
//           ),
//           child: IconButton(
//             icon: Icon(icon, color: Colors.white, size: 28),
//             onPressed: onPressed,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           label,
//           style: const TextStyle(color: Colors.white70, fontSize: 12),
//         ),
//       ],
//     );
//   }
// }

// // Custom painter for scanner overlay
// class ScannerOverlayPainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()
//       ..color = Colors.black.withOpacity(0.6)
//       ..style = PaintingStyle.fill;

//     final double scanAreaSize = 250;
//     final double left = (size.width - scanAreaSize) / 2;
//     final double top = (size.height - scanAreaSize) / 2;

//     // Draw dark overlay with cutout
//     final path = Path()
//       ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
//       ..addRect(Rect.fromLTWH(left, top, scanAreaSize, scanAreaSize))
//       ..fillType = PathFillType.evenOdd;

//     canvas.drawPath(path, paint);

//     // Draw scan area border
//     final borderPaint = Paint()
//       ..color = Colors.white
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 2;

//     canvas.drawRect(
//       Rect.fromLTWH(left, top, scanAreaSize, scanAreaSize),
//       borderPaint,
//     );
//   }

//   @override
//   bool shouldRepaint(CustomPainter oldDelegate) => false;
// }
