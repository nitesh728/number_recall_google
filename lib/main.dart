import 'package:material_ui/material_ui.dart';
import 'package:number_recall/core/constants/app_constants.dart';
import 'package:number_recall/core/theme/app_theme.dart';
import 'package:number_recall/screens/home_screen.dart';
import 'package:number_recall/services/ad_service.dart';
import 'package:number_recall/services/audio_haptic_service.dart';
import 'package:number_recall/services/game_controller.dart';
import 'package:number_recall/services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await StorageService.init();
  final audioHaptic = AudioHapticService();
  final controller = GameController(
    storage: storage,
    audioHaptic: audioHaptic,
  );
  final adService = AdService();

  runApp(
    NumberRecallApp(
      controller: controller,
      adService: adService,
      audioHaptic: audioHaptic,
    ),
  );
}

class NumberRecallApp extends StatefulWidget {
  final GameController controller;
  final AdService adService;
  final AudioHapticService audioHaptic;

  const NumberRecallApp({
    super.key,
    required this.controller,
    required this.adService,
    required this.audioHaptic,
  });

  @override
  State<NumberRecallApp> createState() => _NumberRecallAppState();
}

class _NumberRecallAppState extends State<NumberRecallApp> {
  @override
  void initState() {
    super.initState();
    // Initialize AdMob after the first frame so startup is fast and never blocked.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.adService.initialize();
    });
  }

  @override
  void dispose() {
    widget.adService.dispose();
    widget.audioHaptic.dispose();
    widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),
          themeMode: widget.controller.settings.themeMode,
          home: HomeScreen(
            controller: widget.controller,
            adService: widget.adService,
            audioHaptic: widget.audioHaptic,
          ),
        );
      },
    );
  }
}
