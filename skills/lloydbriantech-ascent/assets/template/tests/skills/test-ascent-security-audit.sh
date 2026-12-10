#!/usr/bin/env bash
# Test: ascent-security-audit
# Verifies static security checks: env-file scope, hardcoded credentials (long and
# short), container privilege, nginx headers and dynamic code execution.
# Per PHASE-3-PLAN.md §4: bash test, self-contained, trap-based cleanup.
set -euo pipefail

FIXTURES_DIR="tests/skills/.fixtures/security-audit"
PASS_COUNT=0
FAIL_COUNT=0

cleanup() {
  rm -rf "$FIXTURES_DIR"
}
trap cleanup EXIT
# shellcheck source=lib/portable.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/portable.sh"

assert_pass() {
  PASS_COUNT=$((PASS_COUNT + 1))
  printf "PASS  ascent-security-audit: %s\n" "$1"
}

assert_fail() {
  FAIL_COUNT=$((FAIL_COUNT + 1))
  printf "FAIL  ascent-security-audit: %s\n" "$1"
}

# Reusable: .env is ignored when a line names it exactly or by a pattern that
# matches the file .env itself (skill Step 1). `.env.local` or `.envrc` alone
# does not count; `/.env`, `*.env`, `**/.env` and `.env*` do.
check_env_gitignored() {
  local gitignore="$1"
  [ -f "$gitignore" ] && grep -qE '^[[:space:]]*(/|\*\*/|\*)?\.env(\*)?[[:space:]]*$|^[[:space:]]*\*\.env[[:space:]]*$' "$gitignore"
}

# Reusable: hardcoded credential findings (skill Step 2). Prints one line per
# finding as "file:line — <rule>". Content is matched but NEVER printed: the
# line numbers come from grep -n and only the number is kept.
CRED_KEY='[A-Za-z0-9_]*(api[_-]?key|secret|passw(or)?d|token|private[_-]?key|access[_-]?key|client[_-]?secret)[A-Za-z0-9_]*'
CRED_VAL="([\"'\`][^\"'\`[:space:]\$]{8,}[\"'\`]|[^[:space:]\"'\`\$#{<(*][^[:space:];,()]{7,}[[:space:];,]*\$)"
CRED_RE="${CRED_KEY}[\"']?[[:space:]]*[:=][[:space:]]*${CRED_VAL}"
CRED_QRE="${CRED_KEY}[\"']?[[:space:]]*[:=][[:space:]]*[\"'\`][^\"'\`[:space:]\$]{8,}[\"'\`]"
# History only: placeholder values, and AWS's published example key (…EXAMPLE).
HIST_PLACEHOLDER='(example|placeholder|changeme|dummy|your[-_]|xxxx|redacted)'
CRED_SAFE="[:=][[:space:]]*[\"'\`]?(process\\.env|os\\.environ|getenv|ENV\\[|true[\"'\`]?[[:space:];,]*\$|false[\"'\`]?[[:space:];,]*\$|null[\"'\`]?[[:space:];,]*\$|[0-9]+[\"'\`]?[[:space:];,]*\$)"
AWS_RE='AKIA[0-9A-Z]{16}'
credential_findings() {
  local target="$1" f n
  {
    { grep -rliE --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=build \
        --exclude-dir=vendor --exclude-dir=.git -- "$CRED_RE" "$target" 2>/dev/null || true; } |
    while IFS= read -r f; do
      { grep -niE -- "$CRED_RE" "$f" || true; } | { grep -viE -- "$CRED_SAFE" || true; } | cut -d: -f1 |
      while IFS= read -r n; do printf '%s:%s — hardcoded secret\n' "$f" "$n"; done
    done
    { grep -rlE --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=build \
        --exclude-dir=vendor --exclude-dir=.git -- "$AWS_RE" "$target" 2>/dev/null || true; } |
    while IFS= read -r f; do
      { grep -nE -- "$AWS_RE" "$f" || true; } | cut -d: -f1 |
      while IFS= read -r n; do printf '%s:%s — cloud access key\n' "$f" "$n"; done
    done
    short_credential_findings "$target"
  } | awk -F' — ' '!seen[$1]++'
}

# Reusable: short hardcoded credentials (skill Step 2, Medium). A key is split
# into words at "_", "-" and lower-to-upper camelCase boundaries; one word must
# be exactly pin, passcode, password, passwd, secret or token (so adminPin,
# ORGANIZER_PIN and pin_code count; spinner, pinned and tokenizer do not). The
# key is assigned (":", "=", ":=") or compared ("==", "===", "!=", "!==") to a
# quoted literal of 4-7 characters with no spaces and no "$". Quoted digits
# ("4821") count; bare numbers, empty values and quoted true/false/null do not.
# Only file and line number are printed, never the value or the line.
SHORT_PRE="(pin|passcode|passw(or)?d|secret|token)[A-Za-z0-9_-]*[\"']?[[:space:]]*(:=?|=|[=!]==?)[[:space:]]*[\"'\`]"
short_credential_findings() {
  local target="$1" f
  { grep -rliE --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=build \
      --exclude-dir=vendor --exclude-dir=.git -- "$SHORT_PRE" "$target" 2>/dev/null || true; } |
  while IFS= read -r f; do
    awk -v file="$f" '
      function keyhit(k,   i, c, prev, out, n, w) {
        out = ""; prev = ""
        for (i = 1; i <= length(k); i++) {
          c = substr(k, i, 1)
          if (c ~ /[A-Z]/ && prev ~ /[a-z0-9]/) out = out "_"
          out = out c; prev = c
        }
        out = tolower(out); gsub(/-/, "_", out)
        n = split(out, w, "_")
        for (i = 1; i <= n; i++) if (w[i] ~ /^(pin|passcode|password|passwd|secret|token)$/) return 1
        return 0
      }
      {
        s = $0
        while (match(s, /[A-Za-z0-9_-]+["\047]?[ \t]*(:=?|=|[=!]==?)[ \t]*["\047`][^"\047` \t$]*["\047`]/)) {
          m = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH)
          key = m; sub(/["\047]?[ \t]*(:=?|=|[=!]==?)[ \t]*["\047`].*$/, "", key)
          val = m; sub(/^[^"\047`]*["\047]?[ \t]*(:=?|=|[=!]==?)[ \t]*["\047`]/, "", val); sub(/.$/, "", val)
          if (length(val) >= 4 && length(val) <= 7 && tolower(val) !~ /^(true|false|null)$/ && keyhit(key)) {
            print file ":" FNR " — short hardcoded secret"; break
          }
        }
      }' "$f"
  done
}

# Reusable: dynamic code execution (skill Step 6, Medium). Scans the source
# directories, scripts/ and root-level *.js/*.mjs/*.cjs/*.ts for eval( and
# new Function( in code files, skipping vendored and built directories and
# *.min.js bundles. Not findings: commented lines (starting with //, #, * or
# /*), member calls such as model.eval() or db.eval() (only window.eval and
# globalThis.eval count), and identifiers that merely contain eval
# (evaluate(, literal_eval(). Prints "file:line — dynamic code execution (eval)"
# or "(new Function)".
DYN_SKIP=(--exclude-dir=node_modules --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.git)
DYN_CODE=(--include='*.js' --include='*.mjs' --include='*.cjs' --include='*.jsx' --include='*.ts' --include='*.tsx' --include='*.mts' --include='*.cts' --include='*.vue' --include='*.svelte' --include='*.html' --include='*.htm' --include='*.py' --include='*.rb' --include='*.php')
dynamic_code_findings() {
  local root="$1" x f
  local targets=()
  for x in backend frontend server src app api scripts; do [ -d "$root/$x" ] && targets+=("$root/$x"); done
  for f in "$root"/*.js "$root"/*.mjs "$root"/*.cjs "$root"/*.ts; do [ -f "$f" ] && targets+=("$f"); done
  [ "${#targets[@]}" -gt 0 ] || return 0
  { grep -rlE "${DYN_SKIP[@]}" "${DYN_CODE[@]}" -- 'eval|Function' "${targets[@]}" 2>/dev/null || true; } |
  while IFS= read -r f; do
    case "$f" in *.min.js) continue ;; esac
    awk -v file="$f" '
      /^[ \t]*(\/\/|#|\*|\/\*)/ { next }
      /(^|[^A-Za-z0-9_$.])eval[ \t]*\(/ || /(^|[^A-Za-z0-9_$.])(window|globalThis)\.eval[ \t]*\(/ { print file ":" FNR " — dynamic code execution (eval)"; next }
      /(^|[^A-Za-z0-9_$.])new[ \t]+Function[ \t]*\(/ { print file ":" FNR " — dynamic code execution (new Function)" }' "$f"
  done
}

# The source directories each Step 2 and Step 6 helper below scans, and with
# "scripts", scripts/ too. Prints one existing directory per line.
src_targets() {
  local root="$1" x
  for x in backend frontend server src app api ${2:-}; do [ -d "$root/$x" ] && printf '%s\n' "$root/$x"; done
  return 0
}

# Reusable: credentials in git history (skill Step 2, High). Runs the Step 2
# patterns over the lines every commit added (git log -p --all), skipping the
# vendored and built directories. Prints "file (commit <short>) — credential in
# git history", once per commit and file: never the value or the line. Returns
# 2 when the directory is not the top of a git repository (not assessed).
history_findings() {
  local root="$1" rec rest f line key
  [ "$(git -C "$root" rev-parse --show-toplevel 2>/dev/null)" = "$(cd "$root" && pwd -P)" ] || return 2
  git -C "$root" log -p --all --no-color --no-ext-diff --format='@@ascent-commit %h' 2>/dev/null |
  LC_ALL=C awk '
    /^@@ascent-commit / { c = $2; f = ""; next }
    /^\+\+\+ / { f = substr($0, 5); sub(/^b\//, "", f); next }
    /^diff --git / { f = ""; next }
    /^\+/ && f != "" && f !~ /(^|\/)(node_modules|dist|build|vendor)\// { print c "\t" f "\t" substr($0, 2) }' |
  { LC_ALL=C grep -iE -- "$CRED_RE|$AWS_RE" || true; } | { LC_ALL=C grep -viE -- "$CRED_SAFE" || true; } |
  while IFS= read -r rec; do
    rest="${rec#*$'\t'}"; f="${rest%%$'\t'*}"; line="${rest#*$'\t'}"
    # Still in the tree: the current scan reports it, not history. awk compares
    # whole lines read from stdin; grep -xF runs out of memory on a minified line.
    [ -f "$root/$f" ] && printf '%s\n' "$line" |
      LC_ALL=C awk 'NR == FNR { l = $0; next } $0 == l { f = 1; exit } END { exit !f }' - "$root/$f" && continue
    # A placeholder, or AWS's published example key, is not a secret.
    printf '%s\n' "$line" | LC_ALL=C grep -qiE -- "$HIST_PLACEHOLDER" && continue
    # A name that refers to a secret (secretName, SecretId, a key file path) is not
    # one, unless the line holds a cloud key.
    if ! printf '%s\n' "$line" | LC_ALL=C grep -qE -- "$AWS_RE"; then
      key=$(printf '%s\n' "$line" | LC_ALL=C grep -oiE -- "${CRED_KEY}[\"']?[[:space:]]*[:=]" | head -1 | LC_ALL=C tr -d "\"':= \t" | LC_ALL=C tr '[:upper:]' '[:lower:]' || true)
      case "$key" in
        *name|*id|*arn|*path|*file|*url|*uri|*region|*type|*count|*length|*header|*field|*prefix|*label) continue ;;
      esac
    fi
    # In code, only a quoted literal or a cloud key counts; an identifier is not a secret.
    case "$f" in
      .env|.env.*|*/.env|*/.env.*|*.env|*.ini|*.cfg|*.conf|*.properties|*.yml|*.yaml|*.toml) ;;
      *) printf '%s\n' "$line" | LC_ALL=C grep -qiE -- "$CRED_QRE|$AWS_RE" || continue ;;
    esac
    printf '%s\n' "$rec"
  done | LC_ALL=C cut -f1,2 |
  LC_ALL=C awk -F'\t' '!seen[$0]++ { print $2 " (commit " $1 ") — credential in git history" }'
}

# Reusable: secrets a browser can read (skill Step 2, High). A variable behind a
# public build prefix whose name holds SECRET, PRIVATE, SERVICE_ROLE, PASSWORD or
# TOKEN, in the source directories or .env.example (never .env); and service_role
# in front-end code: a .jsx, .tsx, .vue or .svelte file, or a file under
# frontend/, client/, components/, pages/ or public/. ANON_KEY and
# PUBLISHABLE_KEY are public by design and pass. Prints file:line only.
PUB_PREFIX='(NEXT_PUBLIC|VITE|REACT_APP|EXPO_PUBLIC|PUBLIC|NUXT_PUBLIC|GATSBY)'
PUB_WORDS='(SECRET|PRIVATE|SERVICE_ROLE|PASSWORD|TOKEN)'
PUB_RE="(^|[^A-Za-z0-9_])${PUB_PREFIX}_[A-Z0-9_]*${PUB_WORDS}"
public_secret_findings() {
  local root="$1" f n
  local targets=()
  while IFS= read -r f; do targets+=("$f"); done < <(src_targets "$root")
  [ -f "$root/.env.example" ] && targets+=("$root/.env.example")
  [ "${#targets[@]}" -gt 0 ] || return 0
  {
    { grep -rlE "${DYN_SKIP[@]}" -- "$PUB_RE" "${targets[@]}" 2>/dev/null || true; } |
    while IFS= read -r f; do
      # A name that refers to a secret (its URL, endpoint, length…) holds none.
      LC_ALL=C awk -v file="$f" -v pre="${PUB_PREFIX}_[A-Z0-9_]+" -v words="$PUB_WORDS" '{
        l = $0
        while (match(l, pre)) {
          n = substr(l, RSTART, RLENGTH); p = RSTART > 1 ? substr(l, RSTART - 1, 1) : ""; l = substr(l, RSTART + RLENGTH)
          if (p ~ /[A-Za-z0-9_]/ || n !~ words) continue
          if (n ~ /_(URL|URI|ENDPOINT|NAME|ID|PATH|FILE|HEADER|FIELD|PREFIX|LABEL|TYPE|COUNT|LENGTH|LEN|TTL|EXPIRY|REGION)$/) continue
          print file ":" FNR " — secret behind a public prefix"; break
        } }' "$f"
    done
    { grep -rliE "${DYN_SKIP[@]}" -- 'service_role' "${targets[@]}" 2>/dev/null || true; } |
    while IFS= read -r f; do
      case "$f" in
        *.jsx|*.tsx|*.vue|*.svelte|*/frontend/*|*/client/*|*/components/*|*/pages/*|*/public/*) ;;
        *) continue ;;
      esac
      { grep -niE -- 'service_role' "$f" || true; } | cut -d: -f1 |
      while IFS= read -r n; do printf '%s:%s — service_role key in front-end code\n' "$f" "$n"; done
    done
  } | awk -F' — ' '!seen[$1]++'
}

# Reusable: password storage (skill Step 6, High). In code files of the source
# directories: md5, sha1, sha256 or sha512 on the same line as a password-named
# value (password, passwd, pwd); or a password field set straight from the
# request (req.body, request.form, request.json, request.POST, request.data,
# params, ctx.request). A file that names bcrypt, argon2, scrypt or pbkdf2 is not
# flagged for either; a file that also names a password-hashing helper
# (hashPassword, make_password, password_hash, has_secure_password,
# set_password, passlib) is not flagged for the plain store. Commented lines are
# skipped. Prints file:line only.
password_hash_findings() {
  local root="$1" f kdf
  local targets=()
  while IFS= read -r f; do targets+=("$f"); done < <(src_targets "$root")
  [ "${#targets[@]}" -gt 0 ] || return 0
  { grep -rliE "${DYN_SKIP[@]}" "${DYN_CODE[@]}" -- 'passw(or)?d|pwd' "${targets[@]}" 2>/dev/null || true; } |
  while IFS= read -r f; do
    grep -qiE 'bcrypt|argon2|scrypt|pbkdf2' "$f" && continue
    kdf=0; grep -qiE 'hash_?password|make_password|password_hash|has_secure_password|set_password|passlib' "$f" && kdf=1
    LC_ALL=C awk -v file="$f" -v kdf="$kdf" '
      # A password-named value; a reset token, an expiry or a policy named after one is not a password.
      function pwnamed(l,   t) {
        while (match(l, /(^|[^a-z])(passw(or)?d|pwd)/)) {
          t = substr(l, RSTART + RLENGTH)
          if (t !~ /^[_-]?(reset|token|expir|changed|updated|hint|policy|length|min|max|strength|rule)/) return 1
          l = t
        }
        return 0
      }
      /^[ \t]*(\/\/|#|\*|\/\*)/ { next }
      { l = tolower($0) }
      l ~ /(^|[^a-z0-9])(md5|sha-?1|sha-?256|sha-?512)([^a-z0-9]|$)/ && pwnamed(l) { print file ":" FNR " — password hashed with a fast hash"; next }
      !kdf && l ~ /passw(or)?d["\047]?\]?[ \t]*(:|=>|=)[ \t]*(req\.body|request\.(form|json|post|data|get_json)|params|ctx\.request)/ { print file ":" FNR " — password stored in plain text" }' "$f"
  done
}

# Reusable: raw HTML sinks (skill Step 6, Medium). In code and template files of
# the source directories and scripts/: innerHTML or outerHTML assigned (= or +=)
# anything but a string literal (a template literal with ${ is not one);
# insertAdjacentHTML whose second argument is not a literal;
# dangerouslySetInnerHTML; v-html; {@html; document.write and writeln; the |safe
# filter (not JavaScript's || safe); mark_safe(. A literal followed by a // or
# /* comment is still a literal. Commented lines are skipped. Prints
# "file:line — raw HTML sink (<sink>)".
HTML_CODE=("${DYN_CODE[@]}" --include='*.j2' --include='*.jinja' --include='*.jinja2' --include='*.njk')
html_sink_findings() {
  local root="$1" f
  local targets=()
  while IFS= read -r f; do targets+=("$f"); done < <(src_targets "$root" scripts)
  [ "${#targets[@]}" -gt 0 ] || return 0
  { grep -rlE "${DYN_SKIP[@]}" "${HTML_CODE[@]}" -- 'HTML|v-html|@html|document\.write|safe' "${targets[@]}" 2>/dev/null || true; } |
  while IFS= read -r f; do
    case "$f" in *.min.js) continue ;; esac
    awk -v file="$f" '
      # a string literal, alone or followed by a // or /* comment
      function lit(v) { sub(/[ \t;]*$/, "", v); return v ~ /^"[^"]*"[ \t;]*(\/\/.*|\/\*([^*]|\*+[^*\/])*(\*+\/[ \t;]*)?)?$/ || v ~ /^\047[^\047]*\047[ \t;]*(\/\/.*|\/\*([^*]|\*+[^*\/])*(\*+\/[ \t;]*)?)?$/ || (v ~ /^`[^`]*`[ \t;]*(\/\/.*|\/\*([^*]|\*+[^*\/])*(\*+\/[ \t;]*)?)?$/ && v !~ /^`[^`]*\$\{/) }
      function out(w) { print file ":" FNR " — raw HTML sink (" w ")" }
      /^[ \t]*(\/\/|#|\*|\/\*|<!--)/ { next }
      /dangerouslySetInnerHTML/ { out("dangerouslySetInnerHTML"); next }
      /(^|[ \t])v-html[ \t]*=/ { out("v-html"); next }
      /\{@html[ \t]/ { out("{@html"); next }
      /document\.write(ln)?[ \t]*\(/ { out("document.write"); next }
      /(^|[^|])\|[ \t]*safe([^A-Za-z0-9_]|$)/ { out("|safe"); next }
      /(^|[^A-Za-z0-9_])mark_safe[ \t]*\(/ { out("mark_safe"); next }
      match($0, /\.(innerHTML|outerHTML)[ \t]*\+?=[ \t]*/) {
        w = substr($0, RSTART + 1, 9); rest = substr($0, RSTART + RLENGTH)
        if (rest !~ /^=/ && !lit(rest)) out(w)
        next
      }
      /insertAdjacentHTML[ \t]*\(/ {
        if ($0 !~ /insertAdjacentHTML[ \t]*\([^,]*,[ \t]*("[^"]*"|\047[^\047]*\047|`[^`$]*`)[ \t]*\)/) out("insertAdjacentHTML")
      }' "$f"
  done
}

# Reusable: SQL built from strings (skill Step 6, Medium, "verify"). In code
# files of the source directories and scripts/: a call to execute, executemany,
# query, raw, $queryRawUnsafe or $executeRawUnsafe on a line with a SELECT,
# INSERT, UPDATE or DELETE string joined with +, % (the operator outside the
# string, not a %s placeholder or a LIKE wildcard inside it), .format(, an f-string with { or a template literal with ${.
# Placeholders ($1, ?, %s with a separate argument) and commented lines are not
# findings. A query built on another line is not seen. Prints file:line only.
sql_string_findings() {
  local root="$1" f
  local targets=()
  while IFS= read -r f; do targets+=("$f"); done < <(src_targets "$root" scripts)
  [ "${#targets[@]}" -gt 0 ] || return 0
  { grep -rliE "${DYN_SKIP[@]}" "${DYN_CODE[@]}" -- 'select|insert|update|delete' "${targets[@]}" 2>/dev/null || true; } |
  while IFS= read -r f; do
    awk -v file="$f" '
      /^[ \t]*(\/\/|#|\*|\/\*)/ { next }
      # s: the line with every string literal emptied, so a % inside a string
      # (a LIKE wildcard) is never read as the % operator
      { l = tolower($0); s = l; gsub(/"[^"]*"/, "\"\"", s); gsub(/\047[^\047]*\047/, "\047\047", s) }
      l !~ /(^|[^a-z0-9_])(execute|executemany|query|raw|\$queryrawunsafe|\$executerawunsafe)[ \t]*\(/ { next }
      l !~ /["\047`][ \t]*(select|insert|update|delete)[ \t]/ { next }
      l ~ /["\047`][ \t]*\+/ || l ~ /\+[ \t]*["\047`]/ || s ~ /["\047][ \t]*%[ \t]*[a-z_(]/ || l ~ /["\047]\.format\(/ ||
      (l ~ /(^|[^a-z0-9_])f["\047]/ && l ~ /\{/) || l ~ /\$\{/ { print file ":" FNR " — SQL built from strings (verify)" }' "$f"
  done
}

# Reusable: privileged containers (skill Step 3), ignoring commented lines.
check_privileged() {
  local file="$1"
  grep -vE '^[[:space:]]*#' "$file" 2>/dev/null |
    grep -qE "privileged:[[:space:]]*[\"']?true|--cap-add|cap_add:|SYS_ADMIN|SYS_PTRACE|network_mode:[[:space:]]*[\"']?host|/var/run/docker\\.sock"
}

# Reusable: nginx header findings (skill Step 4). Builds the block tree of an
# nginx config and applies nginx's add_header inheritance rule: a block that
# declares any add_header (or more_set_headers) of its own inherits NONE from
# its parent. Prints one line per problem:
#   MISSING <Header> (server line N)     required header absent in a server
#   VERIFY-TLS Strict-Transport-Security (server line N)   server has no TLS here (Info)
#   DROPPED <server|location|if> line N  a block's own add_header drops inherited required headers
#   DEPRECATED-ONLY (server line N)      X-XSS-Protection is the only protective header
# Files without a server block (snippets) produce no findings. include files are
# read relative to the config's directory. Known limit: a `{` or `}` inside a
# quoted value confuses the block count.
REQUIRED_HEADERS="Content-Security-Policy Strict-Transport-Security X-Content-Type-Options X-Frame-Options Referrer-Policy"
nginx_header_findings() {
  local conf="$1"
  awk -v req="$REQUIRED_HEADERS" -v dir="$(dirname "$conf")" '
    function strip(s) { sub(/(^|[ \t])#.*$/, "", s); return s }
    function hdr(b, name, val) {
      gsub(/["\047]/, "", name); name = tolower(name)
      own[b, name] = 1; hasown[b] = 1
      if (name == "content-security-policy" && tolower(val) ~ /frame-ancestors/) own[b, "x-frame-options"] = 1
    }
    function scan(s, b,   t, name, val, f, l2) {
      if (b == 0) return
      if (s ~ /(^|[ \t;{])add_header[ \t]/) {
        t = s; sub(/^.*add_header[ \t]+/, "", t)
        name = t; sub(/[ \t].*$/, "", name); val = t; sub(/^[^ \t]+/, "", val); hdr(b, name, val)
      }
      if (s ~ /(^|[ \t;{])more_set_headers[ \t]/) {
        t = s; sub(/^.*more_set_headers[ \t]+/, "", t); gsub(/^["\047]/, "", t)
        name = t; sub(/:.*$/, "", name); val = t; sub(/^[^:]*:/, "", val); hdr(b, name, val)
      }
      if (s ~ /(^|[ \t;{])include[ \t]/) {
        f = s; sub(/^.*include[ \t]+/, "", f); sub(/[ \t]*;.*$/, "", f); gsub(/["\047]/, "", f)
        if (f !~ /^\//) f = dir "/" f
        while ((getline l2 < f) > 0) scan(strip(l2), b)
        close(f)
      }
      if (s ~ /listen[ \t].*[ \t]ssl([ \t;]|$)/ || s ~ /(^|[ \t])ssl_certificate[ \t]/) tls[b] = 1
      if (s ~ /(^|[ \t;{])return[ \t]+30[1278]/) redirect[b] = 1
    }
    BEGIN { nreq = split(req, RO, " "); for (i = 1; i <= nreq; i++) R[i] = tolower(RO[i]) }
    {
      s = strip($0); o = index(s, "{")
      if (o > 0) {
        pre = substr(s, 1, o - 1); sub(/^[ \t]+/, "", pre); kind = pre; sub(/[ \t(].*$/, "", kind)
        nb++; type[nb] = kind; parent[nb] = cur; start[nb] = NR; stack[++top] = nb; cur = nb
        rest = substr(s, o + 1)
      } else rest = s
      scan(rest, cur)
      t = rest; nclose = gsub(/\}/, "", t)
      while (nclose-- > 0 && top > 0) { top--; cur = (top > 0 ? stack[top] : 0) }
    }
    END {
      for (b = 1; b <= nb; b++) {
        p = parent[b]
        for (i = 1; i <= nreq; i++) {
          h = R[i]
          if (hasown[b]) eff[b, h] = ((b, h) in own) ? 1 : 0
          else eff[b, h] = (p > 0) ? eff[p, h] : 0
        }
        if (hasown[b]) xss[b] = ((b, "x-xss-protection") in own) ? 1 : 0
        else xss[b] = (p > 0) ? xss[p] : 0
        if (!tls[b] && p > 0 && type[b] != "server") tls[b] = tls[p]
      }
      for (b = 1; b <= nb; b++) {
        if (type[b] == "server" && !redirect[b]) {
          nmiss = 0; want = 0
          for (i = 1; i <= nreq; i++) {
            h = R[i]
            if (h == "strict-transport-security" && !tls[b]) {
              if (!eff[b, h]) print "VERIFY-TLS " RO[i] " (server line " start[b] ")"
              continue
            }
            want++
            if (!eff[b, h]) { print "MISSING " RO[i] " (server line " start[b] ")"; nmiss++ }
          }
          if (nmiss == want && xss[b]) print "DEPRECATED-ONLY (server line " start[b] ")"
        }
        if (hasown[b] && parent[b] > 0 && (type[b] == "server" || type[b] == "location" || type[b] == "if")) {
          drop = 0
          for (i = 1; i <= nreq; i++) if (eff[parent[b], R[i]] && !eff[b, R[i]]) drop = 1
          if (drop) print "DROPPED " type[b] " line " start[b]
        }
      }
    }' "$conf"
}

# Test 1: Env-file scope — exact and pattern forms pass; near-misses fail
cleanup
mkdir -p "$FIXTURES_DIR"
PASS_FORMS=0; FAIL_FORMS=0
for good in '.env' '/.env' '*.env' '**/.env' '.env*'; do
  printf '%s\nnode_modules/\n' "$good" > "$FIXTURES_DIR/.gitignore"
  check_env_gitignored "$FIXTURES_DIR/.gitignore" && PASS_FORMS=$((PASS_FORMS + 1))
done
for badform in '.env.local' '.envrc' 'node_modules/'; do
  printf '%s\n' "$badform" > "$FIXTURES_DIR/.gitignore"
  check_env_gitignored "$FIXTURES_DIR/.gitignore" || FAIL_FORMS=$((FAIL_FORMS + 1))
done
rm -f "$FIXTURES_DIR/.gitignore"
MISSING_FILE=pass
check_env_gitignored "$FIXTURES_DIR/.gitignore" || MISSING_FILE=fail
if [ "$PASS_FORMS" -eq 5 ] && [ "$FAIL_FORMS" -eq 3 ] && [ "$MISSING_FILE" = "fail" ]; then
  assert_pass "env-file scope: 5 ignore forms pass; .env.local/.envrc/unrelated and a missing .gitignore fail"
else
  assert_fail "env scope: pass-forms=$PASS_FORMS/5, fail-forms=$FAIL_FORMS/3, missing .gitignore=$MISSING_FILE (want fail)"
fi

# Test 2: Credential scan — clean source has 0 findings; env-style, Django-style,
# YAML, template-literal and cloud keys are found; vendored code is skipped
cleanup
mkdir -p "$FIXTURES_DIR/backend/routes" "$FIXTURES_DIR/backend/node_modules/x" "$FIXTURES_DIR/config"
cat > "$FIXTURES_DIR/backend/routes/items.js" << 'EOF'
import express from 'express';
const router = express.Router();
export default router;
EOF
CLEAN_COUNT=$(credential_findings "$FIXTURES_DIR/backend" | wc -l | tr -d ' ')
cat > "$FIXTURES_DIR/backend/routes/bad.js" << 'EOF'
const API_KEY="sk_live_abc123def456";
const db_PASSWORD="supersecret";
const apiKey = `sk_live_tmpl7788`;
EOF
printf "SECRET_KEY = 'django-insecure-x9y8z7'\n" > "$FIXTURES_DIR/backend/settings.py"
printf 'api_key: abcdef1234567890\n' > "$FIXTURES_DIR/config/app.yaml"
printf 'const k = "AKIAABCDEFGHIJKLMNOP";\n' > "$FIXTURES_DIR/backend/aws.js"
printf 'const k = "AKIAABCDEFGHIJKLMNOP";\n' > "$FIXTURES_DIR/backend/node_modules/x/i.js"
DIRTY=$(credential_findings "$FIXTURES_DIR")
DIRTY_COUNT=$(printf '%s\n' "$DIRTY" | grep -c . || true)
if [ "$CLEAN_COUNT" -eq 0 ] && [ "$DIRTY_COUNT" -eq 6 ] && ! printf '%s' "$DIRTY" | grep -q node_modules; then
  assert_pass "credentials: clean=0; env, Django, template-literal, YAML and AWS forms found (6); node_modules skipped"
else
  assert_fail "credentials: clean=$CLEAN_COUNT (want 0), dirty=$DIRTY_COUNT (want 6): $DIRTY"
fi

# Test 3: Privileged containers — escalations found; a commented line is not
cleanup
mkdir -p "$FIXTURES_DIR"
printf 'services:\n  backend:\n    build: ./backend\n    # privileged: true\n' > "$FIXTURES_DIR/docker-compose.yml"
CLEAN_PRIV=false
check_privileged "$FIXTURES_DIR/docker-compose.yml" || CLEAN_PRIV=true
CAUGHT=0
for esc in '    privileged: "true"' '    cap_add: [NET_ADMIN]' '    network_mode: host' '      - /var/run/docker.sock:/var/run/docker.sock'; do
  printf 'services:\n  backend:\n    build: ./backend\n%s\n' "$esc" > "$FIXTURES_DIR/docker-compose.yml"
  check_privileged "$FIXTURES_DIR/docker-compose.yml" && CAUGHT=$((CAUGHT + 1))
done
if [ "$CLEAN_PRIV" = true ] && [ "$CAUGHT" -eq 4 ]; then
  assert_pass "container privilege: commented line clean; privileged, cap_add, host network and docker.sock all caught"
else
  assert_fail "privilege: clean=$CLEAN_PRIV (want true), caught=$CAUGHT/4"
fi

# Test 4: Redaction — findings cite file:line and never the value, including
# when the scan is pointed at a single file (grep then omits the filename)
cleanup
mkdir -p "$FIXTURES_DIR/backend/services"
SECRET_VALUE="sk_live_9f8e7d6c5b4a"
printf 'export const cfg = {\n  apiKey: "%s",\n};\n' "$SECRET_VALUE" > "$FIXTURES_DIR/backend/services/pay.js"
DIR_OUT=$(credential_findings "$FIXTURES_DIR/backend")
FILE_OUT=$(credential_findings "$FIXTURES_DIR/backend/services/pay.js")
if printf '%s' "$DIR_OUT" | grep -q 'pay.js:2 — hardcoded secret' && \
   printf '%s' "$FILE_OUT" | grep -q 'pay.js:2 — hardcoded secret' && \
   ! printf '%s%s' "$DIR_OUT" "$FILE_OUT" | grep -q "$SECRET_VALUE"; then
  assert_pass "redaction: pay.js:2 reported for directory and single-file scans, value never printed"
else
  assert_fail "redaction: dir='$DIR_OUT' file='$FILE_OUT' (want pay.js:2, value absent)"
fi

# Test 5: False positives stay out — env references, empty values, booleans,
# numbers and human-readable strings are not secrets
cleanup
mkdir -p "$FIXTURES_DIR/src"
cat > "$FIXTURES_DIR/src/ok.js" << 'EOF'
const password = process.env.DB_PASSWORD;
const API_KEY = "";
export TOKEN=${TOKEN}
RESET_PASSWORD=true
TOKEN_TTL=3600
const label = { password: "Password Here" };
EOF
FP=$(credential_findings "$FIXTURES_DIR/src")
if [ -z "$FP" ]; then
  assert_pass "false positives: env references, empty, boolean, numeric and human-readable values not flagged"
else
  assert_fail "false positives flagged: $FP"
fi

# Test 6: nginx — complete TLS config is clean; each broken variant is flagged
cleanup
mkdir -p "$FIXTURES_DIR/nginx"
HDRS='    add_header Content-Security-Policy "default-src '\''self'\''" always;
    add_header Strict-Transport-Security "max-age=31536000" always;
    add_header X-Content-Type-Options nosniff always;
    add_header X-Frame-Options DENY always;
    add_header Referrer-Policy strict-origin-when-cross-origin always;'
write_conf() {  # NAME BODY
  printf '%s\n' "$2" > "$FIXTURES_DIR/nginx/$1"
}
write_conf good.conf "server {
    listen 443 ssl;
$HDRS
    location ~* \\.(js|css)\$ {
        add_header Cache-Control \"public\";
$HDRS
    }
}"
write_conf drop.conf "server {
    listen 443 ssl;
$HDRS
    location ~* \\.(js|css)\$ {
        add_header Cache-Control \"public\";
    }
}"
write_conf nested.conf "server {
    listen 443 ssl;
$HDRS
    location / {
        add_header Cache-Control x;
        location /api {
            proxy_pass http://app;
        }
    }
}"
write_conf httpdrop.conf "http {
$HDRS
    server {
        listen 443 ssl;
        add_header Cache-Control x;
    }
}"
write_conf commented.conf "server {
    listen 443 ssl;
$(printf '%s\n' "$HDRS" | sed 's/add_header/# add_header/')
}"
write_conf reportonly.conf "server {
    listen 443 ssl;
$(printf '%s\n' "$HDRS" | sed 's/Content-Security-Policy /Content-Security-Policy-Report-Only /')
}"
write_conf framea.conf "server {
    listen 443 ssl;
$(printf '%s\n' "$HDRS" | grep -v X-Frame-Options | sed "s/default-src 'self'/default-src 'self'; frame-ancestors 'none'/")
}"
write_conf notls.conf "server {
    listen 80;
$(printf '%s\n' "$HDRS" | grep -v Strict-Transport)
}"
printf '%s\n' "$HDRS" > "$FIXTURES_DIR/nginx/security-headers.inc"
write_conf include.conf "server {
    listen 443 ssl;
    include security-headers.inc;
}"
write_conf xss.conf "server {
    listen 443 ssl;
    add_header X-XSS-Protection \"1; mode=block\";
}"
write_conf redirect.conf "server {
    listen 80;
    return 301 https://\$host\$request_uri;
}"
write_conf snippet.conf "gzip on;
add_header X-Test yes;"
R_GOOD=$(nginx_header_findings "$FIXTURES_DIR/nginx/good.conf")
R_DROP=$(nginx_header_findings "$FIXTURES_DIR/nginx/drop.conf")
R_NEST=$(nginx_header_findings "$FIXTURES_DIR/nginx/nested.conf")
R_HTTP=$(nginx_header_findings "$FIXTURES_DIR/nginx/httpdrop.conf" | grep '^DROPPED' || true)
R_COMM=$(nginx_header_findings "$FIXTURES_DIR/nginx/commented.conf" | grep -c '^MISSING' || true)
R_RO=$(nginx_header_findings "$FIXTURES_DIR/nginx/reportonly.conf")
R_FA=$(nginx_header_findings "$FIXTURES_DIR/nginx/framea.conf")
R_TLS=$(nginx_header_findings "$FIXTURES_DIR/nginx/notls.conf")
R_INC=$(nginx_header_findings "$FIXTURES_DIR/nginx/include.conf")
R_XSS=$(nginx_header_findings "$FIXTURES_DIR/nginx/xss.conf" | grep '^DEPRECATED' || true)
R_RED=$(nginx_header_findings "$FIXTURES_DIR/nginx/redirect.conf")
R_SNIP=$(nginx_header_findings "$FIXTURES_DIR/nginx/snippet.conf")
NGINX_OK=true
expect() {  # LABEL GOT WANT
  if [ "$2" != "$3" ]; then NGINX_OK=false; printf '  nginx %s: got [%s] want [%s]\n' "$1" "$2" "$3"; fi
}
expect good "$R_GOOD" ""
expect drop "$R_DROP" "DROPPED location line 8"
expect nested "$R_NEST" "DROPPED location line 8"
expect http-level "$R_HTTP" "DROPPED server line 7"
expect commented "$R_COMM" "5"
expect report-only "$R_RO" "MISSING Content-Security-Policy (server line 1)"
expect frame-ancestors "$R_FA" ""
expect no-tls "$R_TLS" "VERIFY-TLS Strict-Transport-Security (server line 1)"
expect include "$R_INC" ""
expect xss-only "$R_XSS" "DEPRECATED-ONLY (server line 1)"
expect redirect "$R_RED" ""
expect snippet "$R_SNIP" ""
if [ "$NGINX_OK" = true ]; then
  assert_pass "nginx: 12 configurations — clean, dropped (location, nested, http→server), commented, report-only, frame-ancestors, no-TLS, include, X-XSS-only, redirect, snippet"
else
  assert_fail "nginx header findings differ from expectations (see lines above)"
fi

# Test 7: Short hardcoded credentials — 4-7 character literals under whole-word
# key names are Medium findings (quoted digits included); near-miss names, bare
# numbers, empty, 3-character, boolean, $-reference and spaced values are not;
# 8+ characters stay with the High rule; values are never printed
cleanup
mkdir -p "$FIXTURES_DIR/src"
cat > "$FIXTURES_DIR/src/admin.js" << 'EOF'
const ORGANIZER_PIN = "4821";
const adminPin = '7731';
const config = { pin_code: "0042" };
if (pin === "1739") { unlock(); }
const passcode = `abc12`;
const password = "hunter2";
const db_password = "hunter22";
const spinner = "abcd";
const pinned = "wxyz";
const tokenizer = "wordpc";
const PIN_LENGTH = 4;
const pin = "";
const pin = "abc";
const userToken = "${TOKEN}";
const secret = "true";
const pin = "12 34";
{ "pin": "9988" }
EOF
SHORT_OUT=$(credential_findings "$FIXTURES_DIR/src" | sed "s|^$FIXTURES_DIR/src/||" | LC_ALL=C sort)
SHORT_WANT=$(printf '%s\n' "admin.js:1 — short hardcoded secret" "admin.js:2 — short hardcoded secret" \
  "admin.js:3 — short hardcoded secret" "admin.js:4 — short hardcoded secret" "admin.js:5 — short hardcoded secret" \
  "admin.js:6 — short hardcoded secret" "admin.js:7 — hardcoded secret" "admin.js:17 — short hardcoded secret" | LC_ALL=C sort)
LEAKED=""
for v in 4821 7731 0042 1739 abc12 hunter2 9988; do
  printf '%s' "$SHORT_OUT" | grep -q -- "$v" && LEAKED="$LEAKED $v"
done
if [ "$SHORT_OUT" = "$SHORT_WANT" ] && [ -z "$LEAKED" ]; then
  assert_pass "short credentials: 7 found (PINs as quoted digits, camelCase, snake_case, comparison, JSON key); spinner/pinned/tokenizer, number, empty, 3-char, boolean, \$-ref and spaced skipped; 8 chars stays High; no value printed"
else
  assert_fail "short credentials: leaked=[${LEAKED# }]
  got:  $(printf '%s' "$SHORT_OUT" | tr '\n' ';')
  want: $(printf '%s' "$SHORT_WANT" | tr '\n' ';')"
fi

# Test 8: Dynamic code execution — eval( and new Function( in source dirs,
# scripts/ and root-level scripts; commented lines, member calls, look-alike
# identifiers, vendored code, minified bundles, non-code files and directories
# outside the scan are not findings
cleanup
mkdir -p "$FIXTURES_DIR/scripts" "$FIXTURES_DIR/src/lib" "$FIXTURES_DIR/src/node_modules/x" "$FIXTURES_DIR/docs"
cat > "$FIXTURES_DIR/scripts/build.mjs" << 'EOF'
const render = new Function("return " + body);
  // eval(previous)
 * eval(doc)
const data = eval(text);
EOF
printf 'model.eval();\nevaluate(x);\nJSON.parse(s);\nwindow.eval(code);\n' > "$FIXTURES_DIR/src/page.js"
printf 'x = ast.literal_eval(s)\n# eval(y)\n' > "$FIXTURES_DIR/src/tool.py"
printf 'eval(x)\n' > "$FIXTURES_DIR/build.js"
printf 'eval(x)\n' > "$FIXTURES_DIR/notes.md"
printf 'eval(x)\n' > "$FIXTURES_DIR/src/notes.md"
printf 'eval(x)\n' > "$FIXTURES_DIR/src/node_modules/x/i.js"
printf 'eval(x)\n' > "$FIXTURES_DIR/src/lib/x.min.js"
printf 'eval(x)\n' > "$FIXTURES_DIR/docs/a.js"
DYN_OUT=$(dynamic_code_findings "$FIXTURES_DIR" | sed "s|^$FIXTURES_DIR/||" | LC_ALL=C sort)
DYN_WANT=$(printf '%s\n' "build.js:1 — dynamic code execution (eval)" \
  "scripts/build.mjs:1 — dynamic code execution (new Function)" "scripts/build.mjs:4 — dynamic code execution (eval)" \
  "src/page.js:4 — dynamic code execution (eval)" | LC_ALL=C sort)
mkdir -p "$FIXTURES_DIR/empty"
DYN_EMPTY=$(dynamic_code_findings "$FIXTURES_DIR/empty")
if [ "$DYN_OUT" = "$DYN_WANT" ] && [ -z "$DYN_EMPTY" ]; then
  assert_pass "dynamic code: new Function, eval, window.eval and a root script found (4); comments, model.eval, evaluate, literal_eval, node_modules, .min.js, .md and docs/ skipped"
else
  assert_fail "dynamic code: empty=[$DYN_EMPTY]
  got:  $(printf '%s' "$DYN_OUT" | tr '\n' ';')
  want: $(printf '%s' "$DYN_WANT" | tr '\n' ';')"
fi

# Test 9: Credentials in git history — a secret added and later removed is still
# found, by commit and file, never by value; vendored paths and a clean history
# are not findings; no repository is not assessed
cleanup
git_init_main "$FIXTURES_DIR"
mkdir -p "$FIXTURES_DIR/src" "$FIXTURES_DIR/node_modules/x"
printf 'const label = "ok";\n' > "$FIXTURES_DIR/src/app.js"
git_commit_days_ago "$FIXTURES_DIR" 3 "clean start"
printf 'const label = "ok";\nconst api_key = "hist0ryLeak9x";\n' > "$FIXTURES_DIR/src/app.js"
printf 'const client_secret = "vend0redLeak9x";\n' > "$FIXTURES_DIR/node_modules/x/i.js"
git_commit_days_ago "$FIXTURES_DIR" 2 "add key"
printf 'const label = "ok";\nconst api_key = process.env.API_KEY;\n' > "$FIXTURES_DIR/src/app.js"
printf 'const client_secret = process.env.VENDOR_SECRET;\n' > "$FIXTURES_DIR/node_modules/x/i.js"
git_commit_days_ago "$FIXTURES_DIR" 1 "move key to env"
ADDED=$(git -C "$FIXTURES_DIR" log --format=%h --diff-filter=M -1 --skip=1 -- src/app.js)
HIST_OUT=$(history_findings "$FIXTURES_DIR")
HIST_WANT="src/app.js (commit $ADDED) — credential in git history"
CUR_OUT=$(credential_findings "$FIXTURES_DIR/src")
mkdir -p "$FIXTURES_DIR/../security-audit-norepo"
NOREPO_RC=0; history_findings "$FIXTURES_DIR/../security-audit-norepo" >/dev/null || NOREPO_RC=$?
rm -rf "$FIXTURES_DIR/../security-audit-norepo"
if [ "$HIST_OUT" = "$HIST_WANT" ] && [ -z "$CUR_OUT" ] && [ "$NOREPO_RC" -eq 2 ] &&
   ! printf '%s' "$HIST_OUT" | grep -q 'hist0ryLeak9x' && ! printf '%s' "$HIST_OUT" | grep -q 'vend0redLeak9x'; then
  assert_pass "git history: a removed secret is found by commit and file, never by value; node_modules skipped; no repository is not assessed (exit 2)"
else
  assert_fail "git history: norepo_rc=$NOREPO_RC current=[$CUR_OUT]
  got:  $(printf '%s' "$HIST_OUT" | tr '\n' ';')
  want: $HIST_WANT"
fi

# Test 9b: History calibration — a line still in the tree is the current scan's
# finding, not history's; in code only a quoted literal counts (an identifier
# is not a secret); in a config file an unquoted value still counts; a byte
# that is not UTF-8 neither breaks the scan nor hides a finding
cleanup
git_init_main "$FIXTURES_DIR"
mkdir -p "$FIXTURES_DIR/src" "$FIXTURES_DIR/config"
printf 'const label = "ok";\n' > "$FIXTURES_DIR/src/app.js"
git_commit_days_ago "$FIXTURES_DIR" 3 "clean start"
printf 'const label = "ok";\nconst api_key = "stillHere9x";\nconst token = sessionToken12;\n' > "$FIXTURES_DIR/src/app.js"
printf 'API_KEY=unqu0tedLeak9x\n' > "$FIXTURES_DIR/config/prod.env"
printf 'caf\351 = 1\nconst secret = "latin1Leak9x";\n' > "$FIXTURES_DIR/src/legacy.js"
git_commit_days_ago "$FIXTURES_DIR" 2 "add keys"
printf 'const label = "ok";\nconst api_key = "stillHere9x";\n' > "$FIXTURES_DIR/src/app.js"
rm -f "$FIXTURES_DIR/config/prod.env" "$FIXTURES_DIR/src/legacy.js"
git_commit_days_ago "$FIXTURES_DIR" 1 "remove keys"
ADDED=$(git -C "$FIXTURES_DIR" log --format=%h -1 --skip=1)
CAL_ERR="$(mktemp)"
CAL_RC=0; CAL_OUT=$(history_findings "$FIXTURES_DIR" 2>"$CAL_ERR") || CAL_RC=$?
CAL_WANT="config/prod.env (commit $ADDED) — credential in git history
src/legacy.js (commit $ADDED) — credential in git history"
CAL_STDERR=$(cat "$CAL_ERR"); rm -f "$CAL_ERR"
if [ "$(printf '%s\n' "$CAL_OUT" | sort)" = "$CAL_WANT" ] && [ "$CAL_RC" -eq 0 ] && [ -z "$CAL_STDERR" ]; then
  assert_pass "git history calibration: still-present and identifier lines skipped; unquoted config value and a non-UTF-8 file found; no error"
else
  assert_fail "git history calibration: rc=$CAL_RC stderr=[$CAL_STDERR]
  got:  $(printf '%s' "$CAL_OUT" | tr '\n' ';')
  want: $(printf '%s' "$CAL_WANT" | tr '\n' ';')"
fi

# Test 9c: History noise — a name that refers to a secret (secretName, SecretId,
# a key file path), AWS's published example key and a placeholder value are not
# findings; a 100 KB minified line still in the tree is skipped without an
# error; a real secret removed beside them is still found
# The long line is filled with "a", never "x": xxxx is a placeholder, and the
# placeholder filter would hide a broken still-in-tree check (M98).
cleanup
git_init_main "$FIXTURES_DIR"
mkdir -p "$FIXTURES_DIR/src"
printf 'const label = "ok";\n' > "$FIXTURES_DIR/src/app.js"
git_commit_days_ago "$FIXTURES_DIR" 3 "clean start"
{
  printf 'const secretName = "prod-db-credentials";\n'
  printf 'const SecretId = "arn-prod-db-secret";\n'
  printf 'private_key_file = "/etc/keys/app.pem"\n'
  printf 'const accessKeyId = "AKIAIOSFODNN7EXAMPLE";\n'
  printf 'const password = "changeme-please";\n'
} > "$FIXTURES_DIR/src/refs.js"
printf 'const client_secret = "r3alLeak9xQ";\n' > "$FIXTURES_DIR/src/real.js"
awk 'BEGIN { printf "var a=\""; for (i = 0; i < 100000; i++) printf "a"; print "\";const api_key = \"minif1edLeak9x\";" }' > "$FIXTURES_DIR/src/bundle.min.js"
git_commit_days_ago "$FIXTURES_DIR" 2 "add refs"
rm -f "$FIXTURES_DIR/src/refs.js" "$FIXTURES_DIR/src/real.js"
git_commit_days_ago "$FIXTURES_DIR" 1 "remove refs"
ADDED=$(git -C "$FIXTURES_DIR" log --format=%h -1 --skip=1)
NOISE_ERR="$(mktemp)"
NOISE_RC=0; NOISE_OUT=$(history_findings "$FIXTURES_DIR" 2>"$NOISE_ERR") || NOISE_RC=$?
NOISE_WANT="src/real.js (commit $ADDED) — credential in git history"
NOISE_STDERR=$(cat "$NOISE_ERR"); rm -f "$NOISE_ERR"
if [ "$NOISE_OUT" = "$NOISE_WANT" ] && [ "$NOISE_RC" -eq 0 ] && [ -z "$NOISE_STDERR" ]; then
  assert_pass "git history noise: reference names, the AWS example key, placeholders and a long minified line skipped; a real secret found"
else
  assert_fail "git history noise: rc=$NOISE_RC stderr=[$(printf '%s' "$NOISE_STDERR" | head -2 | tr '\n' ';')]
  got:  $(printf '%s' "$NOISE_OUT" | tr '\n' ';')
  want: $NOISE_WANT"
fi

# Test 10: Public-prefix secrets — a secret-named variable behind a browser
# prefix, and service_role in front-end code, are High; anon and publishable
# keys pass, as does service_role in server code
cleanup
mkdir -p "$FIXTURES_DIR/frontend/src" "$FIXTURES_DIR/server" "$FIXTURES_DIR/app/components"
cat > "$FIXTURES_DIR/.env.example" << 'EOF'
NEXT_PUBLIC_SUPABASE_URL=
NEXT_PUBLIC_SUPABASE_ANON_KEY=
VITE_STRIPE_PUBLISHABLE_KEY=
NEXT_PUBLIC_SUPABASE_SERVICE_ROLE_KEY=
VITE_GITHUB_TOKEN=
SUPABASE_SERVICE_ROLE_KEY=
VITE_AUTH_TOKEN_URL=
NEXT_PUBLIC_PASSWORD_MIN_LENGTH=
EOF
cat > "$FIXTURES_DIR/frontend/src/client.ts" << 'EOF'
const url = import.meta.env.VITE_SUPABASE_URL;
const key = import.meta.env.REACT_APP_ADMIN_PASSWORD;
const t = env.VITE_TOKEN_ENDPOINT || env.VITE_API_TOKEN;
EOF
printf 'const role = "service_role";\n' > "$FIXTURES_DIR/app/components/Admin.tsx"
printf 'const admin = createClient(url, process.env.SUPABASE_SERVICE_ROLE_KEY);\n' > "$FIXTURES_DIR/server/db.js"
printf 'export const x = process.env.EXPO_PUBLIC_PRIVATE_KEY;\n' > "$FIXTURES_DIR/app/components/keys.js"
PUB_OUT=$(public_secret_findings "$FIXTURES_DIR" | sed "s|^$FIXTURES_DIR/||" | LC_ALL=C sort)
PUB_WANT=$(printf '%s\n' ".env.example:4 — secret behind a public prefix" ".env.example:5 — secret behind a public prefix" \
  "app/components/Admin.tsx:1 — service_role key in front-end code" "app/components/keys.js:1 — secret behind a public prefix" \
  "frontend/src/client.ts:2 — secret behind a public prefix" "frontend/src/client.ts:3 — secret behind a public prefix" | LC_ALL=C sort)
if [ "$PUB_OUT" = "$PUB_WANT" ]; then
  assert_pass "public prefix: SERVICE_ROLE, TOKEN, PASSWORD and PRIVATE behind NEXT_PUBLIC_, VITE_, REACT_APP_ and EXPO_PUBLIC_ found, service_role in a component found; ANON_KEY, PUBLISHABLE_KEY, URL, names of a token's URL or a password's length, and server-side service_role pass"
else
  assert_fail "public prefix:
  got:  $(printf '%s' "$PUB_OUT" | tr '\n' ';')
  want: $(printf '%s' "$PUB_WANT" | tr '\n' ';')"
fi

# Test 11: Password storage — a fast hash of a password, or a password stored
# from the request with no hashing in the file, is High; bcrypt, argon2,
# scrypt and pbkdf2 files, and fast hashes of other values, pass
cleanup
mkdir -p "$FIXTURES_DIR/src" "$FIXTURES_DIR/api"
cat > "$FIXTURES_DIR/src/auth.py" << 'EOF'
import hashlib
digest = hashlib.sha256(password.encode()).hexdigest()
etag = hashlib.md5(body).hexdigest()
# hashlib.md5(password)
EOF
cat > "$FIXTURES_DIR/src/user.js" << 'EOF'
const h = crypto.createHash('md5').update(pwd).digest('hex');
user.password = req.body.password;
EOF
cat > "$FIXTURES_DIR/src/safe.js" << 'EOF'
import bcrypt from 'bcrypt';
const h = crypto.createHash('sha1').update(password).digest('hex');
user.password = await bcrypt.hash(req.body.password, 12);
EOF
cat > "$FIXTURES_DIR/api/kdf.py" << 'EOF'
key = hashlib.pbkdf2_hmac('sha256', password.encode(), salt, 600000)
EOF
cat > "$FIXTURES_DIR/api/store.rb" << 'EOF'
User.create(email: params[:email], password: params[:password])
EOF
printf "import { hashPassword } from './crypto.js';\nconst record = { password: req.body.password };\n" > "$FIXTURES_DIR/api/register.js"
cat > "$FIXTURES_DIR/src/reset.js" << 'EOF'
user.passwordResetToken = crypto.createHash('sha256').update(resetToken).digest('hex');
user.passwordHash = crypto.createHash('sha256').update(passwordResetToken + password).digest('hex');
EOF
PW_OUT=$(password_hash_findings "$FIXTURES_DIR" | sed "s|^$FIXTURES_DIR/||" | LC_ALL=C sort)
PW_WANT=$(printf '%s\n' "api/store.rb:1 — password stored in plain text" "src/auth.py:2 — password hashed with a fast hash" \
  "src/user.js:1 — password hashed with a fast hash" "src/user.js:2 — password stored in plain text" \
  "src/reset.js:2 — password hashed with a fast hash" | LC_ALL=C sort)
if [ "$PW_OUT" = "$PW_WANT" ]; then
  assert_pass "passwords: sha256 and md5 of a password and two plain-text stores found; bcrypt and pbkdf2 files, a store beside hashPassword, md5 of a body, a hashed reset token and a comment pass"
else
  assert_fail "passwords:
  got:  $(printf '%s' "$PW_OUT" | tr '\n' ';')
  want: $(printf '%s' "$PW_WANT" | tr '\n' ';')"
fi

# Test 12: Raw HTML sinks — non-literal innerHTML, outerHTML and
# insertAdjacentHTML, dangerouslySetInnerHTML, v-html, {@html, document.write,
# |safe and mark_safe are Medium; literal-only assignments are not findings
cleanup
mkdir -p "$FIXTURES_DIR/src/templates" "$FIXTURES_DIR/src/node_modules/x"
cat > "$FIXTURES_DIR/src/view.js" << 'EOF'
el.innerHTML = "";
el.innerHTML = '<b>x</b>';
el.innerHTML = `<i>static</i>`;
el.innerHTML = comment.body;
el.outerHTML = `<p>${name}</p>`;
el.insertAdjacentHTML('beforeend', row);
el.insertAdjacentHTML('beforeend', '<hr>');
el.innerHTML += "<br>";
document.write(location.hash);
// el.innerHTML = comment.body;
el.textContent = comment.body;
el.innerHTML = "<p>ok</p>"; // reset
el.innerHTML = '<b>x</b>'; /* note */
const show = enabled || safe;
el.innerHTML = draft; // TODO
el.innerHTML = "" /* clear */ + userHtml;
el.innerHTML = "" /* a */ + userHtml /* b */;
el.innerHTML = "<hr>"; /* spans
EOF
printf '<div dangerouslySetInnerHTML={{ __html: post }} />\n' > "$FIXTURES_DIR/src/Post.jsx"
printf '<div v-html="bio"></div>\n<p>{{ bio }}</p>\n' > "$FIXTURES_DIR/src/Bio.vue"
printf '{@html note}\n' > "$FIXTURES_DIR/src/Note.svelte"
printf '<p>{{ bio|safe }}</p>\n<p>{{ bio }}</p>\n<p>{{ unsafe_count }}</p>\n' > "$FIXTURES_DIR/src/templates/bio.html"
printf 'return mark_safe(text)\n' > "$FIXTURES_DIR/src/views.py"
printf 'el.innerHTML = x;\n' > "$FIXTURES_DIR/src/node_modules/x/i.js"
HTML_OUT=$(html_sink_findings "$FIXTURES_DIR" | sed "s|^$FIXTURES_DIR/||" | LC_ALL=C sort)
HTML_WANT=$(printf '%s\n' "src/view.js:4 — raw HTML sink (innerHTML)" "src/view.js:5 — raw HTML sink (outerHTML)" \
  "src/view.js:15 — raw HTML sink (innerHTML)" "src/view.js:16 — raw HTML sink (innerHTML)" "src/view.js:17 — raw HTML sink (innerHTML)" \
  "src/view.js:6 — raw HTML sink (insertAdjacentHTML)" "src/view.js:9 — raw HTML sink (document.write)" \
  "src/Post.jsx:1 — raw HTML sink (dangerouslySetInnerHTML)" "src/Bio.vue:1 — raw HTML sink (v-html)" \
  "src/Note.svelte:1 — raw HTML sink ({@html)" "src/templates/bio.html:1 — raw HTML sink (|safe)" \
  "src/views.py:1 — raw HTML sink (mark_safe)" | LC_ALL=C sort)
if [ "$HTML_OUT" = "$HTML_WANT" ]; then
  assert_pass "HTML sinks: 12 found (innerHTML four times: one with a trailing comment, two with code after a closed block comment; outerHTML template, insertAdjacentHTML, document.write, dangerouslySetInnerHTML, v-html, {@html, |safe, mark_safe); empty, quoted, static-template and += literal assignments, a literal with a trailing comment, JS || safe, textContent, comments and node_modules pass"
else
  assert_fail "HTML sinks:
  got:  $(printf '%s' "$HTML_OUT" | tr '\n' ';')
  want: $(printf '%s' "$HTML_WANT" | tr '\n' ';')"
fi

# Test 13: SQL built from strings — a query call whose SQL string is joined
# with +, %, .format(, an f-string or a template literal is Medium ("verify");
# placeholders ($1, ?, %s with a separate argument) are not findings
cleanup
mkdir -p "$FIXTURES_DIR/src" "$FIXTURES_DIR/api"
cat > "$FIXTURES_DIR/src/repo.js" << 'EOF'
db.query("SELECT * FROM items WHERE id = " + id);
db.query(`DELETE FROM items WHERE id = ${id}`);
db.query("SELECT * FROM items WHERE id = $1", [id]);
prisma.$queryRawUnsafe(`UPDATE users SET name = '${name}'`);
knex.raw('select * from t where a = ?', [a]);
db.query("SELECT 1");
EOF
cat > "$FIXTURES_DIR/api/repo.py" << 'EOF'
cur.execute(f"SELECT * FROM users WHERE name = '{name}'")
cur.execute("INSERT INTO t VALUES (%s)" % value)
cur.execute("delete from t where id = {}".format(i))
cur.execute("SELECT * FROM users WHERE name = %s", (name,))
# cur.execute("SELECT " + x)
cur.execute("SELECT * FROM users WHERE name LIKE '%admin%'")
cur.execute("SELECT * FROM t WHERE a LIKE '% x' AND b = '%s'" % v)
EOF
SQL_OUT=$(sql_string_findings "$FIXTURES_DIR" | sed "s|^$FIXTURES_DIR/||" | LC_ALL=C sort)
SQL_WANT=$(printf '%s\n' "src/repo.js:1 — SQL built from strings (verify)" "src/repo.js:2 — SQL built from strings (verify)" \
  "src/repo.js:4 — SQL built from strings (verify)" "api/repo.py:1 — SQL built from strings (verify)" \
  "api/repo.py:2 — SQL built from strings (verify)" "api/repo.py:3 — SQL built from strings (verify)" \
  "api/repo.py:7 — SQL built from strings (verify)" | LC_ALL=C sort)
if [ "$SQL_OUT" = "$SQL_WANT" ]; then
  assert_pass "SQL strings: + join, template literal, \$queryRawUnsafe, f-string, % twice (one beside a LIKE wildcard) and .format found (7); \$1, ?, %s with arguments, a constant, a LIKE wildcard in a constant and a comment pass"
else
  assert_fail "SQL strings:
  got:  $(printf '%s' "$SQL_OUT" | tr '\n' ';')
  want: $(printf '%s' "$SQL_WANT" | tr '\n' ';')"
fi

# Summary
TOTAL=$((PASS_COUNT + FAIL_COUNT))
printf "\nascent-security-audit tests: %s/%s PASS\n" "$PASS_COUNT" "$TOTAL"
[ "$FAIL_COUNT" -eq 0 ] || exit 1
