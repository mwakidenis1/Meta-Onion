# 🧅 meta-onion

⚡ A blunt, no-nonsense dark web replica and onion routing mod kit built for local testing, lab work, and hidden-service experimentation without the usual bloat.

> ⚠️ **Disclaimer:** This project is strictly for educational purpose. Use with caution—the owner of the website or repository is not responsible for any misuse of the app. You are responsible for your own actions.

## 🔍 Overview

`meta-onion` sets up a dark web / `.onion` environment locally or over a real Tor hidden service for testing layouts, routing behavior, and services. It skips hand-holding and keeps the setup direct.

## 🚀 Features

* **🕸️ Dark web / `.onion` workflow:** Spin up local or `.onion`-routed sites, directories, and service templates for lab work and hidden-service testing.
* **🛠️ No-fluff mods & tweaks:** Apply blunt configuration presets and scripts without heavy frameworks or noisy wrappers.
* **🧪 Local-first testing:** Run and verify everything locally before wiring up a hidden service endpoint.

## ⚡ Quick Start

```bash
git clone https://github.com/mwakidenis1/meta-onion.git
cd meta-onion
cp config/replica.env.example .env
bash scripts/start-local.sh
```

👀 Inspect the templates, pages, and scripts in the repository before running them in your lab environment.

## 📁 Repository Structure

Plaintext
```
meta-onion/
├── .gitignore
├── README.md
├── LICENSE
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
│       └── minimal-replica.json
├── scripts/
│   ├── start-local.sh
│   ├── check-onion.sh
│   └── reset-lab.sh
└── tests/
    └── smoke-check.sh
```

## 🧩 Key Directories

**⚙️ config/:** Sample torrc, web server configs, and `.env.example` templates using placeholders rather than real secrets or live hidden service keys.

**🖥️ replica/:** Dark web front-end pages, directory data, stylesheets, and client scripts for lab testing.

**🤖 ai/:** Prompt templates (`prompts/`) and sample datasets (`fixtures/`) used to populate or test nodes and feeds.

**🔧 mods/:** Modular configuration tweaks (`tweaks/`) and presets (`presets/`) that layer changes on top of the base setup.

**📜 scripts/:** Helper scripts to start the local lab, check `.onion` or local health, and reset lab state.

**✅ tests/:** Lightweight smoke checks to verify local services and expected routes.

## 🛡️ Operational Notes & Responsibility

🔒 Keep services isolated: Bind local test servers to `127.0.0.1` or a Unix socket so endpoints stay contained during local runs.

🔑 Protect hidden service keys: When wiring up a `.onion` endpoint via `HiddenServiceDir`, back up private keys safely and never commit keys, `.env` files, or secrets to Git.

🌐 Verify in Tor Browser: Test `.onion` routes inside Tor Browser when running over Tor.

⚖️ Educational use & accountability: Built strictly for educational purpose. Use with caution—the owner of the website or repository is not responsible for any misuse of the app, and you are responsible for your own actions.

## 🗺️ Roadmap / Status

🚧 Active lab work in early iteration. Expect rough edges, blunt defaults, and breaking changes as the project evolves.

## 🤝 Contributing

🍴 Fork the repository and create a feature or tweak branch.

🚫 Keep real keys, credentials, and private lab artifacts out of commits.

🧪 Run `bash tests/smoke-check.sh` and describe your changes clearly in your pull request.

## 🔒 License

🔒 Strict Educational & Non-Commercial Restriction: This software and all associated templates, scripts, and fixtures are provided strictly for educational purpose and authorized local lab testing only. Commercial deployment, unauthorized network activity, or malicious use is strictly prohibited without explicit written permission from the author. Use with caution—the owner of the website or repository is not responsible for any misuse of the app, and you are responsible for your own actions.