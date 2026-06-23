void main() {
  var d1 = DateTime.utc(2026, 6, 22, 13, 0, 0); // UTC
  var d2 = d1.toLocal(); // Local
  print(d1.difference(d2));
}
