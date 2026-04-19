import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../../../core/di/injection_container.dart';
import '../../../../qr/presentation/bloc/qr_scan_bloc.dart';
import '../../bloc/employee_task/employee_task_bloc.dart';
import 'task_completion_page.dart';

class QRScannerPage extends StatelessWidget {
  const QRScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<QRScanBloc>()..add(const StartScan()),
      child: const _QRScannerView(),
    );
  }
}

class _QRScannerView extends StatefulWidget {
  const _QRScannerView();
  @override State<_QRScannerView> createState() => _QRScannerViewState();
}

class _QRScannerViewState extends State<_QRScannerView> {
  final _controller = MobileScannerController();
  final _manualCtrl = TextEditingController();

  @override
  void dispose() { _controller.dispose(); _manualCtrl.dispose(); super.dispose(); }

  void _showManualEntry(BuildContext context) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Enter Task Code'),
      content: TextField(controller: _manualCtrl, decoration: const InputDecoration(hintText: 'Paste task QR code here')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () {
          if (_manualCtrl.text.isNotEmpty) {
            context.read<QRScanBloc>().add(ManualCodeEntered(_manualCtrl.text.trim()));
          }
          Navigator.pop(ctx);
        }, child: const Text('Validate')),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Task QR'),
        actions: [
          IconButton(icon: const Icon(Icons.flash_on), onPressed: () => _controller.toggleTorch()),
          IconButton(icon: const Icon(Icons.keyboard), onPressed: () => _showManualEntry(context)),
        ],
      ),
      body: BlocConsumer<QRScanBloc, QRScanState>(
        listener: (ctx, state) {
          if (state is QRValidated) {
            Navigator.pushReplacement(ctx, MaterialPageRoute(builder: (_) => BlocProvider.value(
              value: ctx.read<EmployeeTaskBloc>(),
              child: TaskCompletionPage(task: state.task),
            )));
          }
          if (state is QRInvalid) {
            ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(state.reason), backgroundColor: Colors.red));
            ctx.read<QRScanBloc>().add(const StartScan());
          }
        },
        builder: (ctx, state) {
          if (state is QRValidating) return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [CircularProgressIndicator(), SizedBox(height: 16), Text('Validating...')]));
          return Stack(children: [
            MobileScanner(controller: _controller, onDetect: (capture) {
              final barcode = capture.barcodes.firstOrNull;
              if (barcode?.rawValue != null) ctx.read<QRScanBloc>().add(CodeScanned(barcode!.rawValue!));
            }),
            Align(alignment: Alignment.center, child: Container(
              width: 250, height: 250,
              decoration: BoxDecoration(border: Border.all(color: Colors.white, width: 2), borderRadius: BorderRadius.circular(12)),
            )),
            Align(alignment: Alignment.bottomCenter, child: Padding(
              padding: const EdgeInsets.only(bottom: 32),
              child: ElevatedButton.icon(onPressed: () => _showManualEntry(context), icon: const Icon(Icons.keyboard), label: const Text('Enter code manually')),
            )),
          ]);
        },
      ),
    );
  }
}
