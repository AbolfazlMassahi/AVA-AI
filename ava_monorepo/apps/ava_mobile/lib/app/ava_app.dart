import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:ava_design_system/ava_design_system.dart';
import '../features/conversation/conversation_screen.dart';
import '../features/hardware/hardware_diagnostics_screen.dart';
import '../features/memory/memory_screen.dart';
import '../features/models/model_manager_screen.dart';
import '../features/privacy/privacy_backup_screen.dart';
import '../features/pronunciation_lab/pronunciation_lab_screen.dart';
import '../features/rag/rag_screen.dart';
import '../features/tasks/tasks_meetings_screen.dart';
import '../features/voice_cloning/voice_studio_screen.dart';
import '../features/voice_home/voice_home_screen.dart';
import '../l10n/ava_strings.dart';
import 'ava_state.dart';

class AvaApp extends StatelessWidget {
  const AvaApp({super.key, required this.controller});

  final AvaAppController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final s = controller.strings;
        return MaterialApp(
          title: s.appTitle,
          debugShowCheckedModeBanner: false,
          locale: controller.language.locale,
          supportedLocales: const [
            Locale('fa', 'IR'),
            Locale('en', 'US'),
            Locale('ar', 'SA'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          themeMode: controller.themeMode,
          theme: AvaTheme.light(),
          darkTheme: AvaTheme.dark(),
          home: Directionality(
            textDirection: controller.language.direction,
            child: AvaMainShell(controller: controller),
          ),
        );
      },
    );
  }
}

class AvaMainShell extends StatefulWidget {
  const AvaMainShell({super.key, required this.controller});
  final AvaAppController controller;

  @override
  State<AvaMainShell> createState() => _AvaMainShellState();
}

class _AvaMainShellState extends State<AvaMainShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.controller.strings;
    final screens = <Widget>[
      VoiceHomeScreen(
        controller: widget.controller,
        onOpenChat: () => setState(() => _selectedIndex = 1),
      ),
      ConversationScreen(controller: widget.controller),
      VoiceStudioScreen(controller: widget.controller),
      TasksMeetingsScreen(controller: widget.controller),
    ];

    return Scaffold(
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.appTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(s.subtitle, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              const Divider(),
              _drawerTile(context, Icons.auto_stories_outlined, s.drawerRag, () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute<void>(builder: (_) => RagScreen(controller: widget.controller)));
              }),
              _drawerTile(context, Icons.psychology_alt_outlined, s.drawerMemory, () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute<void>(builder: (_) => MemoryScreen(controller: widget.controller)));
              }),
              _drawerTile(context, Icons.record_voice_over_outlined, s.drawerPronunciation, () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute<void>(builder: (_) => PronunciationLabScreen(controller: widget.controller)));
              }),
              _drawerTile(context, Icons.memory_outlined, s.drawerModels, () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ModelManagerScreen(controller: widget.controller)));
              }),
              _drawerTile(context, Icons.speed_outlined, s.drawerHardware, () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute<void>(builder: (_) => HardwareDiagnosticsScreen(controller: widget.controller)));
              }),
              _drawerTile(context, Icons.verified_user_outlined, s.drawerPrivacy, () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute<void>(builder: (_) => PrivacyBackupScreen(controller: widget.controller)));
              }),
              const Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.languageSectionLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    SegmentedButton<AvaLanguage>(
                      segments: AvaLanguage.values
                          .map((l) => ButtonSegment(value: l, label: Text(l.nativeLabel)))
                          .toList(),
                      selected: {widget.controller.language},
                      onSelectionChanged: (selection) => widget.controller.setLanguage(selection.first),
                    ),
                  ],
                ),
              ),
              SwitchListTile(
                title: Text(s.darkThemeLabel),
                value: widget.controller.themeMode == ThemeMode.dark,
                onChanged: (_) => widget.controller.toggleThemeMode(),
              ),
            ],
          ),
        ),
      ),
      body: IndexedStack(index: _selectedIndex, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.mic_none_rounded), selectedIcon: const Icon(Icons.mic_rounded), label: s.navVoice),
          NavigationDestination(icon: const Icon(Icons.chat_bubble_outline_rounded), selectedIcon: const Icon(Icons.chat_bubble_rounded), label: s.navChat),
          NavigationDestination(icon: const Icon(Icons.graphic_eq_outlined), selectedIcon: const Icon(Icons.graphic_eq_rounded), label: s.navVoiceStudio),
          NavigationDestination(icon: const Icon(Icons.task_alt_outlined), selectedIcon: const Icon(Icons.task_alt_rounded), label: s.navTasks),
        ],
      ),
    );
  }

  Widget _drawerTile(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      minVerticalPadding: 14,
      onTap: onTap,
    );
  }
}
