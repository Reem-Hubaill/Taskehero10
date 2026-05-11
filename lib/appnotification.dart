// import 'package:flutter/material.dart';

// class TopNotificationService {
//   static final TopNotificationService _instance =
//       TopNotificationService._internal();

//   factory TopNotificationService() => _instance;

//   TopNotificationService._internal();

//   OverlayEntry? _overlayEntry;

//   void show({
//     required BuildContext context,
//     required String title,
//     required String message,
//     Color backgroundColor = Colors.black,
//   }) {
//     _overlayEntry?.remove();

//     _overlayEntry = OverlayEntry(
//       builder: (context) => _TopNotificationWidget(
//         title: title,
//         message: message,
//         color: backgroundColor,
//         onClose: () {
//           _overlayEntry?.remove();
//           _overlayEntry = null;
//         },
//       ),
//     );

//     Overlay.of(context).insert(_overlayEntry!);

//     Future.delayed(const Duration(seconds: 3), () {
//       _overlayEntry?.remove();
//       _overlayEntry = null;
//     });
//   }
// }

// class _TopNotificationWidget extends StatefulWidget {
//   final String title;
//   final String message;
//   final Color color;
//   final VoidCallback onClose;

//   const _TopNotificationWidget({
//     required this.title,
//     required this.message,
//     required this.color,
//     required this.onClose,
//   });

//   @override
//   State<_TopNotificationWidget> createState() => _TopNotificationWidgetState();
// }

// class _TopNotificationWidgetState extends State<_TopNotificationWidget>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   late Animation<Offset> _slide;

//   @override
//   void initState() {
//     super.initState();

//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 300),
//     );

//     _slide = Tween<Offset>(
//       begin: const Offset(0, -1),
//       end: Offset.zero,
//     ).animate(_controller);

//     _controller.forward();
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Positioned(
//       top: 50,
//       left: 10,
//       right: 10,
//       child: SlideTransition(
//         position: _slide,
//         child: Material(
//           elevation: 10,
//           borderRadius: BorderRadius.circular(12),
//           color: widget.color,
//           child: ListTile(
//             title: Text(
//               widget.title,
//               style: const TextStyle(color: Colors.white),
//             ),
//             subtitle: Text(
//               widget.message,
//               style: const TextStyle(color: Colors.white70),
//             ),
//             trailing: IconButton(
//               icon: const Icon(Icons.close, color: Colors.white),
//               onPressed: widget.onClose,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
