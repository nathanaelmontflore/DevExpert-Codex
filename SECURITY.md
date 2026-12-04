# Security

Report a suspected issue privately to the repository maintainers through an existing trusted channel. Include the version and a minimal synthetic reproduction. Keep credentials, account identifiers, session journals, personal paths and production data out of reports.

The scripts install only repository guidance, role files and a named profile. They do not download dependencies, change permissions, or read authentication files. Treat instruction files from any repository as executable guidance and review them before applying them to a global Codex home. Use a disposable Codex home to evaluate changes.

Installation and restoration use exact file hashes and reject filesystem links along managed paths. Keep unrelated Codex sessions from editing the same files during an operation. Backups and recovery records live outside the repository in the selected Codex home. Treat those backups as private.
