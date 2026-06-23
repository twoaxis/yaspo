import 'package:intl/intl.dart';
void main() {
  var d = DateTime.utc(2026, 6, 22, 13, 0, 0); // UTC
  print(d);
  print(DateFormat('MMM d, yyyy h:mm a').format(d));
  
  var dLocal = d.toLocal(); // Local
  print(dLocal);
  print(DateFormat('MMM d, yyyy h:mm a').format(dLocal));
}
