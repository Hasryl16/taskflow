import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/sync_bloc.dart';

class SyncStatusBanner extends StatelessWidget {
  const SyncStatusBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SyncBloc, SyncState>(
      builder: (ctx, state) {
        if (state is SyncOffline) {
          return MaterialBanner(
            content: Text('Offline - ${state.pendingCount} pending sync'),
            backgroundColor: Colors.orange.shade100,
            actions: [TextButton(onPressed: () => ctx.read<SyncBloc>().add(const SyncRequested()), child: const Text('Sync Now'))],
          );
        }
        if (state is Syncing) {
          return const LinearProgressIndicator();
        }
        return const SizedBox.shrink();
      },
    );
  }
}
