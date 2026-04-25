# Security Scanning

Container image vulnerability scanning tools and workflows used in this workstation setup.

---

## Tools

| Tool | Purpose | Strength |
|---|---|---|
| `trivy` | Primary image scanner | Vulns + secrets + misconfig, best DX |
| `grype` | Secondary scanner | Conservative, fewer false positives |
| `docker scout` | Image comparison & recommendations | Best for comparing tags and base images |

---

## Installation

```bash
# Trivy
brew install trivy                          # macOS
# or
curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sh -s -- -b /usr/local/bin

# Grype
brew install grype                          # macOS
# or
curl -sSfL https://raw.githubusercontent.com/anchore/grype/main/install.sh | sh -s -- -b /usr/local/bin

# Docker Scout (bundled with Docker Desktop, or as plugin)
curl -fsSL https://raw.githubusercontent.com/docker/scout-cli/main/install.sh | sh
```

---

## Trivy

### Basic scan

```bash
trivy image <image>:<tag>
```

### Recommended flags

| Flag | Purpose |
|---|---|
| `--severity CRITICAL,HIGH` | Filter by severity — reduces noise |
| `--ignore-unfixed` | Only show vulns with a fix available — actionable only |
| `-f json` | JSON output for piping to `jq` or storing |
| `-f sarif` | SARIF output for GitHub Actions Security tab |
| `--scanners vuln,secret` | Scan for both vulnerabilities and secrets |
| `-q` | Quiet mode — suppress progress output, ideal for CI |

### Common workflows

```bash
# Quick scan — actionable vulns only
trivy image --severity CRITICAL,HIGH --ignore-unfixed nginx:1.24

# Full JSON output for analysis
trivy image -f json -o scan-results.json nginx:1.24

# Extract Critical+High with fix available using jq
trivy image -f json nginx:1.24 | jq '
  [.Results[].Vulnerabilities[]?
  | select(.Severity | IN("CRITICAL","HIGH"))
  | select(.FixedVersion != null and .FixedVersion != "")
  | {cve: .VulnerabilityID, pkg: .PkgName, severity: .Severity, installed: .InstalledVersion, fix: .FixedVersion}]
  | sort_by(.severity)
'

# Show only unfixed vulns (risk audit / base image evaluation)
trivy image -f json nginx:1.24 | jq '
  [.Results[].Vulnerabilities[]?
  | select(.FixedVersion == null or .FixedVersion == "")
  | {cve: .VulnerabilityID, pkg: .PkgName, severity: .Severity, status: .Status}]
'

# Scan for secrets too
trivy image --scanners vuln,secret nginx:1.24

# CI usage — fail pipeline on Critical or High with fix available
trivy image --severity CRITICAL,HIGH --ignore-unfixed --exit-code 1 -q nginx:1.24

# SARIF output for GitHub Actions
trivy image -f sarif -o trivy-results.sarif nginx:1.24
```

### Compare tags to find best version

```bash
for tag in 1.23 1.24 1.25 latest; do
  echo "=== nginx:$tag ==="
  trivy image --severity CRITICAL,HIGH --ignore-unfixed -q -f json nginx:$tag 2>/dev/null | \
    jq '[.Results[].Vulnerabilities[]?] | length' | \
    awk '{print $1 " actionable vulns"}'
done
```

### GitHub Actions integration

```yaml
- name: Scan image with Trivy
  uses: aquasecurity/trivy-action@master
  with:
    image-ref: myapp:${{ github.sha }}
    format: sarif
    output: trivy-results.sarif
    severity: CRITICAL,HIGH
    ignore-unfixed: true

- name: Upload results to GitHub Security
  uses: github/codeql-action/upload-sarif@v2
  with:
    sarif_file: trivy-results.sarif
```

---

## Grype

### Basic scan

```bash
grype <image>:<tag>
```

### Recommended flags

| Flag | Purpose |
|---|---|
| `--only-fixed` | Only show vulns with a fix — equivalent to trivy's `--ignore-unfixed` |
| `--fail-on critical` | Exit code != 0 on critical vulns — useful in CI |
| `-o json` | JSON output for `jq` filtering |
| `-o sarif` | SARIF for GitHub Actions |
| `--by-cve` | Group results by CVE instead of package |
| `-q` | Quiet mode |

### Common workflows

```bash
# Quick scan — actionable only
grype nginx:1.24 --only-fixed

# Filter Critical only via jq
grype nginx:1.24 -o json | jq '
  .matches[]
  | select(.vulnerability.severity == "Critical")
  | {cve: .vulnerability.id, pkg: .artifact.name, version: .artifact.version, fix: .vulnerability.fix.versions}
'

# Filter Critical + High with fix
grype nginx:1.24 -o json | jq '
  [.matches[]
  | select(.vulnerability.severity | IN("Critical","High"))
  | select(.vulnerability.fix.state == "fixed")
  | {cve: .vulnerability.id, severity: .vulnerability.severity, pkg: .artifact.name, fix: .vulnerability.fix.versions[0]}]
  | sort_by(.severity)
'

# Show only unfixed (wont-fix + not-fixed)
grype nginx:1.24 -o json | jq '
  [.matches[]
  | select(.vulnerability.fix.state | IN("not-fixed","wont-fix","unknown"))
  | {cve: .vulnerability.id, severity: .vulnerability.severity, pkg: .artifact.name, state: .vulnerability.fix.state}]
'

# CI usage
grype nginx:1.24 --only-fixed --fail-on high -q
```

### Fix states in Grype

| State | Meaning | Action |
|---|---|---|
| `fixed` | Patch available | Update the package |
| `not-fixed` | Known, no patch yet | Monitor, accept risk |
| `wont-fix` | Vendor will not patch | Consider changing base image |
| `unknown` | No info available | Investigate manually |

> `wont-fix` entries are a signal that the base image may be abandoned or unmaintained.

---

## Docker Scout

Best tool for comparing vulnerability counts across tags and getting base image recommendations.

### Common workflows

```bash
# Quick overview — vuln count by severity
docker scout quickview nginx:1.24

# Recommendations for base image alternatives with fewer vulns
docker scout recommendations nginx:1.24

# Compare two tags directly
docker scout compare nginx:1.24 --to nginx:1.25

# Compare debian vs alpine variant — usually dramatic difference
docker scout compare node:18 --to node:18-alpine

# Detailed CVE list
docker scout cves nginx:1.24

# Filter by severity
docker scout cves --only-severity critical,high nginx:1.24
```

### Limitations

- Requires Docker Hub login for full functionality (`docker login`)
- Works best with images that have provenance attestations (official Docker Hub images)
- Locally built images without `--provenance=max` may have limited base image detection

### Build with provenance for better Scout results

```bash
docker buildx build \
  --provenance=max \
  --sbom=true \
  -t myapp:1.0.0 .
```

---

## Decision Guide

```
New image scan, quick check?
  → trivy image --severity CRITICAL,HIGH --ignore-unfixed <image>

Need to decide if base image is worth keeping?
  → docker scout recommendations <image>
  → trivy loop across tags

Comparing two specific versions?
  → docker scout compare <image>:<v1> --to <image>:<v2>

CI/CD gate — block on actionable vulns?
  → trivy image --severity CRITICAL,HIGH --ignore-unfixed --exit-code 1 -q <image>
  → or: grype <image> --only-fixed --fail-on high -q

Full security audit (including unfixed, for risk reporting)?
  → trivy image -f json <image> (without --ignore-unfixed)
  → grype <image> -o json | jq filter by fix.state

GitHub Actions integration?
  → trivy with SARIF output → upload-sarif action
```

---

## Why `--ignore-unfixed` / `--only-fixed` matters

Running a scan without these flags returns all known vulnerabilities — including those where **no patch exists yet**. These cannot be remediated today; the upstream vendor hasn't released a fix.

Without the flag, a typical scan returns 150+ findings, most unactionable. This leads to:
- Pipeline failures that can't be resolved
- Alert fatigue and ignored reports
- Loss of focus on what's actually fixable

**Use `--ignore-unfixed` for day-to-day CI gates and operational scanning.**
**Remove it for periodic audits, risk reviews, or base image evaluation.**

---

## References

- [Trivy docs](https://aquasecurity.github.io/trivy/)
- [Grype GitHub](https://github.com/anchore/grype)
- [Docker Scout docs](https://docs.docker.com/scout/)
