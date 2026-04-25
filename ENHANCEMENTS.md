# ENHANCEMENTS — hunt-suite (Sharon-Needles)

## Origin

This is an original Sharon-Needles tool — a unified bug bounty suite combining all 7 scanning orchestrators plus a shared library.

---

## Changes vs Initial Release

### 2026-04-24 — Cross-platform install.sh + README expansion + CLAUDE.md

**Added `install.sh`**

Single command installs all dependencies for all 7 tools in the suite:

| Platform | Package manager | Required | Optional |
|----------|----------------|---------|---------|
| Kali / Ubuntu / Parrot | apt | curl, dnsutils, nmap, jq, git, python3, go | httpx, nuclei, subfinder, katana, dalfox, ffuf, sqlmap, hydra, whatweb, wafw00f, gobuster |
| Arch / BlackArch | pacman | curl, bind, nmap, jq, git, python, go | httpx, nuclei, subfinder, katana, dalfox, ffuf, sqlmap, hydra, whatweb, wafw00f |
| Fedora / RHEL | dnf | curl, bind-utils, nmap, jq, git, python3, golang | Go-installed: httpx, nuclei, subfinder, dalfox, gau, trufflehog |
| macOS | Homebrew | curl, nmap, jq, git, python3, go, bash, coreutils | httpx, nuclei, subfinder, katana, ffuf, sqlmap, whatweb |

Symlinks all 7 orchestrators (`hunt`, `access`, `social`, `api`, `cache`, `cloud`, `cve`) to `/usr/local/bin/`.

**Expanded `README.md`** — added per-tool phase tables, platform install instructions, quick start examples for each tool, and output directory structure.

**Added `CLAUDE.md`** — full suite architecture reference, lib.sh shared function inventory, per-tool phase lists, integration points.
