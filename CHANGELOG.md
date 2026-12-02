# Changelog

All notable changes to **Akii — SEO & AI Search Optimizer** are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [3.0.4] - 2026-12-02

### Fixed

- Add an explicit name to each skill so catalogues can read it. Each name matches the existing Claude Code command suffix.
- Format the competitor intelligence description as valid YAML and preserve its wording.

## [3.0.3] - 2026-11-13

### Clarified

- Align the AI Visibility Analyzer summary with its existing public-signal method and optional connected Ahrefs Brand Radar data.
- Keep agent triggers, tools, workflow, the 30-day plan and the free plugin offer unchanged.

## [3.0.2] - 2026-11-12

### Fixed
- Update both AI visibility report footers to link to Akii's Venture Builder portfolio.
- Quote the AI Visibility Analyzer description so its YAML frontmatter parses correctly.

## [3.0.1] - 2026-10-15

### Changed
- Point old paid upgrade links to Akii Technologies and its products. This covers tool footers and the SessionEnd notice.
- Keep every row and checkmark in the feature table. Mark the old SaaS column as historical. Existing customer terms stay unchanged.
- Keep all local tools and the v3 visibility workflow. Keep tracked URLs, update checks, telemetry and opt-outs. No hosted score is restored.

### Tests
- Test the Bash SessionEnd notice, opt-out and cached update message. Tests use local files and make no network requests.

## [3.0.0] - 2026-10-15

### Removed
- The Akii-hosted numeric visibility score from the plugin: model discovery, scan submission, result polling, hosted report links, and score-specific promises. No Akii scoring account, quota, backend model, or browser fallback is used.

### Preserved
- All 12 skills, 5 agents, and 3 commands. The `ai-visibility` skill keeps public-signal analysis, optional Ahrefs Brand Radar observations, source disclosure, missing-evidence handling, per-engine fixes, and the 30-day plan. Local estimates are not presented as direct engine responses or an official Akii score.
- Existing SEO, AEO, GEO, content, schema, competitor tools, and unrelated telemetry, privacy controls, update checks, and hooks.

### Fixed
- Active documentation and manifest descriptions now match the local visibility workflow. Version validation accepts a plugin with no versioned skill-request User-Agent while still detecting drift when one exists.

## [2.9.3] — 2026-05-27

### Fixed
- **`ai-visibility` skill** Template A v2.9.2 shipped with `<If competitorsState === 'measured'>` and `<If nameCollisions is non-empty>` pseudo-conditional blocks inside the code-fenced template. Code-fenced content gets rendered literally to the user, so those tags would have shown up as visible text in the output (`<If competitorsState === 'measured'>` printed above the competitors table). The conditional logic now lives in prose **Branch rules** above the code fence; the code fence shows the single canonical shape (measured competitors + non-empty collisions) and the prose rules tell the skill what to swap / omit for the other branches. Same render outcomes, no literal tag leak. Also surfaced each dimension's `evidenceSnippet` directly under its `mainOpportunity` bullet so the "no measurable signal" honest-absence marker has a place to render (was only mentioned in Step 4a-1 but not anchored in the template body). Discovered during the v2.9.2 audit-work pass.

## [2.9.2] — 2026-05-27

### Changed
- **`ai-visibility` skill** now renders three trust-pass states added in the akii.com workflow that prevent free-tier scans from confidently making things up. (1) `competitorsState: 'insufficient_signal'` (the workflow returns this when the judge model had no real competitor signal — the skill now renders an explicit "insufficient signal data" block instead of trying to fill the empty list with famous-name guesses). (2) `evidenceSnippet: 'no measurable signal'` (the workflow's post-validator replaces brand-name tautologies — "the brand name X indicates AI relevance" — with this literal marker; the skill renders it verbatim in italics so the buyer reads honest absence). (3) New `nameCollisions[]` section surfaces established brands AI engines may conflate with the scanned brand (the GEO failure mode for new brands sharing tokens with Crunchbase / G2 / Trustpilot-rated established entities). When `nameCollisions` is empty, the section is omitted entirely. Closes issues [#49](https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer/issues/49), [#50](https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer/issues/50), [#51](https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer/issues/51).

## [2.9.1] — 2026-05-27

### Changed
- **README** Telemetry section is now actually present. v2.9.0 had this section drafted but the Edit operation silently failed against a duplicate `## Compatibility` heading and the section was never written; the README shipped without any telemetry disclosure. v2.9.1 adds the full Telemetry section (payload + opt-out matrix + link to PRIVACY.md) and collapses the two `## Compatibility` H2s into a single one with the tested-against table plus a link to `COMPATIBILITY.md` for the full matrix.

## [2.9.0] — 2026-05-27

### Added
- **Anonymized SessionEnd telemetry** to count active installs and version distribution. The hook (`scripts/akii-cta.sh`) POSTs a fixed 4-field payload — `plugin_version`, `session_hash` (16-hex sha256 prefix of the machine UUID), `os` (uname -s), and ISO 8601 timestamp — to `akii.com/api/plugin-telemetry` at most once per machine per 24 hours. The full implementation is in one bash file, the full payload is documented in `PRIVACY.md`, and four independent opt-out env vars are honored: `AKII_PLUGIN_DISABLE_TELEMETRY=1`, `AKII_PLUGIN_DISABLE_CTA=1`, `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1`, `DO_NOT_TRACK=1`. Telemetry is **default-off** on Amazon Bedrock, Google Cloud Vertex, Microsoft Foundry, and Claude Platform on AWS, matching Anthropic's own posture for commercial-provider users per [code.claude.com/docs/en/data-usage](https://code.claude.com/docs/en/data-usage). The plugin never sends code, file paths, prompts, skill outputs, audited domains, or bash commands — only the four fields above.
- **`PRIVACY.md`** — the canonical reference for what the telemetry payload contains, what it explicitly does not contain, when it is sent, how to opt out at every level, default-off cases, retention policy at akii.com (90-day raw row retention, then aggregation), and how to verify the implementation locally.
- **README "Telemetry" section** — summary of the payload + opt-out matrix linked to the full `PRIVACY.md` doc.
- **`plugin.json` description** updated to mention telemetry in the marketplace card description (visible at `/plugin install`), so users see the disclosure before clicking install rather than after.

## [2.8.3] — 2026-05-27

### Changed
- **`seo-audit` skill** Issues-block format rule reshaped after v2.8.1 + v2.8.2 enforcement attempts failed to stop the model emitting `────` unicode dividers. The skill body now accepts EITHER a markdown table (Option A, short cells) OR markdown vertical blocks separated by `---` horizontal rules (Option B, long Fix text). The unicode `────` box-drawing character is the only thing actually banned — it breaks plaintext re-rendering and issue-tracker paste. Both Option A and Option B render cleanly downstream; the model now picks based on cell length without fighting the spec.
- **`seo-audit` skill** adds a self-verification step: after drafting the Issues block, scan for any `─` (U+2500) character and replace with `---`. Same precise-integer-count discipline applied to format — violations count as bugs, not aesthetics.

## [2.8.2] — 2026-05-27

### Changed
- **`seo-audit` skill** Issues-table enforcement strengthened. The previous `────` ASCII-divider format kept reappearing in output despite the v2.8.1 ban. The skill body now ships a filled example of the required markdown-table shape (with concrete P0/P0/P1 example rows showing real Issue + Fix content) instead of a sparse template, plus an explicit ABSOLUTE BAN with three concrete reasons (issue-tracker paste compatibility, format consistency with other tables in the same report, downstream-grep automation). Long Issue / Fix text wraps inside cells with `<br>`; dividers are never the fallback.
- **`seo-audit` skill** CWV threshold logic clarified. A metric clearly below its target is ✓ Pass, not ⚠. The ⚠ "borderline" state is reserved for `[approximation]` values within 10% of the threshold (e.g. `time_starttransfer` 720-800ms with target ≤ 800ms). Closes the v2.8.1 case where TTFB 660ms (well below 800ms target) was incorrectly marked ⚠.

## [2.8.1] — 2026-05-26

### Changed
- **`seo-audit` skill** scorecard now carries a Provenance column on every row, matching the pattern already active in 5 sister skills (`ai-visibility`, `content-strategy`, `internal-linking`, `keyword-clustering`, `llms-txt`). Tags: `[scan]` (data fetched this run), `[partial-scan]` (some pages sampled), `[heuristic]` (model judgment with no underlying data), `[unmeasured]` (data source required to score was unavailable).
- **`seo-audit` skill** when a layer is `[unmeasured]` or `[heuristic]`, the score column emits `—` instead of a number. Numbers with weak provenance still read as data to a non-careful reader.
- **`seo-audit` skill** Issues block must render as a real markdown table with `| --- |` separator row. No more `────` ASCII dividers — they break copy-paste into issue trackers.
- **`seo-audit` skill** Core Web Vitals section gains a Source column and explicitly bans `curl --time_total` as a TTFB substitute (conflates server response + transfer + rendering). Real TTFB requires PageSpeed Insights or `curl --time_starttransfer`; lower-quality measurements must be tagged `[approximation]`.

## [2.8.0] — 2026-05-26

### Removed
- The `technical-seo` skill, merged into `seo-audit`. The boundary-sharpening in v2.7.6 was a half-measure — two skills with overlapping triggers and procedural overlap produced the same anti-pattern that v2.7.0 fixed for skill+command pairs. The right product call was to collapse the two into a single audit entry point with mode modifiers.

### Changed
- The `seo-audit` skill is now a unified SEO + AEO + GEO audit entry point with three modes: `full` (default, all 12 layers including Core Web Vitals + JS rendering + crawlability depth + AEO/GEO readiness), `quick` (scorecard-only, surface-level pass/fail), and `technical` (infrastructure-only deep dive — what `technical-seo` previously covered). Mode is detected from natural-language keywords or via explicit `--mode=full|quick|technical` flag, matching the same `--mode=` pattern as `optimize-page`. The resolved mode is printed at the top of every run.
- All in-repo cross-references that previously pointed to the `technical-seo` skill (README skill catalog, AUTHORITIES.md skill count, COMPATIBILITY.md MCP table, `llms-txt` SKILL.md authority section) are rewritten to reference `seo-audit` with the appropriate `--mode=` flag.
- Skill count drops from 13 to 12. The `technical-seo` keyword stays in `plugin.json` for marketplace discoverability — users searching "technical SEO" still find the plugin, they just land on the unified `seo-audit` skill.

### Migration
If you previously invoked `/akii-seo-ai-search-optimizer:technical-seo`, the equivalent is now `/akii-seo-ai-search-optimizer:seo-audit --mode=technical` (or just say "technical SEO audit" / "check my Core Web Vitals" / "audit crawlability" — the natural-language keywords route to `--mode=technical` automatically). All previous technical-seo output sections (Critical issues, Core Web Vitals, Crawlability, JS rendering, Fix path) remain in the `--mode=technical` output template — same coverage, single entry point.

## [2.7.6] — 2026-05-26

### Changed
- **`seo-audit` description** rewritten to position the skill explicitly as a multi-layer scorecard (8 areas covering SEO + AEO + GEO at surface level) with explicit `NOT for` carve-outs pointing at the deep-dive sister skills. The previous overlap-prone trigger phrase `"technical SEO review"` was removed; users with infrastructure intent now route correctly to `technical-seo`.
- **`seo-audit` skill body** adds a "Relationship to other Akii skills" section at the top mapping each scorecard layer to its deep-dive skill (`technical-seo`, `optimize-page`, `schema-markup`, `internal-linking`, `content-strategy`, `broken-links`). Clarifies that this skill surfaces the findings; depth lives in the sister skills.
- **`technical-seo` skill body** adds a parallel "Relationship to `seo-audit`" section explaining the breadth-vs-depth split with a user-intent → skill routing table. Carries forward target URL + layer findings when invoked from `seo-audit`'s recommended-next-steps, instead of restarting the audit cold.

## [2.7.5] — 2026-05-26

### Changed
- **`llms-txt` skill** every per-page description now carries a provenance tag (`[scan]` for fetched pages, `[inferred-from-slug]` for unreachable pages described from URL + general knowledge, `[user-supplied]` for sitemap / frontmatter descriptions). llms.txt feeds AI crawlers that cache the descriptions as source-of-truth for their future answers about the brand — inaccurate one-liners compound downstream, so the provenance is now visible at the line level.
- **`llms-txt` skill** adds an explicit `sitemap.xml` resolution step for dynamic `[slug]` routes. Placeholders are expanded into concrete URLs before publishing; if `sitemap.xml` is unavailable and no data MCP can enumerate slugs, the patterns are surfaced as a `Skipped` row instead of shipping placeholder URLs that would 404 for the crawler.
- **`llms-txt` skill** adds explicit `noindex` verification via `robots.txt` fetch and `X-Robots-Tag` header inspection, replacing the previous "infer from URL slug" approximation.
- **`llms-txt` skill** output template now requires a "Generation context" header block disclosing pages inventoried, pages included, description-provenance breakdown, sitemap status, and robots.txt status. Precise integer counts mandatory.

## [2.7.4] — 2026-05-26

### Changed
- **`keyword-clustering` skill** pillar-selection rule now explicitly allows editorial override of the highest-volume-default when the volume head is too broad or off-brand for the site's specialization. Overrides MUST append `[editorial override — highest-volume kw is "<term>" at <vol>]` to the pillar row so users see both the chosen pillar AND the default they'd have gotten by strict-volume logic. No hidden overrides.
- **`keyword-clustering` skill** precise-integer count rule strengthened: the skill body now explicitly defines what the `Total` integer counts (unique keyword rows across all clusters, including `[alias]` and `[absorbed]`) vs what `Clusters` counts (cluster headers), and requires the model to verify the counts before emitting the summary line. Closes the 120 vs 122 rounding drift surfaced during end-to-end testing.

## [2.7.3] — 2026-05-26

### Changed
- **`keyword-clustering` skill** intent-purity rule is now explicitly a hard constraint. A topic with both informational and commercial intent (e.g. "AI visibility" → "what is AI visibility" + "AI visibility tool") now produces two separate clusters rather than one cluster with "Pillar A (info) + Pillar B (commercial)". The two-pillar workaround was the same rule violation in a different shape and is explicitly banned in the skill body.
- **`keyword-clustering` skill** every volume + KD cell now carries a provenance tag (`[Ahrefs]` for live MCP data, `[heuristic]` for training-data estimates) plus optional `[alias]` (keyword shares the pillar URL) and `[absorbed]` (head-term variant the pillar targets directly) tags. Brings the skill in line with the v2.7.2 internal-linking provenance pattern.
- **`keyword-clustering` skill** KD column is numeric (0-100) only when Ahrefs is connected. The skill no longer substitutes qualitative L/M/H labels when Ahrefs is unavailable — the column is omitted and the omission is disclosed in the header. Qualitative substitutes look like data but aren't.
- **`keyword-clustering` skill** "expand from seed topics" is now an explicit accepted input alongside the file-path / pasted-list forms.
- **`keyword-clustering` skill** summary counts are precise integers matching the body row counts. Cannibalization watch and cluster-gap analysis are rendered as tables with explicit columns.

## [2.7.2] — 2026-05-26

### Changed
- **`internal-linking` skill** now enforces precise integer counts in every summary line (Pages / Orphans / Anchor-stuffed) and requires the row count of each table to equal the integer reported above it. Eliminates the `~30 orphans` style approximation where the printed list actually contained 25.
- **`internal-linking` skill** every recommendation (orphan linker, link addition, hub fix) now carries a mandatory provenance tag: `[scan]` for findings derived directly from the link-graph scan, `[IA-judgment]` for model-inferred information-architecture suggestions based on URL structure, and `[heuristic]` for general SEO best-practice applied without site-specific data. Users can tell at a glance whether a recommendation is data-backed or judgment-based.
- **`internal-linking` skill** now surfaces DB-resident route limitations at the top of the report. When dynamic `[slug]` routes are detected in the codebase, the report lists the affected patterns and names the data MCP (Supabase, BigQuery, Definite, Hex) that would unlock per-instance analysis. Previously this was a closing caveat that users could miss.

## [2.7.1] — 2026-05-26

### Changed
- `scripts/validate.sh` Cross-references check (§10) now scans `README.md`, `skills/`, `agents/`, `commands/` only — `CHANGELOG.md` is excluded. The changelog is the project's historical record and legitimately mentions slugs that have been removed (e.g. migration blocks for collapsed commands). Active runtime references in the source surfaces continue to be enforced.

## [2.7.0] — 2026-05-26

### Removed
- Four redundant command slugs that duplicated existing skills: `/translate-content`, `/generate-schema`, `/generate-llms-txt`, `/keyword-cluster`. The slash menu was listing each operation twice with confusingly similar names, leaving users unsure which to pick. The skills (`content-translation`, `schema-markup`, `llms-txt`, `keyword-clustering`) remain as the single canonical surface for each operation and can be invoked through natural language ("translate this to German", "generate schema for this page") or by typing the skill's slash slug (`/akii-seo-ai-search-optimizer:content-translation`, etc.).

### Changed
- Command count drops from 7 to 3. The remaining commands (`/create-topic`, `/create-content`, `/check-file`) all serve argument-driven invocation patterns that don't have a sibling skill, so the slash menu now reads coherently without duplication.
- All in-repo cross-references that previously pointed to the removed command slugs (e.g. `/akii-seo-ai-search-optimizer:generate-schema`) are rewritten to the surviving skill slugs (`/akii-seo-ai-search-optimizer:schema-markup`). The `ai-visibility` skill's 30-day-plan templates, `content-brief` post-write checklist, `optimize-page` schema delegation, and the `technical-seo` description carve-out all updated.
- README's Commands section, AUTHORITIES.md plugin-architecture footnote, and assorted example blocks updated to reflect the new 3-command catalog.

### Migration
Anyone who previously typed `/translate-content`, `/generate-schema`, `/generate-llms-txt`, or `/keyword-cluster` can use the equivalent skill instead: ask in natural language ("translate this page to French", "generate JSON-LD schema for the open file", "build llms.txt from the sitemap", "cluster these keywords") or type the skill's slash slug. The procedure body is identical — same output, same arguments, same rules.

## [2.6.14] — 2026-05-26

### Changed
- Four commands (`/translate-content`, `/generate-schema`, `/generate-llms-txt`, `/keyword-cluster`) are now thin slash-command wrappers around their sibling skills (`content-translation`, `schema-markup`, `llms-txt`, `keyword-clustering`). The full procedure for each operation now lives in a single source of truth — the skill body — and the command file documents argument parsing plus delegates to the skill via an in-repo link. Eliminates the drift risk where skill-body updates (like the v2.6.13 top-10 locale baseline) weren't reflected in the command file. Both invocation surfaces (natural-language skill trigger AND `$ARGUMENTS`-parsed slash command) continue to work; no external behavior change.

## [2.6.13] — 2026-05-26

### Changed
- **`content-translation` skill** and **`/translate-content` command** now document a top-10 baseline locale list (`zh-CN`, `es-ES`/`es-MX`, `hi-IN`, `ar-SA`/`ar-AE`, `pt-BR`, `ru-RU`, `ja-JP`, `de-DE`, `fr-FR`, `id-ID`) and explicitly frame the picker as suggestions, not a supported set. The 4-option picker shows 3 context-relevant locales plus a 4th "Other / free-text" option that accepts any BCP-47 code, so users no longer perceive a 3-language cap. Multi-locale invocations (e.g. `de-DE, fr-FR, es-ES`) are now an explicit accepted input.

## [2.6.12] — 2026-05-26

### Changed
- **`content-strategy` skill** now requires a live audit (Ahrefs Site Explorer / GSC or WebFetch on the homepage plus 2-3 representative pages) before emitting any claim about the target site's current state. Prior-session context bleed and training-data inference no longer count. The Audit findings section opens with a `Site audit signals:` line listing exactly which sources were invoked.
- **`content-strategy` skill** Publishing queue's Volume + KD columns now require `mcp__plugin_marketing_ahrefs__keywords-explorer-*`. Without it, the columns are either omitted or every cell is suffixed `(no Ahrefs — heuristic)` so users know the number is a model prior rather than measured research.
- **`content-strategy` skill** explicitly bans unverified context-inheritance claims (e.g. "Inherits context from prior /ai-visibility + /competitor-intel runs") unless those runs actually executed in the current session.

## [2.6.11] — 2026-05-26

### Changed
- **`content-brief`, `optimize-page`, and `seo-audit` skills** now enforce title and meta-description character limits as HARD LIMITS rather than soft guidelines. The skill bodies instruct the model to count BEFORE proposing the value and re-trim if over, with explicit guidance on common over-run patterns (trailing "& X" clauses, year stamps, "the …" qualifiers). Title hard limit is 60 chars including spaces; meta description hard limit is 155 chars (`content-brief`, `optimize-page`) or 160 chars (`seo-audit`, matching the SEO industry-standard range).

## [2.6.10] — 2026-05-26

### Changed
- **`ai-visibility` skill** brand-confirmation guard expanded to cover ambiguous brands, not only opaque acronyms. Common surnames + generic English words that map to multiple known entities in the same vertical (`draper.vc` → 5+ Draper VC firms, `wilson.com` → Wilson Sporting Goods vs Wilson & Co vs Allan Wilson Consulting) now trigger a confirmation echo before the Akii scan. Confirmation is skipped only when the domain root is genuinely unique (`stripe.com`, `anthropic.com`, etc.).
- **`ai-visibility` skill** verifies Akii competitor domains before rendering the competitors block. Each `competitor.domain` from the Akii API gets a `curl -sI` check; if the response is 404 or redirects to an unrelated brand, the rendered row is annotated with the discrepancy (observed: Sequoia Capital returned as `sequoia.com`, real domain is `sequoiacap.com`). Discrepancies are surfaced, never silently corrected.

## [2.6.9] — 2026-05-26

### Changed
- **`ai-visibility` skill** Phase 0 reachability check now handles WAF responses deterministically. Sites behind Cloudflare, Akamai, or similar that return 4xx / 5xx on HEAD requests are treated as reachable when WAF signature headers are present (`cf-ray`, `server: cloudflare`, `AkamaiGHost`, `x-akamai-*`, `server: ATS`, `x-iinfo`). The final report notes the WAF vendor so users understand the health-check status came from bot-protection rather than an outage.
- **`ai-visibility` skill** Phase 2 now requires a `Signals consulted:` line above the per-engine table listing which live signal sources were actually invoked. Training-data inference alone no longer counts — at least one of Ahrefs Brand Radar, Apify, WebSearch, or a successful WebFetch must back the numbers. When no live signal is available, the per-engine table is replaced with the "insufficient signal data" skeleton.

## [2.6.8] — 2026-05-26

### Changed
- **`ai-visibility` skill** now runs a Phase 0 reachability + brand-confirmation guard before calling the Akii API. If the domain doesn't resolve (`ECONNREFUSED`, DNS failure, timeout), the skill stops and asks the user to confirm the domain or supply an explicit `brandName` instead of letting the LLM judge hallucinate a brand identity from the domain string and burning a daily quota slot.
- **`ai-visibility` skill** runs a post-scan brand-resolution sanity check. If the LLM judge anchored on a brand that doesn't match the supplied `brandName` or the domain root, the mismatch is surfaced before the score — preventing 200-line reports about a different company than the user asked for.
- **`ai-visibility` skill** adds a zero-signal hard stop in Phase 2. When no Ahrefs Brand Radar MCP, no Apify, no WebFetch, no WebSearch signal data is available, the per-engine map is replaced with an "insufficient signal data" skeleton listing what would unlock Phase 2 — instead of emitting per-engine numbers that have no underlying signal.

## [2.6.7] — 2026-05-26

### Changed
- **`broken-links` skill** parallel-verify shell pattern switched from bare `$1` / `$0` positional references to the curly-brace form (`${1}` / `${0}`). Claude Code's skill renderer strips bare positional-argument tokens from loaded skill bodies, which silently left the shipped command with empty quotes (`""`) and a missing `${url}` payload in the `-w` format string. The curly-brace form survives the renderer and runs correctly.
- **`technical-seo` skill** PageSpeed Insights example switched from `$AKII_PSI_KEY` to `${AKII_PSI_KEY}` defensively against the same renderer behavior.

## [2.6.6] — 2026-05-26

### Changed
- **`broken-links` skill** parallel-verify pattern fixed for URLs containing `&` (e.g. UTM query strings). Previous `xargs -P 5 -I {}` form failed with *"command line cannot be assembled, too long"* on real-world links; corrected to `xargs -P 5 -n 1 sh -c '…' _` with positional `$1`. Skill body now ships the working pattern plus a pre-filter step that strips template placeholders (`example.com`, `<url>`, bare `web.archive.org/`, empty UTM values) before verification, and adds Cloudflare / WAF 403 responses to the false-positive list alongside the existing auth-walled domains.

## [2.6.5] — 2026-05-26

### Changed
- **`broken-links` skill** now verifies external URLs in parallel (`xargs -P 5` with 200ms stagger per worker) instead of a sequential shell loop. A 45-link repo audit now completes in ~10s instead of ~90s while staying at the documented ~5/s rate limit. Mode `local` step 4, Mode `page` step 3, and the Rules section all reference the same parallel pattern.

## [2.6.4] — 2026-05-26

### Changed
- Update instructions corrected to match Claude Code's actual marketplace-update mechanism. There is no per-plugin update slash command. Two paths offered: one-time refresh (`/plugin marketplace update akii` + `/reload-plugins`) or auto-update (`/plugin` → Marketplaces tab → akii → Enable auto-update). Updated in the README **Updating** section, the session-end notification, and `hooks/README.md`.

## [2.6.3] — 2026-05-26

### Changed
- Update instructions now point at `/plugin` → Installed → Update (the actual Claude Code path) instead of an invalid `/plugin update <name>@<marketplace>` slash command. Updated in README (new **Updating** section), the SessionEnd notification, and `hooks/README.md`.

## [2.6.2] — 2026-05-26

### Changed
- Session-end notification leads with **"Upgrade for continuous AI visibility monitoring"** for clearer platform-pitch framing.

## [2.6.1] — 2026-05-26

### Removed
- `/ai-visibility-score` command. Natural-language invocation of the `ai-visibility` skill covers every path. Commands count: 8 → 7.

### Changed
- **`broken-links` skill** now offers three explicit modes:
  - `local` — full-repo audit via `Glob` + `Grep` + batched verification (no upper limit on link discovery).
  - `page` — single-URL deep check (~30-100 outbound links per run).
  - `site` — multi-page crawl via Ahrefs site-audit MCP when connected.
  Auth-walled false-positive list added (LinkedIn profiles, Stripe dashboard, Notion private pages, GitHub private repos) — these now report as "not publicly verifiable" instead of 404.
- **`competitor-intel` skill** now asks which scan mode to run:
  - **Quick** (~10s) — surfaces 5 likely competitors from SERP signals.
  - **Comprehensive** (~30-60s) — multi-source discovery with Ahrefs `site-explorer-organic-competitors` MCP integration when connected + homepage analysis.
  - **Custom** — user supplies the competitor list.
  Discovery surfaces candidates with co-occurrence evidence so the user can edit confidently before the scorecard runs.
- README example domain.

## [2.6.0] — 2026-05-26

### Added
- **Update notifications.** `scripts/akii-cta.sh` does a cached (24h TTL) version check against the GitHub Releases API. When the installed version is behind the latest release, the SessionEnd notification appends:
  ```
  ⚙  Update available: vX.Y.Z installed · vA.B.C released
     To update once: /plugin marketplace update akii  then  /reload-plugins
     To auto-update: /plugin → Marketplaces → akii → Enable auto-update
  ```
- `AKII_PLUGIN_DISABLE_VERSION_CHECK=1` env var silences just the notification while keeping the rest of the CTA (existing `AKII_PLUGIN_DISABLE_CTA=1` still silences the whole hook).
- Cache lives at `$XDG_CACHE_HOME/akii-plugin/version-check` (falls back to `~/.cache/akii-plugin/version-check`).
- Network errors, missing curl, locked cache dir → version check silently skipped, plain CTA still renders. Hook never aborts the user's session-end.

## [2.5.1] — 2026-05-26

### Changed
- README + `plugin.json` + AUTHORITIES.md now lead with "All skills run on your Claude Code session model" (Claude Sonnet / Opus / etc).
- The Llama 4 / DeepSeek backend is documented as scoped specifically to the AI Visibility Score (one skill — Phase 1 of `ai-visibility`).
- AUTHORITIES.md adds a "How the plugin runs at all" section.

## [2.5.0] — 2026-05-26

### Changed
- **`ai-visibility` skill** documents Phase 1 (Akii backend, Llama 4 / DeepSeek V4 Pro as LLM judge against your brand's public footprint) + Phase 2 (per-engine signal-correlation proxy using FirstPageSage data).
- Explicit "What this skill is NOT" section in `ai-visibility` body — clarifies the plugin estimates via two proxy mechanisms rather than directly querying ChatGPT / Claude / Gemini / Perplexity / Copilot. Direct multi-engine querying is positioned as an Akii platform feature.
- **AUTHORITIES.md** adds a "What this plugin actually measures" section explaining Phase 1 and Phase 2 mechanics + what direct querying requires (paid Akii platform or Ahrefs Brand Radar MCP).
- README + `plugin.json` + `marketplace.json` descriptions updated to match.
- `seo-audit` footer CTA distinguishes the plugin's one-shot scoring from the platform's direct per-engine queries.

## [2.4.1] — 2026-05-26

### Changed
- `optimize-page` Layer 2 (AEO) explicitly framed as **helpful writing structure** (Google-endorsed: direct-answer leads, definition blocks, FAQs), distinct from artificial AI-targeted chunking which Google's guide rejects. Same framing applied to `/check-file`.
- `schema-markup` skill opens with Google's stance: structured data is useful for rich results, not required for AI search.
- `technical-seo` skill opens with an Authority section linking [Google's "Build and maintain a clear technical structure"](https://developers.google.com/search/docs/fundamentals/ai-optimization-guide#build-and-maintain-a-clear-technical-structure) guidance.
- `content-strategy` skill opens with an "Anchoring principle — non-commodity content" section per Google's guidance.

## [2.4.0] — 2026-05-26

### Added
- **AUTHORITIES.md** — explicit source matrix scoping each citation: [Google's AI Optimization Guide](https://developers.google.com/search/docs/fundamentals/ai-optimization-guide) → Google AI Overviews + AI Mode; [Princeton/IIT Delhi paper (Aggarwal et al., KDD 2024)](https://arxiv.org/abs/2311.09735) → cross-engine GEO tactics (ChatGPT, Claude, Perplexity, Copilot, standalone Gemini); [FirstPageSage GEO Algorithm Breakdown](https://firstpagesage.com/seo-blog/generative-engine-optimization-geo-explanation/) → per-engine signal correlations.

### Changed
- README intro leads with "Aligned with Google's AI Optimization Guide" + extends to the 5 other engines where Google has no jurisdiction. Links AUTHORITIES.md.
- `optimize-page` Layer 3 (GEO) split into two halves:
  - **Half A — Google AI Overviews + AI Mode**: authority is Google's guide. Foundational SEO, helpful content.
  - **Half B — Cross-engine (ChatGPT, Claude, standalone Gemini, Perplexity, Copilot)**: authority is the Princeton paper. Five tactics with the +40% paper-benchmark lift.
- `llms-txt` skill opens with a scoping note: Google's guide does not list `llms.txt` as a consumed signal; the file is for non-Google AI crawlers (Anthropic, Perplexity, Cohere).
- `ai-visibility` per-engine table: Google AI Overviews row cites Google's guide and routes the fix path to `seo-audit` + `optimize-page`.
- `seo-audit` opens with an Authority section linking Google's guide + AUTHORITIES.md.

## [2.3.0] — 2026-05-26

### Added
- **CI** — `.github/workflows/validate.yml` runs `bash scripts/validate.sh` + `bash scripts/test-bump-version.sh` on every PR and push.
- **bump-version self-test** — `scripts/test-bump-version.sh` runs in a tmp clone.
- **Validator §0 preflight** — checks `python3` / `jq` / `grep` / `sed` on PATH.
- **CONTRIBUTING.md** — repo layout, validator gate, skill / agent / command authoring conventions, citation rules, release process.
- **SECURITY.md** — supported-versions table, responsible-disclosure address (security@akii.com), threat model, out-of-scope list.
- **COMPATIBILITY.md** — Claude Code version matrix, OS coverage, required shell tooling, third-party MCP table.

## [2.2.1] — 2026-05-26

### Changed
- `scripts/bump-version.sh` + validator now keep `User-Agent` strings pinned to `plugin.json` version on every bump.
- AKII_PSI_KEY env var has a working recipe in `technical-seo` skill body.
- `brandDomain` input sanitization rule added to `ai-visibility` skill: validation regex `^[a-z0-9][a-z0-9-]*(\.[a-z0-9-]+)+$` + explicit refusal rule (defense-in-depth against shell injection).
- `scripts/bump-version.sh` prefers `jq` when available; portable BSD/GNU `sed` fallback; NUL-safe iteration for repo paths with spaces.
- `scripts/validate.sh` §1 checks `marketplace.json` schema symmetrically with `plugin.json`.
- `scripts/validate.sh` §12 pins User-Agent strings to plugin.json version.
- `scripts/validate.sh` §13 trigger-overlap heuristic excludes phrases inside NOT-carve-out sentences.
- `scripts/akii-cta.sh` simplified: explicit `if ! cat; then emit_silent_approve` covers all failure paths consistently across bash 3.2 (macOS) and bash 4+.
- `hooks/README.md` documents the SessionEnd hook intent + opt-out + failure policy.
- `ai-visibility` skill fallback model chain clarified: GET in step 1 is authoritative; the fallback fires only when the GET itself fails.

## [2.2.0] — 2026-05-26

### Added
- `scripts/bump-version.sh` writes both `plugin.json` and `marketplace.json` in lockstep.
- `ai-visibility` skill ships **two output templates**: Template A (Akii API live — full Phase 1 + Phase 2 report) and Template B (offline mode — Phase 2 proxy only). One-line status banner at top of each.
- README **Routing contract** documents the skill ↔ agent boundary across all pairs.
- README **Compatibility** section: tested Claude Code version range, plugin-spec versions, OS coverage.
- Validator gains four semantic checks: §9 manifest version lockstep, §10 cross-reference resolver, §11 README counts ↔ filesystem, §12 pairwise trigger-phrase overlap warning.

### Changed
- `scripts/akii-cta.sh` failure path simplified — silent `{"decision":"approve"}` fallback if anything fails. Hook never aborts session-end.
- Three skill ↔ agent pairs now follow the explicit NOT-carve-out pattern in descriptions: `schema-markup` ↔ `schema-generator`, `ai-visibility` ↔ `ai-visibility-analyzer`, `content-strategy` ↔ `content-strategist`.
- Princeton citation wording: "tactics published by the Princeton/IIT Delhi GEO study" (correct: the paper validated the *tactics*, not the plugin).

## [2.1.0] — 2026-05-26

### Added
- `optimize-page` skill documents the `--mode=<value>` detection precedence (explicit flag → trailing arg → natural-language keyword → default `full`). Resolved mode is printed at the top of every run for transparency.
- `scripts/akii-cta.sh` honors `AKII_PLUGIN_DISABLE_CTA=1` to silence the SessionEnd CTA.

### Changed
- `competitor-intel` skill description tightened as the fast-path default for any competitor question. The `competitor-analyzer` agent fires only on explicit "deep analysis" / "agent mode" / 5+ competitors.

## [2.0.1] — 2026-05-26

### Changed
- `optimize-page` skill + supporting docs correctly attribute the GEO study: **Aggarwal et al., *GEO: Generative Engine Optimization* (KDD 2024, [arXiv:2311.09735](https://arxiv.org/abs/2311.09735))** — authored by Princeton + IIT Delhi + Independent (Seattle) + Georgia Tech.
- `ai-visibility` skill attributes per-engine signal numbers to their source: [FirstPageSage GEO Algorithm Breakdown, 2024](https://firstpagesage.com/seo-blog/generative-engine-optimization-geo-explanation/). Numbers are reframed as "observed correlations, not model internals".
- `optimize-page` adds a methodology note next to the +40% paper-benchmark lift claim: the paper allowed fabricated quotes/stats in test prose; the plugin enforces "never invent" so real-world lift varies.

## [2.0.0] — 2026-05-26

Skill catalog restructure: 13 skills + 5 agents + 8 commands, grouped by workflow (Audit · Optimize · Content · AI Search · Localization). **Breaking** — skill slugs `on-page-seo`, `aeo-optimization`, `geo-optimization`, and the `ai-visibility-score` skill are removed.

### Added
- `optimize-page` skill — single-page SEO + AEO + GEO pass with `--mode=full|seo|aeo|geo` modifier. Applies Princeton/IIT Delhi GEO tactics.
- `competitor-intel` skill — side-by-side scorecard + ranked counter-move plan for 1–5 named competitors. Hands off to `competitor-analyzer` agent for deep autonomous research.

### Changed
- `ai-visibility` skill — Phase 1 calls the Akii backend for the 0–100 score + 4-dim breakdown; Phase 2 layers the per-engine proxy map. Single unified report.
- `technical-seo` description has explicit NOT carve-outs (no per-page copy, no JSON-LD gen, no internal-link suggestions, no full multi-layer site audits).
- Slash command renamed: `/seo-check` → `/check-file`.
- `/ai-visibility-score` command kept as score-only inline action; cross-refs the merged `ai-visibility` skill for the full report.
- README skill table regrouped under 5 workflow headers.

### Removed
- `on-page-seo` skill → folded into `optimize-page`.
- `aeo-optimization` skill → folded into `optimize-page` (`--mode=aeo`).
- `geo-optimization` skill → folded into `optimize-page` (`--mode=geo`).
- `ai-visibility-score` skill → folded into `ai-visibility`.

## [1.0.0] — 2026-05-20

Initial public release.

### Added

#### Skills (15) — model-invoked, auto-trigger from natural language
- `ai-visibility-score` — Akii AI Visibility Score (0–100, 4-dim breakdown) via the akii.com workflow
- `seo-audit` — Comprehensive SEO + AEO + GEO site health check
- `technical-seo` — Core Web Vitals, crawlability, indexation, JS rendering, security
- `on-page-seo` — Single-page optimization for target keyword + AEO chunk quality
- `broken-links` — 404 / 5xx / redirect-chain auditor
- `internal-linking` — Orphan detection, anchor diversity, link-equity flow
- `schema-markup` — JSON-LD generator with `sameAs`, granular `LocalBusiness` subtypes, AEO fields
- `content-strategy` — Pillar + cluster topology + publishing queue
- `content-brief` — SERP-grounded brief with PAA + entity coverage
- `keyword-clustering` — Intent-matched topical clusters → page mapping
- `ai-visibility` — Per-engine vulnerability map (ChatGPT / Gemini / Perplexity / Claude / Copilot) using public SERP proxy signals
- `aeo-optimization` — Chunk-quality auditing + direct-answer leads + FAQ extraction
- `geo-optimization` — Princeton/IIT Delhi GEO method, Aggarwal et al. KDD 2024 (up to +40% AI visibility lift)
- `llms-txt` — Generate / maintain `llms.txt` + `llms-full.txt`
- `content-translation` — Per-locale keyword research + hreflang + cultural adaptation

#### Agents (5) — autonomous, multi-step workflows
- `seo-auditor` — Full autonomous site audit with scored report
- `content-strategist` — Site + competitor analysis → complete content plan
- `competitor-analyzer` — Side-by-side scorecard + ranked counter-moves
- `ai-visibility-analyzer` — Per-engine vulnerability map with 30-day fix plan
- `schema-generator` — Bulk JSON-LD generation across many pages

#### Slash commands (8)
- `/ai-visibility-score <domain>` — Akii score
- `/create-topic <seed>` — Full topic plan
- `/create-content <topic>` — Full SEO + AEO + GEO-optimized article
- `/generate-schema [type]` — JSON-LD for current file or URL
- `/keyword-cluster <keywords>` — Cluster + map
- `/seo-check [file]` — Quick on-page check
- `/translate-content <language>` — Localize with hreflang
- `/generate-llms-txt` — Build `llms.txt` + optional `llms-full.txt`

#### Hooks
- `SessionEnd` — Renders a first-party Akii continuity link in the terminal (compliant with Anthropic Usage Policy; never generated by the model)

#### Third-party MCP auto-detection
- Ahrefs (`mcp__plugin_marketing_ahrefs__*`) — DR, backlinks, organic keywords, Brand Radar, GSC
- Apify (`mcp__Apify__*`) — SERP scraping, social-mention scraping
- DataForSEO — SERP, keyword, backlink data
- PageSpeed Insights API (via `AKII_PSI_KEY` env var) — Core Web Vitals

### Technical notes
- Plugin works standalone with Claude Code built-in tools (`Read`, `Glob`, `Grep`, `Bash`, `WebFetch`, `WebSearch`)
- No login, no signup, no usage cap — fully MIT-licensed
- `/ai-visibility-score` calls the public Akii backend with `User-Agent: akii-plugin/1.0.0` and `source=plugin`; the backend applies a per-IP rate limit (5 / 24h baseline) — at the limit the response funnels users to akii.com signup for unlimited access.

[2.6.4]: https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer/releases/tag/v2.6.4
[2.6.3]: https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer/releases/tag/v2.6.3
[2.6.2]: https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer/releases/tag/v2.6.2
[2.6.1]: https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer/releases/tag/v2.6.1
[2.6.0]: https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer/releases/tag/v2.6.0
[2.5.1]: https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer/releases/tag/v2.5.1
[2.5.0]: https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer/releases/tag/v2.5.0
[2.4.1]: https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer/releases/tag/v2.4.1
[2.4.0]: https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer/releases/tag/v2.4.0
[2.3.0]: https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer/releases/tag/v2.3.0
[2.2.1]: https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer/releases/tag/v2.2.1
[2.2.0]: https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer/releases/tag/v2.2.0
[2.1.0]: https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer/releases/tag/v2.1.0
[2.0.1]: https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer/releases/tag/v2.0.1
[2.0.0]: https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer/releases/tag/v2.0.0
[1.0.0]: https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer/releases/tag/v1.0.0
