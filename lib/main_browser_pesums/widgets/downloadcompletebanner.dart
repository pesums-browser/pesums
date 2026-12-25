import 'package:pesums/pesums_color.dart';
import 'package:flutter/material.dart';

class DownloadToast extends StatefulWidget {
  final String fileName;
  final String size;
  final VoidCallback onOpen;
  final VoidCallback onDismiss;

  const DownloadToast({
    super.key,
    required this.fileName,
    required this.size,
    required this.onOpen,
    required this.onDismiss,
  });

  @override
  State<DownloadToast> createState() => _DownloadToastState();
}

class _DownloadToastState extends State<DownloadToast>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();

    // auto-dismiss after 4 seconds
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) _close();
    });
  }

  void _close() async {
    await _controller.reverse();
    widget.onDismiss();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slide,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(10),
            color: Colors.white.pt,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFE6F1FB).pt,
                    ),
                    child: const Icon(Icons.check, size: 14, color: Color(0xFF185FA5)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'File downloaded',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        Text(
                          widget.size,
                          style: TextStyle(fontSize: 12, color: Colors.grey.pt),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: widget.onOpen,
                    child: const Text('Open'),
                  ),
                  GestureDetector(
                    onTap: _close,
                    child: Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.close, size: 18, color: Colors.grey.pt),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}