# meta-onion replica node prompt

You are configuring a meta-onion replica node for local lab testing.

## Objective
Set up a minimal `.onion`-style replica service for testing layouts, routing, and hidden-service behavior.

## Steps
1. Copy `config/replica.env.example` to `config/replica.env` and fill in local values.
2. Start the local lab with `bash scripts/start-local.sh`.
3. Verify routes in a browser bound to `127.0.0.1`.
4. (Optional) Wire up a real Tor hidden service using `config/torrc.sample`.

## Constraints
- Bind test servers to `127.0.0.1` or a Unix socket only.
- Never commit `.env` files, private keys, or secrets to Git.
- Use Tor Browser to verify `.onion` routes over Tor.

## Output
Return the lab status and any observed routes.