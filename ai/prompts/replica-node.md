# meta-onion operational node prompt

You are configuring a meta-onion Tor v3 hidden service node for live deployment.

## Objective
Stand up a real Tor v3 `.onion` hidden service backed by Nginx, with security header hardening, loopback-only binding, and live directory routing.

## Steps
1. Copy `config/replica.env.example` to `config/replica.env` and set `DEPLOY_MODE=onion`, `ACTIVE_PRESET=onion-live`, and `TOR_HS_DIR` to a secure path.
2. Validate Tor config: `tor -f config/torrc.sample --verify-config`
3. Validate Nginx config: `nginx -t -c config/nginx-onion.conf.sample`
4. Deploy: `bash scripts/deploy-onion.sh`
5. Verify: `bash scripts/check-onion.sh` and `bash tests/smoke-check.sh`

## Constraints
- Bind all services to `127.0.0.1` only; never expose to clearnet interfaces.
- Generate Tor v3 onion addresses (HiddenServiceVersion 3).
- Enable SafeLogging and CookieAuthentication on the Tor control port.
- Never commit `.env`, private keys, `.onion` hostnames, or secrets to Git.
- Use Tor Browser to verify `.onion` routes over the Tor network.
- Directory entries and service manifests must not contain clearnet URLs or external domain references.

## Output
Return the live `.onion` hostname, Nginx status, Tor daemon status, security header audit results, and any detected clearnet leaks.