# Security policy

## Supported versions

Calendar Alarm has **no public release or supported-version commitment yet**. The source package declares `1.0.0+1` in `pubspec.yaml`; changelog entries describe development phases, not published releases. Once a release exists, this section should list the versions receiving fixes and their support period.

## Report a vulnerability privately

Do not disclose a vulnerability in a public issue, pull request, discussion, screenshot, or commit. GitHub private vulnerability reporting has **not been verified as enabled** for this private repository. GitHub documents it as a public-repository setting: maintainers must enable and verify the **Report a vulnerability** button when a public candidate is created, before announcing the release. If that feature is available, use it to send a concise report, reproduction steps with synthetic data, affected revision and Android version, impact, and any suggested fix. If it is unavailable, pause public disclosure until maintainers provide a verified private reporting channel. Do not post exploit details publicly to locate a contact method.

Maintainers should acknowledge private reports, assess severity and affected versions, prepare a fix in private when needed, and coordinate disclosure with the reporter after users can update. No response-time or bounty commitment is offered before a public release.

## Sensitive information

Use synthetic events in reports and tests. Remove titles, notes, device identifiers, access tokens, contact details, and private paths from logs or captures before sharing. Never paste signing keys or passwords into an issue or pull request. If a credential is exposed, revoke or rotate it; deleting a later commit does not remove it from Git history.

Production signing uses environment variables and a private keystore stored outside this repository. Keep signing material in a restricted secret store, grant it only to a dedicated release process, and do not add it to debug CI. Do not attach signed release artifacts to public vulnerability reports.

The [privacy document](PRIVACY.md) describes local data handling. The [asset inventory](ASSET_LICENSES.md) records unresolved redistribution rights; licensing questions can be raised in a public issue only when they contain no sensitive information.
