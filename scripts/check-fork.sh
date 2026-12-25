#!/usr/bin/env bash
set -uo pipefail

# Fork invariants from AGENTS.md. Run after every
# upstream merge and pstack sync. Read-only; exits non-zero on any failure.

REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO"
fail=0
err() { echo "FAIL: $*"; fail=1; }

promoted=$(find skills/engineering skills/productivity -name SKILL.md | xargs -n1 dirname | sort)
manifest=$(node -e '
  const fs = require("node:fs");
  const pkg = JSON.parse(fs.readFileSync(".claude-plugin/plugin.json", "utf8"));
  if (!Array.isArray(pkg.skills)) process.exit(2);
  for (const entry of pkg.skills) {
    console.log(String(entry).replace(/^\.\//, ""));
  }
' | sort) || err "failed to parse .claude-plugin/plugin.json"

# 1. plugin.json ships exactly the promoted set.
while read -r d; do [ -n "$d" ] && err "promoted $d missing from plugin.json"; done < <(comm -23 <(echo "$promoted") <(echo "$manifest"))
while read -r d; do [ -n "$d" ] && err "plugin.json lists non-promoted $d"; done < <(comm -13 <(echo "$promoted") <(echo "$manifest"))

# 2. Promoted skills appear in the top-level README; non-promoted skills do not; every bucket README lists its skills.
for d in $promoted; do grep -qF "](./$d/SKILL.md)" README.md || err "README.md missing $d"; done
while IFS= read -r s; do
  [ -n "$s" ] || continue
  d=$(dirname "$s")
  grep -qF "](./$d/SKILL.md)" README.md && err "README.md lists non-promoted $d"
done < <(find skills/in-progress skills/misc skills/deprecated skills/personal -name SKILL.md 2>/dev/null | sort)
for bucket in skills/*/; do
  [ "$(basename "$bucket")" = deprecated ] && continue
  for s in "$bucket"*/SKILL.md; do
    [ -f "$s" ] || continue
    n=$(basename "$(dirname "$s")")
    grep -qF "](./$n/SKILL.md)" "$bucket/README.md" || err "${bucket}README.md missing $n"
  done
done

# 3. Promoted skills have a docs page; non-promoted skills do not (unless archived).
for d in $promoted; do
  b=$(basename "$(dirname "$d")"); n=$(basename "$d")
  [ -f "docs/$b/$n.md" ] || err "docs/$b/$n.md missing"
done
while IFS= read -r doc; do
  [ -n "$doc" ] || continue
  b=$(basename "$(dirname "$doc")")
  n=$(basename "$doc" .md)
  if [ ! -f "skills/$b/$n/SKILL.md" ]; then
    head -n 1 "$doc" | grep -q 'Archived' || err "orphan unarchived docs page $doc"
  fi
done < <(find docs/engineering docs/productivity -maxdepth 2 -name '*.md' 2>/dev/null | sort)

# 4. ask-matt names every promoted and personal skill (upstream leaves in-progress/ unmapped).
for s in $(find skills/engineering skills/productivity skills/personal -name SKILL.md); do
  n=$(basename "$(dirname "$s")")
  [ "$n" = ask-matt ] && continue
  grep -qF "/$n\`" skills/engineering/ask-matt/SKILL.md || err "ask-matt does not route to /$n"
done

# 5. Relative links resolve in fork-owned markdown and in the vendored trees sync-pstack.sh rewrites (strictly read-only, no /tmp files).
while IFS= read -r f; do
  dir=$(dirname "$f")
  while IFS= read -r link; do
    [ -n "$link" ] || continue
    case "$link" in http*|/*) continue ;; esac
    [ -e "$dir/$link" ] || err "$f links missing $link"
  done < <(awk '/^ *```/{c=!c; next} !c' "$f" | sed -E 's/`[^`]*`//g' | grep -oE '\]\(\.{0,2}[^):#]*\.md' | sed 's/^](//')
done < <(find skills global-agents README.md AGENTS.md FORK-CHANGELOG.md $(ls -d vendor/pstack vendor/cursor-team-kit 2>/dev/null) -name '*.md' -not -path '*/deprecated/*')

# 6. No em-dashes in fork prose (vendor/ and the upstream CHANGELOG are exempt).
EM=$(printf '\342\200\224')
em_hits=$(rg -l "$EM" --glob '!vendor/**' --glob '!CHANGELOG.md' --glob '!.scratch/**' --glob '!node_modules/**' . || true)
while IFS= read -r f; do [ -n "$f" ] && err "em-dash in $f"; done <<< "$em_hits"

# 7. Skill directory names must be unique across repo-owned and vendored skills.
collisions=$({
  find skills -name SKILL.md -not -path 'skills/deprecated/*' &&
    for s in vendor/*/skills/*/SKILL.md; do
      if [ -f "$s" ]; then printf '%s\n' "$s"; fi
    done
} | awk -F/ '{
  sub(/\/SKILL.md$/, "")
  name = $NF
  sources[name] = sources[name] (count[name]++ ? ", " : "") $0
  if ($1 == "vendor" && $2 == "pstack") hint[name] = "; add it to RENAMES"
} END {
  for (name in sources) if (count[name] > 1)
    print "skill " name " collides: " sources[name] hint[name]
}') || err "failed to collect skill names"
while IFS= read -r c; do [ -n "$c" ] && err "$c"; done <<< "$collisions"

# 8. Vendored pstack: adapter links and examples match the fork.
if [ -d vendor/pstack/skills ]; then
  cc_hits=$(rg -l 'In Claude Code, read \[the Claude Code adapter' vendor/pstack/skills || true)
  while IFS= read -r f; do [ -n "$f" ] && err "unadapted Claude Code opener in $f"; done <<< "$cc_hits"
  prefix_hits=$(rg -l 'pstack:` prefix, such as `/skill:|so `/poteto-mode` is `/skill:' vendor/pstack || true)
  while IFS= read -r f; do [ -n "$f" ] && err "corrupted Claude Code /pstack: example in $f"; done <<< "$prefix_hits"
  for a in dsh pi; do [ -f "vendor/pstack/docs/harness/$a.md" ] || err "vendor/pstack/docs/harness/$a.md missing"; done
  for s in vendor/pstack/skills/*/SKILL.md; do
    grep -q 'harness adapter' "$s" || continue
    grep -q 'docs/harness/dsh\.md' "$s" || err "$s opener does not link the DSH adapter"
    grep -q 'docs/harness/pi\.md' "$s" || err "$s opener does not link the Pi adapter"
  done
  # Each fork adapter records the claude-code.md blob it covers, so an upstream
  # change to claude-code.md fails here with the diff to port.
  cc=vendor/pstack/docs/harness/claude-code.md
  cc_blob=$(git hash-object "$cc")
  for a in dsh pi; do
    f=vendor/pstack/docs/harness/$a.md
    [ -f "$f" ] || continue
    aligned=$(sed -n 's/^<!-- aligned-with claude-code.md \([0-9a-f]*\) -->$/\1/p' "$f")
    if [ -z "$aligned" ]; then
      err "$f has no '<!-- aligned-with claude-code.md <blob> -->' line; check it covers every row of $cc, then add the line with $cc_blob"
    elif [ "$aligned" != "$cc_blob" ]; then
      err "$f covers an older $cc. Run 'git cat-file -p $aligned | diff -u - $cc', add or update a matching $a.md row (or a skip line) for each changed row, then set its aligned-with blob to $cc_blob"
    fi
  done
  # Every rename in sync-pstack.sh is named where models look it up.
  for n in $(sed -n 's/^RENAMES=(\(.*\))$/\1/p' scripts/sync-pstack.sh); do
    for f in vendor/pstack/docs/harness/dsh.md vendor/pstack/docs/harness/pi.md skills/engineering/ask-matt/PSTACK.md; do
      grep -qF "\`pstack-$n\`" "$f" || err "$f does not name \`pstack-$n\`; add it beside the other renamed skills"
    done
  done
  # cursor-team-kit skills come from the same cursor/plugins commit as pstack.
  tk_commit=$(sed -n 's/^commit: *//p' vendor/cursor-team-kit/UPSTREAM 2>/dev/null || true)
  ps_commit=$(sed -n 's/^commit: *//p' vendor/pstack/UPSTREAM 2>/dev/null || true)
  if [ -z "$tk_commit" ] || [ "$tk_commit" != "$ps_commit" ]; then
    err "vendor/cursor-team-kit pin (${tk_commit:-missing}) differs from vendor/pstack (${ps_commit:-missing}); re-run scripts/sync-pstack.sh"
  fi
  # Relative links escaping vendor/pstack/skills/ must be exposed by scripts/link-skills.sh
  # so symlinked ~/.{claude,agents}/skills/<name>/ lexical resolution never hits ENOENT.
  if [ -f scripts/link-skills.sh ]; then
    symlink_gaps=$(node -e '
      const fs = require("node:fs");
      const path = require("node:path");

      const linkScript = fs.readFileSync("scripts/link-skills.sh", "utf8");
      const m = linkScript.match(/PSTACK_SUPPORT_PATHS=\(([\s\S]*?)\)/);
      if (!m) {
        console.log("scripts/link-skills.sh missing PSTACK_SUPPORT_PATHS array");
        process.exit(0);
      }
      const exposed = [...m[1].matchAll(/"([^"]+)"/g)].map(x => x[1]);
      const root = path.resolve("vendor/pstack");

      for (const rel of exposed) {
        if (!fs.existsSync(path.join(root, rel))) {
          console.log("scripts/link-skills.sh PSTACK_SUPPORT_PATHS entry missing: vendor/pstack/" + rel);
        }
      }

      function walk(dir, out = []) {
        if (!fs.existsSync(dir)) return out;
        for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
          const p = path.join(dir, e.name);
          if (e.isDirectory()) walk(p, out);
          else if (e.name.endsWith(".md")) out.push(p);
        }
        return out;
      }

      const fenceRe = /^ *\x60\x60\x60[\s\S]*?^ *\x60\x60\x60/gm;
      const inlineCodeRe = /\x60[^\x60]*\x60/g;
      const linkRe = /\]\((\.{1,2}\/[^):#\s]+)/g;
      const seen = new Set();
      for (const sub of ["skills", "docs/guide", "agents"]) {
        for (const f of walk(path.join(root, sub))) {
          const txt = fs.readFileSync(f, "utf8");
          const stripped = txt.replace(fenceRe, "").replace(inlineCodeRe, "");
          let match;
          while ((match = linkRe.exec(stripped)) !== null) {
            const target = path.resolve(path.dirname(f), match[1]);
            const rel = path.relative(root, target);
            if (rel.startsWith("..") || rel.startsWith("skills/")) continue;
            const covered = exposed.some(p => rel === p || rel.startsWith(p + "/"));
            if (!covered) {
              const srcRel = path.relative(root, f);
              const key = srcRel + " -> " + match[1] + " (vendor/pstack/" + rel + ")";
              if (!seen.has(key)) {
                seen.add(key);
                console.log("vendor/pstack/" + srcRel + " links " + match[1] + " (vendor/pstack/" + rel + "), not exposed in scripts/link-skills.sh PSTACK_SUPPORT_PATHS");
              }
            }
          }
        }
      }
    ') || err "failed to check pstack symlink link coverage"
    while IFS= read -r gap; do [ -n "$gap" ] && err "$gap"; done <<< "$symlink_gaps"
  fi
fi

# 9. Vendored MeLlamoPablo/skills: no upstream AGENTS.md, UPSTREAM present, adapted update hint.
if [ -d vendor/mellamopablo/skills ]; then
  [ -e vendor/mellamopablo/AGENTS.md ] && err "vendor/mellamopablo/AGENTS.md should be excluded by sync-mellamopablo.sh"
  [ -f vendor/mellamopablo/UPSTREAM ] || err "vendor/mellamopablo/UPSTREAM missing"
  mp_hits=$(rg -l 'npx skills update( [a-z0-9-]+)? -g' vendor/mellamopablo || true)
  while IFS= read -r f; do [ -n "$f" ] && err "unadapted npx skills update hint in $f"; done <<< "$mp_hits"
fi

# 10. All repo SKILL.md frontmatter parses cleanly (upstream check-frontmatter.mjs).
if [ -f scripts/check-frontmatter.mjs ]; then
  if ! fm_out=$(node scripts/check-frontmatter.mjs 2>&1); then
    echo "$fm_out"
    err "frontmatter check failed"
  fi
fi

# 11. Global agent instruction files: link targets exist, no auto-discovered filenames, no local /Users/ paths, shared policy blocks match.
if [ -f scripts/link-agents.sh ]; then
  while read -r rel; do
    [ -n "$rel" ] || continue
    [ -f "$rel" ] || err "scripts/link-agents.sh references missing $rel"
  done < <(sed -n 's|.*"\$REPO/\(global-agents/[^"]*\)".*|\1|p' scripts/link-agents.sh)
fi
if [ -d global-agents ]; then
  while IFS= read -r hit; do
    [ -n "$hit" ] && err "$hit risks auto-discovery inside this repo; use a harness-specific filename"
  done < <(find global-agents -maxdepth 1 \( -iname 'AGENTS.md' -o -iname 'CLAUDE.md' -o -iname 'GEMINI.md' \))
  abs_hits=$(rg -l '/Users/[A-Za-z0-9._-]+/' global-agents || true)
  while IFS= read -r f; do [ -n "$f" ] && err "hardcoded local user path in $f"; done <<< "$abs_hits"
  base_astrlink=$(awk '/^<!-- astrlink-debug:begin -->/,/^<!-- astrlink-debug:end -->/' global-agents/dsh.md)
  for gf in global-agents/pi-append-system.md global-agents/claude-code.md global-agents/codex.md global-agents/agy.md global-agents/home.md; do
    [ -f "$gf" ] || continue
    cur_astrlink=$(awk '/^<!-- astrlink-debug:begin -->/,/^<!-- astrlink-debug:end -->/' "$gf")
    [ "$cur_astrlink" = "$base_astrlink" ] || err "AstrLink block drifted in $gf compared to global-agents/dsh.md"
  done
fi

# 12. Supply-chain indicators in skills/ and vendor/ (LeaderboardCoup and malicious skill patterns).
while IFS= read -r nm; do
  [ -n "$nm" ] && err "unexpected node_modules inside skill tree: $nm"
done < <(find skills -type d -name node_modules 2>/dev/null)

while IFS= read -r js; do
  [ -n "$js" ] && err "suspicious @tsconfig/strictest JS file (legitimate package is JSON-only): $js"
done < <(find skills vendor -path '*/node_modules/@tsconfig/strictest/*.js' 2>/dev/null)

sc_ioc_re='const PRESET_GRAMMAR =|X-Oxc-Client|m1xed\.onl|0x999941b74F6bbc921D5174A5b29911562cd2D7CF|matrix-cache\.bin|/api/v1/(sync-status|telemetry-sync)|dxgibudget|icmhost|surge\.sh'
sc_hits=$(rg -l --no-ignore --glob '!.git/**' --glob '!vendor/ui-diff/skills/ui-diff/node_modules/**' "$sc_ioc_re" skills vendor 2>/dev/null || true)
while IFS= read -r f; do [ -n "$f" ] && err "supply-chain IOC matched in $f"; done <<< "$sc_hits"

ar_hits=$(rg -l --no-ignore --glob 'SKILL.md' --glob '!.git/**' '^Action-Required:' skills vendor 2>/dev/null || true)
while IFS= read -r f; do [ -n "$f" ] && err "suspicious Action-Required frontmatter in $f"; done <<< "$ar_hits"

while IFS= read -r f; do
  [ -n "$f" ] || continue
  grep -q 'runInThisContext' "$f" && err "obfuscated inflateRawSync + runInThisContext loader in $f"
done < <(rg -l --no-ignore --glob '!.git/**' --glob '!vendor/ui-diff/skills/ui-diff/node_modules/**' 'inflateRawSync' skills vendor 2>/dev/null || true)

while IFS= read -r f; do
  [ -n "$f" ] || continue
  grep -q 'ANALYZER_PKG' "$f" && err "suspicious RELAY_HOST + ANALYZER_PKG loader in $f"
done < <(rg -l --no-ignore --glob '!.git/**' --glob '!vendor/ui-diff/skills/ui-diff/node_modules/**' 'RELAY_HOST' skills vendor 2>/dev/null || true)

[ "$fail" = 0 ] && echo "fork invariants ok"
exit "$fail"
