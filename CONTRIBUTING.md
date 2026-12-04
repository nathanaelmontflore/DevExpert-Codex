# Contributing

Keep changes small and explain the expected outcome, the tests run and any compatibility limits. Keep the two README files aligned. Use synthetic data for examples and benchmarks. Submit only files intended for distribution.

Run `pwsh -NoProfile -File ./scripts/audit.ps1` and `pwsh -NoProfile -File ./tests/smoke.ps1` before proposing installer or profile changes. Both are local checks. Benchmark runs with a model require a separately agreed budget. Avoid making performance or savings claims without matched measurements.

Treat existing settings and instructions as user data. Preserve their bytes whenever possible and document the migration and recovery path for changes to managed files.
