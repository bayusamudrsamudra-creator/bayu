import 'package:blue_thermal_printer/blue_thermal_printer.dart';

class PrinterService {
  final BlueThermalPrinter printer = BlueThermalPrinter.instance;

  Future<void> cetakStruk() async {
    bool? isConnected = await printer.isConnected;

    if (isConnected == true) {
      printer.printNewLine();
      printer.printCustom("PinjamYukk", 3,1);
      printer.printCustom("Jl.Bayu", 1,1);

      printer.printLeftRight("Tanggal","10-02-2026" , 1);
      printer.printLeftRight("Kasir", "Petugas",1);

      printer.printLeftRight("Laptop", "1 x 1000.000",1);
      printer.printLeftRight("Mouse", "2 x 100.000", 1);

      printer.printLeftRight("Total", "1200.000", 1);

      printer.printNewLine();
      printer.printCustom("TerimaKasih", 1,1);
      printer.paperCut();
    }
  }
}
