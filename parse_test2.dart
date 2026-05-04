void main() {
  var s = "2024-05-19T10:00:00Z";
  var dt = DateTime.parse(s);
  print(dt.isUtc);
  print(dt);
}
