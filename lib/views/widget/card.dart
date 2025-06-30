import 'package:flutter/material.dart';

class CustomCard extends StatefulWidget {
  final String logo;
  final String title;
  final String desc;
  final VoidCallback? bookmark;
  final VoidCallback? ontap;
  final bool isBookmarked;

  const CustomCard({
    super.key,
    required this.ontap,
    required this.logo,
    required this.title,
    required this.desc,
    required this.bookmark,
    this.isBookmarked = false,
  });

  @override
  State<CustomCard> createState() => _CustomCardState();
}

class _CustomCardState extends State<CustomCard> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.ontap,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    widget.logo.startsWith('http')
                        ? Image.network(
                          widget.logo,
                          height: 40,
                          width: 40,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.broken_image, size: 40);
                          },
                        )
                        : Image.asset(widget.logo, height: 40, width: 40),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(widget.desc, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: widget.bookmark,
                  icon: Icon(
                    widget.isBookmarked
                        ? Icons.bookmark
                        : Icons.bookmark_border,
                    color: widget.isBookmarked ? Colors.red : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
