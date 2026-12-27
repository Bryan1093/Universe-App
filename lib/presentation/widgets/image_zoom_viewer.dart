import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../domain/engine/html_cleaner.dart';
import '../theme/cosmos_colors.dart';

class ImageZoomViewer extends StatefulWidget {
  const ImageZoomViewer({
    super.key,
    required this.title,
    required this.imageUrl,
    required this.credit,
    this.description,
  });

  final String title;
  final String imageUrl;
  final String credit;
  final String? description;

  static void open(
    BuildContext context, {
    required String title,
    required String imageUrl,
    required String credit,
    String? description,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ImageZoomViewer(
          title: title,
          imageUrl: imageUrl,
          credit: credit,
          description: description,
        ),
      ),
    );
  }

  @override
  State<ImageZoomViewer> createState() => _ImageZoomViewerState();
}

class _ImageZoomViewerState extends State<ImageZoomViewer> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final cleanTitle = HtmlCleaner.clean(widget.title);
    final cleanCredit = HtmlCleaner.clean(widget.credit);
    final cleanDesc = widget.description != null
        ? HtmlCleaner.clean(widget.description!)
        : '';
    final hasDescription = cleanDesc.isNotEmpty;
    final canExpand = cleanDesc.length > 140 || cleanDesc.contains('\n');
    final maxPanelHeight =
        _expanded ? MediaQuery.sizeOf(context).height * 0.45 : 135.0;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          cleanTitle.isNotEmpty ? cleanTitle : widget.title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: InteractiveViewer(
              minScale: 1.0,
              maxScale: 4.5,
              child: Center(
                child: CachedNetworkImage(
                  imageUrl: widget.imageUrl,
                  fit: BoxFit.contain,
                  placeholder: (_, _) => const CircularProgressIndicator(
                    color: CosmosColors.jwstGold,
                  ),
                  errorWidget: (_, _, _) => const Icon(
                    Icons.broken_image_outlined,
                    size: 48,
                    color: CosmosColors.textMuted,
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: const BoxDecoration(
              color: CosmosColors.observatorySurface,
              border: Border(
                top: BorderSide(color: CosmosColors.border, width: 1),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          cleanCredit.isNotEmpty ? cleanCredit : widget.credit,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: CosmosColors.jwstGold,
                          ),
                        ),
                      ),
                      if (hasDescription && canExpand)
                        GestureDetector(
                          onTap: () => setState(() => _expanded = !_expanded),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: CosmosColors.jwstGold.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: CosmosColors.jwstGold
                                    .withValues(alpha: 0.45),
                              ),
                            ),
                            child: Text(
                              _expanded ? 'Contraer ↓' : 'Leer más ↑',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: CosmosColors.jwstGold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (hasDescription) ...[
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: maxPanelHeight),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Text(
                          cleanDesc,
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.45,
                            color: CosmosColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
