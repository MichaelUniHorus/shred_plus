# Contributing to shred_plus

Thank you for your interest in contributing.

## How to Contribute

1. Fork the repository.
2. Create a branch matching the change type. Naming options:

   **Option A — auto-numbered (recommended for tracking):**
   ```sh
   ./branch-name.sh bugfix
   # Output: bugfix-042
   git checkout -b bugfix-042
   ```

   **Option B — descriptive name:**
   ```sh
   git checkout -b bugfix-wrong-time-eta
   ```

   Prefix reference:
   | Type | Prefix |
   |------|--------|
   | Bug fix | `bugfix` |
   | New feature | `feature` |
   | Documentation | `docs` |
   | Breaking / critical | `alarm-asap` |
3. Make your changes.
4. Run `bash -n shred-dir.sh` to check for syntax errors.
5. Commit with a clear message.
6. Push to your fork and open a pull request.

## Code Style

- Follow existing bash conventions.
- Keep messages bilingual (Russian and English) where applicable.
- Document new flags or behavior in README.md.

## Reporting Issues

When reporting bugs, please include:

- Your operating system and version.
- Bash version (`bash --version`).
- Steps to reproduce.
- Expected vs actual behavior.

## Security Issues

Please do not open public issues for security vulnerabilities. See
[SECURITY.md](SECURITY.md) for reporting instructions.