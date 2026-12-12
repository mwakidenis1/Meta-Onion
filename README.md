# 🧅 meta-onion

⚡ A real Tor v3 `.onion` hidden service orchestration, routing, and hardening system built for local testing, lab work, and hidden-service deployment without the usual bloat.

> ⚠️ **Disclaimer:** This project is strictly for educational purpose. Use with caution—the owner of the website or repository is not responsible for any misuse of the app. You are responsible for your own actions.

## 🔍 Overview

`meta-onion` provisions a production-ready Tor v3 hidden service backed by Nginx, with loopback-only binding, security header hardening, live `.onion` address discovery, and end-to-end verification. It supports both staging (local pre-flight) and live hidden service deployment modes.

## 🚀 Features

* **🕸️ Real Tor v3 hidden service:** Full `HiddenServiceVersion 3`, `HiddenServiceDir`, `HiddenServicePort`, `SafeLogging`, and `CookieAuthentication` directives for live `.onion` provisioning.
* **🔒 Loopback-only binding:** Nginx strictly bound to `127.0.0.1:8080` to prevent clearnet IP leaks; server tokens disabled.
* **🛡️ Security header hardening:** CSP, `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: no-referrer`, `Permissions-Policy` disabling sensors/camera/mic/geolocation, and `Onion-Location` advertisement.
* **🧪 Staging and live modes:** `DEPLOY_MODE=staging` for local pre-flight testing; `DEPLOY_MODE=onion` for live Tor hidden service deployment.
* **📋 Live directory routing:** `/directory.json` and `/api/directory` endpoints serve registered service routes with runtime `.onion` address population.
* **🔍 Health and leak verification:** Scripts validate loopback binding, Tor SOCKS5 reachability, security headers, and live `.onion` resolution via `curl --socks5-hostname`.

## 📁 Repository Structure

Plaintext
```
meta-onion/
├── .gitignore
├── CITATION.cff
├── CONTRIBUTING.md
├── LICENSE
├── README.md
├── SECURITY.md
├── USER_GUIDE.md
├── config/
│   ├── torrc.sample
│   ├── nginx-onion.conf.sample
│   └── replica.env.example
├── replica/
│   ├── index.html
│   ├── directory.json
│   ├── assets/
│   │   ├── style.css
│   │   └── app.js
│   └── pages/
│       └── status.html
├── ai/
│   ├── prompts/
│   │   └── replica-node.md
│   └── fixtures/
│       └── sample-feeds.json
├── mods/
│   ├── tweaks/
│   │   └── harden-headers.conf
│   └── presets/
│       ├── minimal-replica.json
│       └── onion-live.json
├── scripts/
│   ├── start-local.sh
│   ├── deploy-onion.sh
│   ├── check-onion.sh
│   └── reset-lab.sh
└── tests/
    └── smoke-check.sh
```

## ⚡ Quick Start

### Staging mode (local pre-flight)

```bash
git clone https://github.com/mwakidenis1/Meta-Onion.git
cd meta-onion
cp config/replica.env.example config/replica.env
# Edit config/replica.env: set DEPLOY_MODE=staging
bash scripts/start-local.sh
```

### Live Tor v3 hidden service deployment

```bash
cp config/replica.env.example config/replica.env
# Edit config/replica.env:
#   DEPLOY_MODE=onion
#   ACTIVE_PRESET=onion-live
#   TOR_HS_DIR=/var/lib/tor/meta-onion/
bash scripts/deploy-onion.sh
bash scripts/check-onion.sh
```

👀 Inspect all templates, scripts, and configurations before running them in your lab environment.

## 🚫 Deployment Notice

This project is designed for **local Tor hidden service deployment only** — not for Vercel, Netlify, GitHub Pages, or any clearnet host. It requires Nginx + Tor running locally on `127.0.0.1:8080`. Deploying to Vercel will fail with a 404 because the project structure is not a Vercel-compatible web app.

**Requirements:** Linux (recommended), Tor, Nginx, curl

**To run locally:**

Open the home page directly in your browser:
```
file:///C:/Users/Denis/Desktop/meta%20onion/replica/index.html
```

Or serve via local HTTP server (Git Bash):
```bash
"C:\Program Files\Git\bin\bash.exe" -lc "cd '/c/Users/Denis/Desktop/meta onion' && bash scripts/start-local.sh"
```
Then visit `http://127.0.0.1:8080`

Do **not** deploy this to Vercel — it's a local lab/testing kit for `.onion` hidden services.

## 🧩 Key Directories

**⚙️ config/:** Real Tor v3 `torrc.sample`, Nginx hidden service `nginx-onion.conf.sample`, and `replica.env.example` with operational variables (`TOR_HS_DIR`, `ONION_BIND_HOST`, `DEPLOY_MODE`, `ACTIVE_PRESET`).

**🖥️ replica/:** Live `.onion` hidden service node portal, status dashboard, stylesheets, client telemetry, and service directory.

**🤖 ai/:** Operational node prompt templates and structured feed fixtures for directory entry and service manifest generation.

**🔧 mods/:** Tor-safe security header tweaks and deployment presets (`minimal-replica.json` for staging, `onion-live.json` for live hidden service).

**📜 scripts:** `start-local.sh` (staging), `deploy-onion.sh` (live Tor + Nginx), `check-onion.sh` (health and leak verification), `reset-lab.sh` (safe runtime cleanup).

**✅ tests/:** End-to-end verification of config syntax, security headers, loopback binding, JSON validity, and clearnet leak prevention.

## 🛡️ Operational Notes & Responsibility

🔒 Keep services isolated: Bind all services to `127.0.0.1` only. Never expose Nginx or Tor control ports to clearnet interfaces.

🔑 Protect hidden service keys: When wiring up a `.onion` endpoint via `HiddenServiceDir`, back up private keys safely and never commit keys, `.env` files, or secrets to Git.

🌐 Verify in Tor Browser: Test `.onion` routes inside Tor Browser when running over Tor.

⚖️ Educational use & accountability: Built strictly for educational purpose. Use with caution—the owner of the website or repository is not responsible for any misuse of the app, and you are responsible for your own actions.

## 🗺️ Roadmap / Status

🚧 Active development. Tor v3 hidden service orchestration, Nginx hardening, and leak verification implemented. Expect breaking changes as the system evolves.

## 🤝 Contributing

🍴 Fork the repository and create a feature or tweak branch.

🚫 Keep real keys, credentials, and private lab artifacts out of commits.

🧪 Run `bash tests/smoke-check.sh` and describe your changes clearly in your pull request.

See [CONTRIBUTING.md](CONTRIBUTING.md) for detailed contribution guidelines.

## 🔒 License

🔒 Strict Educational & Non-Commercial Restriction: This software and all associated templates, scripts, and fixtures are provided strictly for educational purpose and authorized local lab testing only. Commercial deployment, unauthorized network activity, or malicious use is strictly prohibited without explicit written permission from the author. Use with caution—the owner of the website or repository is not responsible for any misuse of the app, and you are responsible for your own actions.