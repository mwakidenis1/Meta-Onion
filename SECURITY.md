# Security Policy

## Supported versions

| Version | Supported |
|---------|-----------|
| 1.0.x   | ✅        |

## Reporting a vulnerability

Security vulnerabilities should be reported privately to the repository owner. Do not disclose security issues in public issues or pull requests.

## Security posture

meta-onion is designed for Tor v3 hidden service deployment with the following security properties:

- Nginx bound strictly to `127.0.0.1:8080` (no clearnet exposure)
- `server_tokens off` to hide server identity
- `Content-Security-Policy` restricting external resource loading
- `X-Frame-Options: DENY` to prevent clickjacking
- `Referrer-Policy: no-referrer` to prevent referrer leakage
- `Permissions-Policy` disabling geolocation, microphone, camera, and sensors
- `Onion-Location` header for Tor Browser auto-redirection
- Tor `SafeLogging 1` to redact sensitive log data
- Tor `CookieAuthentication 1` for control port access
- Tor `PublishServerDescriptor 0` to keep the service unlisted

## Responsible use

This project is strictly for educational purpose and authorized local lab testing. The owner is not responsible for any misuse. You are responsible for your own actions.