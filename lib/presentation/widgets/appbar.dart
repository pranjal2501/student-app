import 'package:flutter/material.dart';

PreferredSizeWidget customAppBar(
  BuildContext context, {
  required String title,
  VoidCallback? onActionPressed,
}) {
  return PreferredSize(
    preferredSize: const Size.fromHeight(68),
    child: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFF8C00), Color(0xFFFFB74D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(title),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),
          onPressed:
              onActionPressed ?? () => Navigator.of(context).maybePop(),
        ),
      ),
    ),
  );
}