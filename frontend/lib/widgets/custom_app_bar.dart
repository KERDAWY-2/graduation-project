import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;

  const CustomAppBar({super.key, required this.title, this.actions});

  @override
  Widget build(BuildContext context) {
    // Add the logo to the end of the existing actions, or create a new list if null
    List<Widget> finalActions = actions != null ? List.from(actions!) : [];
    
    // --- LOGO PLACEHOLDER ---
    // CLIENT INSTRUCTION: Once you have the final AI-generated logo image, 
    // put it in your assets folder (e.g., assets/logo.png), declare it in pubspec.yaml,
    // and replace the Container widget below with:
    // Image.asset('assets/logo.png', width: 40, height: 40)
    finalActions.add(
      Padding(
        padding: const EdgeInsets.only(right: 16.0),
        child: Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Colors.black12, blurRadius: 4)
            ]
          ),
          child: const Center(
            child: Icon(Icons.report_problem, color: Colors.blue, size: 24), // Placeholder icon
          ),
        ),
      ),
    );

    return AppBar(
      title: Text(title),
      actions: finalActions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
