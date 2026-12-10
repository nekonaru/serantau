# Security Policy

## Supported versions

| Version | Supported |
|---------|-----------|
| 1.x | Yes |
| < 1.0.0 | No |

## Reporting a vulnerability

Please report vulnerabilities privately through a draft GitHub Security Advisory on this repository: https://github.com/nekonaru/serantau/security/advisories/new

Include the app version, Android version, device model, steps to reproduce, and the impact you observed. Do not open a public issue for an unpatched vulnerability and do not attach signing keys or passwords to a report.

## Scope notes

Serantau is an offline game with no account, server, ads, analytics, or in-app purchase. The areas most relevant to a report are the local save file handling, the Android export and signing pipeline, and any permission requested by the APK. Signing keys and passwords must never be committed to this repository.
