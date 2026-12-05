import 'package:flutter/material.dart';
import 'package:rive/rive.dart' as rive;

class Mascot extends StatefulWidget {
  const Mascot({super.key});

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> {
  late final rive.FileLoader fileLoader;

  @override
  void initState() {
    super.initState();

    fileLoader = rive.FileLoader.fromAsset(
      'assets/animations/mascot.riv',
      riveFactory: rive.Factory.rive,
    );
  }

  @override
  void dispose() {
    fileLoader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return rive.RiveWidgetBuilder(
      fileLoader: fileLoader,
      dataBind: rive.DataBind.auto(),
      builder: (context, state) {
        if (state is rive.RiveLoaded) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              state.viewModelInstance?.trigger('wave')?.trigger();
            },
            child: rive.RiveWidget(
              controller: state.controller,
              fit: rive.Fit.contain,
            ),
          );
        }

        if (state is rive.RiveFailed) {
          return const Center(child: Icon(Icons.error_outline));
        }

        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
