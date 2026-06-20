```

BenchmarkDotNet v0.15.8, Linux Ubuntu 24.04.4 LTS (Noble Numbat)
Intel Xeon Processor 2.30GHz, 1 CPU, 4 logical and 4 physical cores
.NET SDK 10.0.103
  [Host]     : .NET 10.0.3 (10.0.3, 10.0.326.7603), X64 RyuJIT x86-64-v3
  DefaultJob : .NET 10.0.3 (10.0.3, 10.0.326.7603), X64 RyuJIT x86-64-v3


```
| Method         | AssignmentCount | Mean      | Error    | StdDev   |
|--------------- |---------------- |----------:|---------:|---------:|
| **GetAssignments** | **10**              |  **11.47 μs** | **0.206 μs** | **0.183 μs** |
| **GetAssignments** | **100**             |  **22.90 μs** | **0.444 μs** | **0.476 μs** |
| **GetAssignments** | **1000**            | **139.30 μs** | **1.183 μs** | **1.107 μs** |
