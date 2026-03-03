# Bug Bounty Hunting Toolkit

Automated bug bounty hunting pipeline with interactive target configuration and submission-ready report generation.

## Quick Start

```bash
# Interactive mode — prompts for target, domains, platform
./hunt.sh

# CLI mode
./hunt.sh --target "Acme Corp" --domains domains.txt --platform bugcrowd
```

## What hunt.sh Does

Runs a 10-phase automated pipeline against your target:

| Phase | Tool(s) | What It Finds |
|-------|---------|---------------|
| 1. Recon | subfinder, httpx, nmap | Subdomains, live hosts, open ports |
| 2. URL Discovery | gau, katana, arjun | Historical URLs, crawled endpoints, hidden params |
| 3. Vuln Scanning | nuclei (3,900+ templates) | CVEs, misconfigs, exposed panels, default creds |
| 4. JS Analysis | secretfinder, linkfinder, cariddi | API keys, tokens, hardcoded secrets, endpoints |
| 5. XSS Scanning | dalfox | Reflected, stored, DOM-based XSS |
| 6. Injection | crlfuzz, ghauri | CRLF injection, SQL injection |
| 7. Dir Fuzzing | ffuf | Hidden directories, API endpoints, backup files |
| 8. Web Server | nikto | Server misconfigs, outdated software, vulns |
| 9. 403 Bypass | custom | Path/header manipulation to bypass access controls |
| 10. Report | auto-generated | `TARGET_REPORT.md` ready for Bugcrowd/HackerOne |

## Output

Each hunt produces a timestamped directory with all raw data plus a **submission-ready report**:

```
hunts/Acme_Corp_20260227_143000/
├── hunt_config.json          # Hunt configuration
├── Acme_Corp_REPORT.md       # Submission-ready report
├── urls.txt                  # Live URLs
├── all_urls.txt              # All discovered URLs
├── nuclei_critical_high.txt  # Critical/high findings
├── nuclei_medium.txt         # Medium findings
├── dalfox_xss.txt            # XSS results
├── js_secrets_grep.txt       # Hardcoded secrets
├── ffuf_all_results.txt      # Directory fuzzing
└── ...
```

## Dependencies

All tools available via BlackArch Linux (`sudo pacman -S`):

**Required**: subfinder, httpx-pd, gau, katana, nuclei, ffuf, dalfox, nmap, curl
**Optional**: arjun, crlfuzz, commix, nikto, ghauri, cariddi, linkfinder, secretfinder, gitleaks, trufflehog, interactsh-client, gf, hakrawler

Wordlists: SecLists at `/usr/share/seclists/`

## Utility Scripts

- `bypass_403.py` — Multithreaded 403 bypass tester
- `extract_json.py` — Extract embedded JSON from HTML responses
- `parse_ffuf.py` — Parse ffuf JSON output to readable format

## Report Format

Reports are generated in markdown, structured for direct paste into Bugcrowd or HackerOne submission forms. Each finding includes severity, affected URL, and tool source.
