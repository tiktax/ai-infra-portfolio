#!/bin/bash
# pre-commit-secrets.sh — Claude Code PreToolUse hook
#
# Purpose: Scan uncommitted changes for credential patterns before
#          Claude Code executes a git commit or git add command.
#          Blocks the command if secrets are detected.
#
# Scope:   Staged and unstaged changes to tracked files, plus untracked
#          (non-ignored) files when the command contains "git add".
#          The hook runs before the command, so "git add x && git commit"
#          and "git commit -a" have nothing staged yet.
#          Built-in regexes only; this hook does not call gitleaks (CI does).
#
# Trigger: PreToolUse (matcher: Bash tool)
# Action:  exit 2 = block + list pattern names and files (never the value)
#          exit 0 = allow
#
# Override: Add  # allow-secret: <reason>  at end of line in the diff
#           (use only for test fixtures / known false positives)
#
# Detection patterns (18 types):
#   Notion, Anthropic, OpenAI (legacy, project), GitHub PAT, GitHub fine-grained,
#   GitHub app/OAuth,
#   Google API, Slack, AWS key/secret, Bearer token, Private key header,
#   Stripe, JWT, Linear, 1Password SA, GitLab PAT

PAYLOAD=$(cat)

PAYLOAD="$PAYLOAD" python3 <<'PYEOF'
import os, sys, json, re, subprocess

raw = os.environ.get('PAYLOAD', '')
try:
    payload = json.loads(raw)
    cmd = payload.get('tool_input', {}).get('command', '')
except Exception:
    sys.exit(0)

if not cmd:
    sys.exit(0)

# Only intercept git commit / git add
if not re.search(r'\bgit\b[^|;&\n]*\b(commit|add)\b', cmd):
    sys.exit(0)

def git(*args, cwd=None):
    return subprocess.check_output(
        ['git', *args], cwd=cwd, stderr=subprocess.DEVNULL
    ).decode(errors='replace')

# Collect (file, added line) pairs
added = []
try:
    top = git('rev-parse', '--show-toplevel').rstrip('\n')
    for scope in (['--cached'], []):
        fname = '?'
        for line in git('diff', *scope, '--unified=0', '--no-color', '--no-ext-diff').splitlines():
            if line.startswith('+++ '):
                fname = re.sub(r'^\+\+\+ (?:[a-z]/)?', '', line)
            if line.startswith('+'):
                added.append((fname, line))
    if re.search(r'\badd\b', cmd):
        for fname in git('ls-files', '--others', '--exclude-standard', '-z', cwd=top).split('\0'):
            path = os.path.join(top, fname)
            if not fname or not os.path.isfile(path):
                continue
            try:
                with open(path, errors='replace') as f:
                    added.extend((fname, line) for line in f)
            except OSError:
                continue  # unreadable file: git add cannot stage it either
except Exception:
    sys.exit(0)

# Secret patterns
PATTERNS = [
    ('Notion API Key',           r'ntn_[a-zA-Z0-9]{30,}'),
    ('Anthropic API Key',        r'sk-ant-[a-zA-Z0-9\-_]{30,}'),
    ('OpenAI API Key',           r'sk-[a-zA-Z0-9]{20,}'),
    ('OpenAI Project Key',       r'sk-(?:proj|svcacct|admin)-[a-zA-Z0-9\-_]{20,}'),
    ('GitHub PAT (classic)',     r'ghp_[a-zA-Z0-9]{36}'),
    ('GitHub PAT (fine-grained)',r'github_pat_[a-zA-Z0-9_]{80,}'),
    ('GitHub App/OAuth Token',   r'gh[ousr]_[a-zA-Z0-9]{36}'),
    ('Google API Key',           r'AIzaSy[a-zA-Z0-9\-_]{33}'),
    ('Slack Token',              r'xox[baprs]-[a-zA-Z0-9\-]+'),
    ('AWS Access Key',           r'AKIA[A-Z0-9]{16}'),
    ('AWS Secret Key',           r'(?i)aws[_\-]secret[_\-]access[_\-]key\s*=\s*[A-Za-z0-9/+=]{40}'),
    ('Bearer Token',             r'Bearer\s+[A-Za-z0-9._\-]{20,}'),
    ('Private Key Header',       r'-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----'),
    ('Stripe Key',               r'sk_live_[a-zA-Z0-9]{24,}'),
    ('JWT',                      r'eyJ[A-Za-z0-9\-_]+\.[A-Za-z0-9\-_]+\.[A-Za-z0-9\-_]+'),
    ('Linear API Key',           r'lin_api_[a-zA-Z0-9]{40,}'),
    ('1Password SA Token',       r'ops_[a-zA-Z0-9.]{50,}'),
    ('GitLab PAT',               r'glpat-[a-zA-Z0-9\-_]{20}'),
]

findings = []
for fname, line in added:
    if 'allow-secret:' in line or 'pragma: allowlist secret' in line:
        continue
    for name, pattern in PATTERNS:
        if re.search(pattern, line):
            if (name, fname) not in findings:
                findings.append((name, fname))

if findings:
    sys.stderr.write('\n')
    sys.stderr.write('BLOCKED: Potential credentials detected in uncommitted changes.\n\n')
    for name, fname in findings:
        sys.stderr.write(f'  [{name}] {fname}\n')
    sys.stderr.write('\n')
    sys.stderr.write('Remediation:\n')
    sys.stderr.write('  1. Remove the secret from the file\n')
    sys.stderr.write('  2. Store it in a secret manager (e.g., 1Password)\n')
    sys.stderr.write('  3. Reference via: op://vault/item/field\n')
    sys.stderr.write('  4. If this is a test fixture, add: # allow-secret: <reason>\n')
    sys.exit(2)

sys.exit(0)
PYEOF

exit $?
