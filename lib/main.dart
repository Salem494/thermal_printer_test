import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:path_provider/path_provider.dart';
import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:pdf_image_renderer/pdf_image_renderer.dart';
import 'package:printing/printing.dart';


void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: PdfPrinterPage());
  }
}



class PdfPrinterPage extends StatefulWidget {
  const PdfPrinterPage({super.key});
  @override
  State<PdfPrinterPage> createState() => _PdfPrinterPageState();
}

class _PdfPrinterPageState extends State<PdfPrinterPage> {
  final bluetooth = BlueThermalPrinter.instance;
  List<BluetoothDevice> devices = [];

  @override
  void initState() {
    super.initState();
    _getDevices();
  }

  Future<void> _getDevices() async {
    final availableDevices = await bluetooth.getBondedDevices();
    setState(() {
      devices = availableDevices;
    });
  }

  Future<Uint8List> _createPdfFile() async {
    final pdf = pw.Document();
    final arabicFont = await PdfGoogleFonts.amiriRegular();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80.copyWith(width: 550,height: 300),
        build: (pw.Context context) {
          return pw.Container(
            color: PdfColor.fromInt(0xFFFFFFFF),
            child: pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Row(
                    children: [
                      pw.Text("فاتورة رقم 3",style: pw.TextStyle(font: arabicFont,fontSize: 25)),
                      pw.Text("العميل: سالم", style: pw.TextStyle(font: arabicFont,fontSize: 25)),
                      pw.Text("الرقم: #123456", style: pw.TextStyle(font: arabicFont,fontSize: 25)),
                    ]
                  ),
                  pw.SizedBox(height: 5),
                  pw.Divider(),
                  pw.Text("المنتجات:", style: pw.TextStyle(font: arabicFont,fontSize: 25)),
                  pw.Text("- تونة: 2 × 10 ريال", style: pw.TextStyle(font: arabicFont,fontSize: 25)),
                  pw.Text("- بيض: 1 × 6 ريال", style: pw.TextStyle(font: arabicFont,fontSize: 25)),
                  pw.SizedBox(height: 5),
                  pw.Divider(),
                  pw.Text("شكراً لتعاملكم معنا!", style: pw.TextStyle(font: arabicFont,fontSize: 25)),
                  pw.SizedBox(height: 5),
                ],
              ),
            )
          );
        },
      ),
    );

    final dir = await getTemporaryDirectory();
    final file = File("${dir.path}/invoice.pdf");

    await file.writeAsBytes(await pdf.save());
    final byte = await pdf.save();

    print(" [path] ------------- $byte");
    return byte;
  }

  Future<List<Uint8List>> convertPdfToImages(Uint8List pdfBytes) async {
    final images = <Uint8List>[];

    final pages = await Printing.raster(
      pdfBytes,
      dpi: 50,
    );

    await for (final page in pages) {
      final img = await page.toPng();
      images.add(img);
    }

    return images;
  }

  Future<void> _printPdf() async {
    if ((await bluetooth.isConnected) ?? false) {
      final pdfFile = await _createPdfFile();
      final imageBytes = await convertPdfToImages(pdfFile);
      if (imageBytes.isNotEmpty) {
        final imageToPrint = imageBytes.first;
        await Future.delayed(Duration(milliseconds: 100));
        bluetooth.printImageBytes(imageToPrint);
        // await bluetooth.printNewLine();
        // await bluetooth.printCustom("اختبار الطابعة", 2, 1);
        await bluetooth.printNewLine();
        await bluetooth.paperCut();
      } else {
        print("فشل في تحويل PDF إلى صورة");
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("الطابعة غير متصلة")),
      );
    }
  }
  void _connectToPrinter(BluetoothDevice device) {
    bluetooth.connect(device);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("طابعة حرارية")),
      body: Column(
        children: [
          const SizedBox(height: 20),
          const Text("اختر طابعة بلوتوث:"),
          ...devices.map((d) => ListTile(
              title: Text(d.name ?? ""),
              subtitle: Text(d.address ?? ""),
              onTap: () => _connectToPrinter(d),
            ),
          ),
          ElevatedButton(
            onPressed: _printPdf,
            child: const Text("طباعة الفاتورة"),
          ),
        ],
      ),
    );
  }
}





// import 'package:flutter/material.dart';
// import 'dart:async';
// import 'package:blue_thermal_printer/blue_thermal_printer.dart';
// import 'package:flutter/services.dart';
// import 'package:bidi/bidi.dart' as bi;
//
//
// void main() => runApp(new MyApp());
// class MyApp extends StatefulWidget {
//   @override
//   _MyAppState createState() => _MyAppState();
// }
//
// class _MyAppState extends State<MyApp> {
//   BlueThermalPrinter bluetooth = BlueThermalPrinter.instance;
//   List<BluetoothDevice> _devices = [];
//   BluetoothDevice? _device;
//   bool _connected = false;
//
//   @override
//   void initState() {
//     super.initState();
//     initPlatformState();
//   }
//
//   Future<void> initPlatformState() async {
//     List<BluetoothDevice> devices = [];
//     try {
//       devices = await bluetooth.getBondedDevices();
//     } on PlatformException {}
//
//     bluetooth.onStateChanged().listen((state) {
//       switch (state) {
//         case BlueThermalPrinter.CONNECTED:
//           setState(() {
//             _connected = true;
//           });
//           break;
//         case BlueThermalPrinter.DISCONNECTED:
//           setState(() {
//             _connected = false;
//           });
//           break;
//         default:
//           break;
//       }
//     });
//
//     if (!mounted) return;
//     setState(() {
//       _devices = devices;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: Scaffold(
//         appBar: AppBar(
//           title: Text('Blue Thermal Printer'),
//         ),
//         body: Container(
//           child: Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: ListView(
//               children: <Widget>[
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   mainAxisAlignment: MainAxisAlignment.start,
//                   children: <Widget>[
//                     SizedBox(width: 10),
//                     Text('Device:', style: TextStyle(fontWeight: FontWeight.bold)),
//                     SizedBox(width: 30),
//                     Expanded(
//                       child: DropdownButton<BluetoothDevice>(
//                         items: _getDeviceItems(),
//                         onChanged: (BluetoothDevice? value) => setState(() => _device = value),
//                         value: _device,
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: 10),
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: <Widget>[
//                     ElevatedButton(
//                       style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
//                       onPressed: initPlatformState,
//                       child: Text('Refresh', style: TextStyle(color: Colors.white)),
//                     ),
//                     SizedBox(width: 20),
//                     ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                           backgroundColor: _connected ? Colors.red : Colors.green),
//                       onPressed: _connected ? _disconnect : _connect,
//                       child: Text(
//                         _connected ? 'Disconnect' : 'Connect',
//                         style: TextStyle(color: Colors.white),
//                       ),
//                     ),
//                   ],
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.only(left: 10.0, right: 10.0, top: 50),
//                   child: ElevatedButton(
//                     style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
//                     onPressed: () {
//                       print("printtttt");
//                       TestPrint().sample();
//                     },
//                     child: Text('PRINT TEST', style: TextStyle(color: Colors.white)),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   List<DropdownMenuItem<BluetoothDevice>> _getDeviceItems() {
//     List<DropdownMenuItem<BluetoothDevice>> items = [];
//     if (_devices.isEmpty) {
//       items.add(DropdownMenuItem(child: Text('NONE')));
//     } else {
//       _devices.forEach((device) {
//         items.add(DropdownMenuItem(value: device, child: Text(device.name ?? "")));
//       });
//     }
//     return items;
//   }
//
//   void _connect() {
//     if (_device != null) {
//       bluetooth.connect(_device!).then((_) {
//         print("Connected to the device.");
//         setState(() => _connected = true);
//       }).catchError((error) {
//         setState(() => _connected = false);
//         print("Error connecting: $error");
//       });
//     } else {
//       show('No device selected.');
//     }
//   }
//
//   void _disconnect() {
//     bluetooth.disconnect().then((_) {
//       setState(() => _connected = false);
//       print("Disconnected from the device.");
//     }).catchError((error) {
//       setState(() => _connected = false);
//       print("Error disconnecting: $error");
//     });
//   }
//
//   Future show(String message, {Duration duration = const Duration(seconds: 3)}) async {
//     await Future.delayed(Duration(milliseconds: 100));
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(message, style: TextStyle(color: Colors.white)), duration: duration),
//     );
//   }
// }
//
//
// class TestPrint {
//
//   BlueThermalPrinter bluetooth = BlueThermalPrinter.instance;
//     String formatArabicText(String text) {
//       final format = bi.logicalToVisual(text);
//       return String.fromCharCodes(format);
//   }
//
//   sample() async {
//     bluetooth.isConnected.then((isConnected) {
//       print(isConnected);
//       if (isConnected!) {
//         bluetooth.printNewLine();
//         bluetooth.printCustom(formatArabicText("مرحبا بك ياكبي "), 3, 1, charset: "11",); // حجم 3، توسيط
//         bluetooth.printNewLine();
//         bluetooth.printCustom("سالم2", 2, 1);
//         bluetooth.printNewLine();
//         bluetooth.printCustom("سالم", 1, 1);
//         bluetooth.printNewLine();
//         bluetooth.printCustom("سالم", 1, 1);
//         bluetooth.printNewLine();
//         bluetooth.print4Column("test0", "test1", "test2", "test3", 15);
//         bluetooth.printNewLine();
//         bluetooth.printNewLine();
//         bluetooth.paperCut();
//       }
//     });
//   }
// }



