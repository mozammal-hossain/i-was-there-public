import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../dashboard/bloc/dashboard_bloc.dart';
import '../../dashboard/bloc/dashboard_event.dart';

/// Dispatches greeting checks when the Places tab mounts and when the app resumes.
class PlacesGreetingLifecycle extends StatefulWidget {
  const PlacesGreetingLifecycle({super.key, required this.child});

  final Widget child;

  @override
  State<PlacesGreetingLifecycle> createState() =>
      _PlacesGreetingLifecycleState();
}

class _PlacesGreetingLifecycleState extends State<PlacesGreetingLifecycle>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DashboardBloc>().add(DashboardGreetingCheckRequested());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      context.read<DashboardBloc>().add(DashboardGreetingCheckRequested());
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
