import 'package:flutter/material.dart';

class GameToolScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget? bottomBar;

  const GameToolScaffold({
    super.key,
    required this.title,
    required this.body,
    this.bottomBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(title),
      ),
      body: SafeArea(child: body),
      bottomNavigationBar: bottomBar,
    );
  }
}

