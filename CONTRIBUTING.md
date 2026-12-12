# Contributing to meta-onion

Thank you for contributing to meta-onion, a real Tor v3 `.onion` hidden service orchestration system.

## How to contribute

1. Fork the repository at https://github.com/mwakidenis1/Meta-Onion.git
2. Create a feature or tweak branch from `main`
3. Make your changes following the repository conventions
4. Run `bash tests/smoke-check.sh` to verify end-to-end integrity
5. Open a pull request describing your changes clearly

## Security rules

🚫 Keep real keys, credentials, private lab artifacts, `.env` files, hidden service keys, and `.onion` hostnames out of all commits.

🔒 All services must bind to `127.0.0.1` only. Never introduce clearnet exposure.

⚖️ This project is strictly for educational purpose and authorized local lab testing. Commercial deployment, unauthorized network activity, or malicious use is prohibited.

## Commit conventions

Use conventional commit prefixes (`feat:`, `build:`, `refactor:`, `chore:`, `test:`, `docs:`) and alternate prefixes across consecutive commits. Do not repeat the same prefix twice in a row.

## License

Strict Educational & Non-Commercial Restriction applies to all contributions.