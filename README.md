# Hunt Suite — Bug Bounty Automation Suite

A collection of seven modular, orchestrated bug bounty hunting tools sharing a common library, phase-tracking engine, and output format. Designed for Bugcrowd and HackerOne researchers.

---

## Tools

| Tool | Phases | What It Does |
|------|--------|-------------|
| **hunt** | 23 | Full-spectrum bug bounty pipeline: recon → WAF bypass → nuclei → secrets → XSS → SQLi → SSRF → redirect → admin hunt → JWT/IDOR/race condition/SSTI/path traversal/deserialization → report |
| **access** | 11 | Access control & discovery: fingerprint → content discovery → API endpoints → backup/config files → vhost brute → 403 bypass → default creds → param mining → method tampering → login spray → misconfig probe |
| **social** | 10 | Social engineering surface: surface mapping → email security (SPF/DKIM/DMARC) → clickjacking → open redirect → content spoofing → reverse tabnabbing → CSRF → OAuth misconfig → subdomain takeover → header/cookie audit |
| **api** | 8 | Deep API exploitation: GraphQL recon → GraphQL exploit → GraphQL brute → REST abuse → WebSocket → SOAP/XXE → rate limit bypass → schema harvest |
| **cache** | 8 | Cache & transport attacks: CDN fingerprint → cache poisoning → cache deception → HTTP request smuggling → H2C smuggling → host header injection → desync → CDN bypass |
| **cloud** | 8 | Cloud & supply chain: cloud enumeration → bucket scan → metadata SSRF → serverless recon → JS CVE audit → dependency confusion → SRI check → cloud secrets |
| **cve** | 8 | CVE discovery & reporting: technology fingerprint → version extraction → NVD/CISA KEV lookup → exploit discovery → safe validation → evidence capture → report generation → triage recommendations |

---

## Install

### One-line install (all platforms)

```bash
git clone https://github.com/Sharon-Needles/hunt-suite
cd hunt-suite
bash install.sh
```

`install.sh` detects your package manager and installs all dependencies, then symlinks each tool into `/usr/local/bin` so you can run `hunt`, `access`, `social`, etc. from anywhere.

### Platform dependency table

| Dependency | Purpose | apt | pacman | dnf | brew |
|-----------|---------|-----|--------|-----|------|
| curl | HTTP requests | `curl` | `curl` | `curl` | `curl` |
| dig | DNS queries | `dnsutils` | `bind` | `bind-utils` | `bind` |
| nmap | Port/service scanning | `nmap` | `nmap` | `nmap` | `nmap` |
| jq | JSON processing | `jq` | `jq` | `jq` | `jq` |
| go | Go tool runtime | `golang` | `go` | `golang` | `go` |
| python3 | Python scripts | `python3` | `python` | `python3` | `python3` |
| httpx | Live host probing | Go install | `httpx` | Go install | brew tap PD |
| nuclei | Vulnerability templates | Go install | `nuclei` | Go install | brew tap PD |
| subfinder | Subdomain discovery | Go install | `subfinder` | Go install | brew tap PD |
| katana | Web crawling | Go install | `katana` | Go install | brew tap PD |
| dalfox | XSS scanning | Go install | `dalfox` | Go install | — |
| ffuf | Directory/param fuzzing | `ffuf` | `ffuf` | — | `ffuf` |
| sqlmap | SQL injection | `sqlmap` | `sqlmap` | `sqlmap` | `sqlmap` |
| hydra | Login brute forcing | `hydra` | `hydra` | `hydra` | — |
| whatweb | Technology fingerprinting | `whatweb` | `whatweb` | — | `whatweb` |
| wafw00f | WAF detection | `wafw00f` | `wafw00f` | — | — |
| gobuster | Dir/vhost brute forcing | `gobuster` | `gobuster` | — | Go install |
| gau | URL harvesting | Go install | `gau` | Go install | — |
| trufflehog | Secret scanning | Go install | `trufflehog` | Go install | — |

**BlackArch Linux**: Most tools are in the BlackArch repos — `sudo pacman -S <tool>`.

**Wordlists**: Several phases expect SecLists at `/usr/share/seclists/`. Install with:
```bash
sudo pacman -S seclists          # Arch/BlackArch
sudo apt-get install seclists    # Debian/Ubuntu
# or: git clone https://github.com/danielmiessler/SecLists /usr/share/seclists
```

---

## Quick Start

All tools share the same CLI interface:

```bash
# Interactive mode — prompts for target, domains, platform
hunt

# CLI mode
hunt --target "Acme Corp" --domains scope.txt --platform bugcrowd

# Resume an interrupted run
hunt --resume ./hunts/Acme_Corp_20260424_120000

# Run a single phase script directly
scripts/recon.sh -d example.com -o /tmp/out
```

### Per-tool examples

```bash
# Full bug bounty pipeline
hunt --target "Acme Corp" --domains scope.txt --platform bugcrowd

# Access control & hidden endpoint discovery
access --target "Acme Corp" --domains scope.txt --platform bugcrowd
access --target "Acme Corp" --domains scope.txt --deep       # Deep mode (slower, more thorough)
access --target "Acme Corp" --domains scope.txt --recursive  # Recursive crawl mode

# Social engineering attack surface
social --target "Acme Corp" --domains scope.txt --platform bugcrowd

# API exploitation
api --target "Acme Corp" --domains scope.txt --platform bugcrowd

# Cache & HTTP transport attacks
cache --target "Acme Corp" --domains scope.txt --platform bugcrowd

# Cloud & supply chain
cloud --target "Acme Corp" --domains scope.txt --keyword acme --platform bugcrowd

# CVE discovery and exploitation reporting
cve --target "Acme Corp" --domains scope.txt --platform bugcrowd
cve --target "Acme Corp" --domains scope.txt --hunt-dir ./hunts/Acme_Corp_*/  # Chain with hunt output
```

### Cross-tool chaining

`api` reads output files from `access` when present in the hunt directory:

```bash
access --target "Acme" --domains scope.txt --out ./hunts/acme_access
api    --target "Acme" --domains scope.txt --out ./hunts/acme_access
# api reads: ac_api_findings.txt, ac_graphql_findings.txt, ac_swagger_specs.txt
```

---

## Output Structure

Every tool creates a timestamped directory under `hunts/`:

```
hunts/Acme_Corp_20260424_143000/
├── manifest.json          # Machine-readable run metadata (phases, timings, finding counts)
├── phase_status.txt        # Resume checkpoint file
├── domains.txt             # Resolved targets
├── Acme_Corp_REPORT.md     # Submission-ready report (Bugcrowd / HackerOne format)
├── submitted_findings.txt  # Deduplication tracker
└── [phase output files]    # Raw tool output, one file per phase
```

Output directory naming conventions by tool:
- `hunt`:   `hunts/{Target}_{timestamp}/`
- `access`: `hunts/{Target}_ACCESS_{timestamp}/`
- `social`: `hunts/{Target}_SE_{timestamp}/`
- `api`:    `hunts/{Target}_API_{timestamp}/`
- `cache`:  `hunts/{Target}_CACHE_{timestamp}/`
- `cloud`:  `hunts/{Target}_CLOUD_{timestamp}/`
- `cve`:    `hunts/{Target}_CVE_{timestamp}/`

---

## Features

- **Resume support**: All tools checkpoint completed phases. Use `--resume <dir>` to continue after interruption.
- **Per-phase timing**: Each phase is timed; durations are recorded in `manifest.json`.
- **Auto-validation**: A validation pass after main phases filters false positives before report generation.
- **Deduplication**: `submitted_findings.txt` tracks previously submitted findings across hunts. Use `--mark-submitted <pattern>` and `--list-submitted`.
- **Custom user-agent**: Set `HUNT_UA=<value>` environment variable to override the user-agent on all tools (curl, httpx, nuclei, ffuf, dalfox, nikto).
- **VRT-aware output**: Findings tagged with Bugcrowd VRT categories and severity levels.
- **Standalone scripts**: Every phase in `scripts/` runs independently with its own `--help`.

---

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `HUNT_UA` | (none) | Custom user-agent string for all HTTP tools |
| `HUNT_DIR` | script directory | Base path for lib.sh resolution |
| `BHEH_DIR` | `{HUNT_DIR}/bheh_tools` | Path to BHEH optional tools |
| `SCRIPTS_DIR` | `{HUNT_DIR}/scripts` | Path to phase scripts |
| `NUCLEI_TEMPLATES` | `~/nuclei-templates` | Nuclei template directory |
| `SECLISTS` | `/usr/share/seclists` | SecLists wordlist root |
| `THREADS` | `30` | Default concurrency for all tools |
| `SUBMITTED_FILE` | `{HUNT_DIR}/submitted_findings.txt` | Finding deduplication file |
| `FLAREPROX_URL` | (none) | HTTP proxy URL for traffic masking |

---

## Architecture

```
hunt-suite/
├── lib.sh          # Shared library: logging, phase tracking, resume, dedup, UA
├── hunt.sh         # 23-phase full bug bounty orchestrator
├── access.sh       # 11-phase access control & discovery
├── social.sh       # 10-phase SE surface hunter
├── api.sh          # 8-phase API exploitation scanner
├── cache.sh        # 8-phase cache & transport scanner
├── cloud.sh        # 8-phase cloud & supply chain scanner
├── cve.sh          # 8-phase CVE discovery & reporting
├── install.sh      # Cross-platform installer
└── scripts/        # Individual phase scripts (run standalone or orchestrated)
    ├── recon.sh, waf_bypass.sh, nuclei_scan.sh, ...   # hunt phases
    ├── ac_fingerprint.sh, ac_content_discovery.sh, ...# access phases
    ├── se_surface_map.sh, se_email_security.sh, ...   # social phases
    ├── ap_graphql_recon.sh, ap_rest_abuse.sh, ...     # api phases
    ├── ct_fingerprint.sh, ct_cache_poison.sh, ...     # cache phases
    ├── cl_cloud_enum.sh, cl_bucket_scan.sh, ...       # cloud phases
    └── (cve phases run inline in cve.sh)
```

All orchestrators source `lib.sh` for shared logging, color output, phase tracking, resume logic, and the `run_phase` function.

---

## Platforms

Tested on:
- BlackArch Linux (primary target — all tools in BlackArch repos)
- Arch Linux
- Ubuntu / Debian
- macOS (via Homebrew)
- Fedora / RHEL (partial — Go tools via `go install`)
