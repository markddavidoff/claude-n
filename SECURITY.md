# Security Policy

claude-n launches Claude Code under isolated per-account config directories. It
never reads, writes, or transmits your Claude credentials itself — isolation is
`CLAUDE_CONFIG_DIR` only — but the shell hook it installs runs from zsh's
`command_not_found_handler` on every unresolved command, so security reports are
welcome.

## Supported versions

claude-n is pre-1.0, so fixes land on the current `0.x` line. Only the latest
release is supported.

| Version | Supported |
|---------|-----------|
| 0.1.x   | Yes       |
| < 0.1   | No        |

## Reporting a vulnerability

Open a private security advisory at
https://github.com/markddavidoff/claude-n/security/advisories/new. Do not report
security issues through a public issue or pull request.

Include:

- A description of the vulnerability and its impact.
- Steps to reproduce it.
- The affected version(s) and your OS and zsh version.

## What to expect

- Acknowledgement within about five business days — best effort, as this is a
  solo-maintained project.
- A fix or a mitigation plan once the issue is confirmed.
- Credit in the release notes, if you'd like it.
