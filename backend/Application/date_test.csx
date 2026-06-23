var d1 = new DateTime(2026, 6, 22, 13, 0, 0, DateTimeKind.Unspecified);
Console.WriteLine(d1.ToUniversalTime().ToString("o"));

var d2 = DateTime.SpecifyKind(d1, DateTimeKind.Utc);
Console.WriteLine(d2.ToUniversalTime().ToString("o"));
