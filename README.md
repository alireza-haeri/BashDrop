# BashDrop

BashDrop is a minimal, educational HTTP file upload server implemented with Bash and socat. It's meant for learning and experimentation — not production use.

## Features

- Serves a simple file upload page (`web/index.html`) for browser uploads.
- Accepts `multipart/form-data` POST requests to `/upload` and saves uploaded files to `runtime/uploads`.
- Ensures uploaded filenames are unique by appending ` (n)` when collisions occur.

## Requirements

- Bash (POSIX-compatible shell)
- socat
- Perl (used for binary-safe extraction of multipart content)

On Debian/Ubuntu, install with:

```bash
sudo apt update && sudo apt install -y socat perl
```

## Quick Start

1. Start the server (recommended):

```bash
# Run the packaged executable from the repository root
bin/bashdrop serve
```

You can also run the server directly with the script:

```bash
bash scripts/serve.sh
```

The server listens on port `8090` by default (see `core/config.sh`).

### Install system-wide (optional)

To make `bashdrop` available on your PATH:

```bash
sudo cp bin/bashdrop /usr/local/bin/bashdrop
sudo chmod +x /usr/local/bin/bashdrop
# then run
bashdrop serve
```

2. Upload a file from your browser:

- Open `http://localhost:8090` in a browser, choose a file, and click "Upload". The server response will include the saved filename.

3. Or use curl:

```bash
curl -F "file=@/path/to/yourfile.txt" http://localhost:8090/upload
# Expected response: "File uploaded: yourfile.txt"
```

4. Check saved files in:

```
runtime/uploads/
```

## Notes & Limitations

- This project is intentionally simple and lacks security hardening. Do NOT expose it on untrusted networks.
- Multipart parsing is implemented in a minimal, pragmatic way (Perl is used to extract file content). This approach is sufficient for learning, but not robust for all edge cases.

## Development

- To add tests or more features (e.g., authentication, logging to file), fork this repo and open a PR.

## License

MIT
