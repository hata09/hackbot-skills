#!/usr/bin/env bash
# install-tools.sh — install every tool referenced by the skills, idempotently.
# Usage: ./install-tools.sh            (user-space: ~/bin, ~/gopath, ~/venv)
#        sudo ./install-tools.sh       (also installs apt packages + /usr/share/seclists)
# Safe to re-run: already-present tools are skipped.
set -uo pipefail

BIN="$HOME/bin"; GOPATH_DIR="$HOME/gopath"; VENV="$HOME/venv"
mkdir -p "$BIN" "$GOPATH_DIR"
export PATH="$BIN:$GOPATH_DIR/bin:$PATH"
SUDO=""; command -v sudo >/dev/null && [ "$(id -u)" != "0" ] && SUDO="sudo"

have() { command -v "$1" >/dev/null 2>&1; }

log() { echo "== $*"; }

# ── 0. base packages (need root) ────────────────────────────────────────
if [ -n "$SUDO" ]; then
  log "apt: base packages"
  $SUDO apt update -qq
  $SUDO apt install -y -qq curl git jq unzip whois ripgrep nmap whatweb gobuster \
    masscan hashcat chromium python3 python3-pip python3-venv golang-go 2>/dev/null || true
  $SUDO mkdir -p /usr/share/seclists
  [ -d /usr/share/seclists/Discovery ] || $SUDO git clone --depth 1 \
    https://github.com/danielmiessler/SecLists.git /usr/share/seclists
fi

# ── 1. Go toolchain (>=1.22, no root) ───────────────────────────────────
if ! have go || [ "$(go version 2>/dev/null | awk '{print $3}' | cut -dv -f2 | cut -d. -f1)" -lt 1 ] 2>/dev/null; then
  if ! go version 2>/dev/null | grep -qE 'go1\.(2[2-9]|[3-9][0-9])'; then
    log "installing Go 1.27.5 to /opt (sudo) or ~/opt"
    cd /tmp
    curl -LO https://go.dev/dl/go1.27.5.linux-amd64.tar.gz
    if [ -n "$SUDO" ]; then $SUDO mkdir -p /opt && $SUDO tar -C /opt -xzf go1.27.5.linux-amd64.tar.gz; GOROOT_DIR=/opt/go
    else mkdir -p ~/opt && tar -C ~/opt -xzf go1.27.5.linux-amd64.tar.gz; GOROOT_DIR="$HOME/opt/go"; fi
    export GOROOT="$GOROOT_DIR" GOPATH="$GOPATH_DIR"
    export PATH="$GOROOT/bin:$GOPATH/bin:$BIN:$PATH"
  fi
fi
go version 2>/dev/null || { log "Go still missing — install manually"; }

# ── 2. Go tools (go install) ────────────────────────────────────────────
GO_TOOLS="
github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
github.com/projectdiscovery/httpx/cmd/httpx@latest
github.com/projectdiscovery/dnsx/cmd/dnsx@latest
github.com/projectdiscovery/katana/cmd/katana@latest
github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest
github.com/projectdiscovery/naabu/v2/cmd/naabu@latest
github.com/projectdiscovery/shuffledns/cmd/shuffledns@latest
github.com/projectdiscovery/urlfinder/cmd/urlfinder@latest
github.com/projectdiscovery/alterx/cmd/alterx@latest
github.com/projectdiscovery/asnmap/cmd/asnmap@latest
github.com/projectdiscovery/chaos-client/cmd/chaos@latest
github.com/projectdiscovery/interactsh/cmd/interactsh-client@latest
github.com/doyensec/graphql-cop@latest
github.com/rverton/webanalyze/cmd/webanalyze@latest
github.com/owasp-amass/amass/v4/...@master
github.com/tomnomnom/assetfinder@latest
github.com/tomnomnom/waybackurls@latest
github.com/tomnomnom/anew@latest
github.com/tomnomnom/gf@latest
github.com/tomnomnom/qsreplace@latest
github.com/lc/gau/v2/cmd/gau@latest
github.com/lc/subjs@latest
github.com/d3mondev/puredns/v2/cmd/puredns@latest
github.com/gitleaks/gitleaks/v8@latest
github.com/sensepost/gowitness@latest
"
if have go; then
  log "go install (this can take a few minutes)"
  while read -r mod; do
    [ -z "$mod" ] && continue
    bin=$(basename "${mod%%@*}")
    have "$bin" || go install -v "$mod" 2>&1 | tail -1
  done <<< "$GO_TOOLS"
fi

# ── 3. prebuilt binaries (fallback / faster than go install) ────────────
dl_zip() { # dl_zip <repo> <asset-regex> <binname>
  local url
  url=$(curl -s -m 20 "https://api.github.com/repos/$1/releases/latest" \
    | jq -r --arg re "$2" '.assets[] | select(.name|test($re)) | .browser_download_url' | head -1)
  [ -z "$url" ] && { log "no asset for $1 ($2) — skipping"; return; }
  curl -L -m 120 --retry 2 "$url" -o "/tmp/$3.zip" && file "/tmp/$3.zip" | grep -q Zip \
    && python3 -m zipfile -e "/tmp/$3.zip" "$BIN/" && rm -f "/tmp/$3.zip" && chmod +x "$BIN/$3" 2>/dev/null
}
have ffuf       || { curl -L -m 120 "https://github.com/ffuf/ffuf/releases/latest/download/ffuf_2.3.0_linux_amd64.tar.gz" -o /tmp/ffuf.tgz && tar xz -C "$BIN" -f /tmp/ffuf.tgz ffuf && rm /tmp/ffuf.tgz; }
have feroxbuster || { curl -L -m 120 "https://github.com/epi052/feroxbuster/releases/latest/download/x86_64-linux-feroxbuster.tar.gz" -o /tmp/ferox.tgz && tar xz -C "$BIN" -f /tmp/ferox.tgz && rm /tmp/ferox.tgz; }
have httpx     || dl_zip projectdiscovery/httpx 'linux_amd64.*zip$' httpx
have katana    || dl_zip projectdiscovery/katana 'linux_amd64.*zip$' katana
have nuclei    || dl_zip projectdiscovery/nuclei 'linux_amd64.*zip$' nuclei
have x8        || (have cargo && cargo install x8) || dl_zip Sh1Yo/x8 'x8.*linux.*x86_64' x8

# ── 4. python tools (venv, PEP668-safe) ─────────────────────────────────
if [ ! -d "$VENV" ]; then python3 -m venv "$VENV" 2>/dev/null || {
  export PIP_BREAK_SYSTEM_PACKAGES=1
  curl -sS https://bootstrap.pypa.io/get-pip.py -o /tmp/get-pip.py && python3 /tmp/get-pip.py --user
}; fi
if [ -d "$VENV" ]; then PIP="$VENV/bin/pip"; else PIP="python3 -m pip --user"; fi
log "pip tools"
$PIP install -q arjun sqlmap ghauri jsbeautifier jwt_tool trufflehog waymore dnsgen dirsearch cloud_enum otx-python-sdk playwright 2>&1 | tail -1
# browser for DOM-XSS/WS-XSS proof screenshots (headless, no GUI needed):
[ -d "$VENV" ] && "$VENV/bin/python" -m playwright install chromium --with-deps 2>/dev/null \
  || python3 -m playwright install chromium 2>/dev/null || true
$PIP install -q "git+https://github.com/devanshbatham/ParamSpider.git" 2>&1 | tail -1

# ── 5. cloned helper repos (python tools without pip packaging) ──────────
clone() { local d="$HOME/tools/$(basename "$2" .git)"; mkdir -p "$HOME/tools"; [ -d "$d" ] || git clone --depth 1 "$2" "$d"; }
clone x LinkFinder  https://github.com/GerbenJavado/LinkFinder.git
clone x xnLinkFinder https://github.com/xnl-h4ck3r/xnLinkFinder.git
clone x SecretFinder https://github.com/m4ll0k/SecretFinder.git
clone x commix https://github.com/commixproject/commix.git
clone x kite https://github.com/Assetnote/kite.git
clone x massdns https://github.com/blechschmidt/massdns.git
clone x subzy https://github.com/lucciia/subzy.git
clone x subjack https://github.com/haccer/subjack.git
clone x git-dumper https://github.com/internetwache/GitDumper.git
clone x graphw00f https://github.com/doyensec/graphw00f.git
# Burp BApp Store (manual, not scriptable): Autorize, GAP, Turbo Intruder, InQL, Collaborator client

# ── 6. summary ──────────────────────────────────────────────────────────
log "verification"
export PATH="$BIN:$GOPATH/bin:$PATH"
have nuclei && nuclei -update-templates -silent 2>/dev/null
for t in subfinder amass httpx dnsx katana nuclei naabu shuffledns urlfinder ffuf feroxbuster \
         gau waybackurls assetfinder gf qsreplace anew subjs alterx asnmap chaos interactsh-client \
         graphql-cop webanalyze puredns gitleaks gowitness x8 arjun sqlmap ghauri jwt_tool \
         trufflehog waymore paramspider nmap whatweb gobuster masscan hashcat; do
  have "$t" && echo "OK  $t" || echo "MISSING  $t"
done
echo
echo "Add to your shell profile if not present:"
echo "  export PATH=\"\$HOME/bin:\$HOME/gopath/bin:\$PATH\""
[ -d "$VENV" ] && echo "  source $VENV/bin/activate   # for pip tools"
