```

BenchmarkDotNet v0.15.8, Linux Ubuntu 24.04.4 LTS (Noble Numbat)
Intel Xeon Processor 2.30GHz, 1 CPU, 4 logical and 4 physical cores
.NET SDK 10.0.103
  [Host]     : .NET 10.0.3 (10.0.3, 10.0.326.7603), X64 RyuJIT x86-64-v3
  Job-FGEKWY : .NET 10.0.3 (10.0.3, 10.0.326.7603), X64 RyuJIT x86-64-v3

IterationCount=3  LaunchCount=1  WarmupCount=1

```
| Method           | Mean     | Error    | StdDev  | Gen0   | Gen1   | Allocated |
|----------------- |---------:|---------:|--------:|-------:|-------:|----------:|
| AddStudentGrades | 115.2 μs | 12.11 μs | 0.66 μs | 0.7324 | 0.4883 |  19.61 KB |
