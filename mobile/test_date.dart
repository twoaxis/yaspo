void main() {
  var s = "2026-06-22T16:25:42+03:00Z";
  try {
    print(DateTime.parse(s));
  } catch (e) {
    print(e);
  }
}
