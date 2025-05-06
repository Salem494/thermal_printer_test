// import 'package:esc_pos_utils/esc_pos_utils.dart';
//
//
// Future<Ticket> buildExampleTicket() async {
//   final profile = await CapabilityProfile.load();
//   final ticket = Tick(PaperSize.mm80, profile);
//
//   ticket.text('فاتورة تجريبية',
//       styles: PosStyles(
//         align: PosAlign.center,
//         bold: true,
//         height: PosTextSize.size2,
//         width: PosTextSize.size2,
//       ),
//       linesAfter: 1);
//
//   ticket.text('اسم العميل: سالم');
//   ticket.text('العنصر: منتج 1');
//   ticket.text('السعر: 50 ر.س');
//
//   ticket.feed(2);
//   ticket.cut();
//
//   return ticket;
// }
