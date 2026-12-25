# Work Log

Chronological record of merged PRs and closed issues, maintained by the Guide
triage role. Newest first.

## Entries

## Archives

- [2026-10](work_log/WORK_LOG_2026-10.md)

### 2026-12-25

- **PR #364**: feat(signoff): move the klt pin to 0.10.10 and regenerate the evidence (#358)
- **PR #362**: ci: require a role pin for every hash in cite regions
- **PR #361**: Commit native-deck DRC reports and bind them to their streams
- **Issue #358** (closed): Move the klt signoff pin past 0.9.1 and regenerate the DRC, LVS and ERC evidence
- **Issue #351** (closed): Require role pins for every hash in cite regions and drop the near-miss and split-pin heuristics
- **Issue #359** (closed): Commit native KLayout-deck DRC reports for the ring and its device cells
- **Issue #301** (closed): G6: Set clamp trigger requirements using transient evidence

### 2026-12-24

- **PR #357**: docs(spec): close gate G6 as provisional on the operator's 2026-12-24 ruling
- **PR #341**: Bump Repo Skills 0.29.20 -> 0.29.29
- **PR #355**: fix(layout): one y convention in _row_wells, and measure ring wells as drawn polygons
- **PR #354**: sim: add the io clamp pulse convergence probe (G6, decision 0004 item 16)
- **Issue #349** (closed): Layout: one y convention in _row_wells, and measure wells as polygons not bboxes
- **PR #352**: chore(loom): resync installed Loom to v0.20.176
- **PR #350**: docs(sim): add four G6 closing probes and grade the clamp envelope
- **PR #348**: fix: keep HV n-wells 2.0 um from every other well in the GPIO
- **PR #346**: fix: run the PDK-free gates from one script in ci.yml and check:ci
- **Issue #345** (closed): ci: keep the PDK-free gate list in one script so check:ci stops drifting from CI
- **Issue #347** (closed): ci: guard the one PDK-free gate list against the two surfaces that still restate it by hand
- **PR #343**: fix: enclose GPIO and clamp contacts on two adjacent sides
- **Issue #339** (closed): Layout: fix li.5, m1.5 and licon.7 contact enclosures in the GPIO and clamp cells

### 2026-12-23

- **PR #338**: fix(sim): name diode-unit-probe card fields for the per-um domain
- **PR #337**: docs(spec): propose keeping the drawn GPIO receiver as it is
- **PR #333**: docs(spec): propose an NMOS-only pad for the 5.5 V stretch
- **PR #334**: fix(sim): compare core-clamp peaks with the 1.95 V model range
- **Issue #336** (closed): Drop the duplicate card fields from sim/diode-unit-probe/run.sh: any new record it writes fails the evidence-format check
- **Issue #335** (closed): Four receiver devices of the drawn GPIO leave their adopted signed ranges at a normal 3.3 V pad
- **Issue #298** (closed): G3: Resolve the 5.5 V pad-tolerance stretch target
- **Issue #331** (closed): Core-clamp ESD.7 probes still print no_validity_range_on_record; decision 0003 records the 1.95 V range
- **PR #330**: docs: record the core clamp as outside model validity in the pulse
- **PR #328**: docs(spec): record model validity as the adopted G1 stress limit
- **Issue #329** (closed): Decision 0004 item 9 says no thin-oxide validity range is on record; decision 0003 records one
- **Issue #296** (closed): G1: Establish 5 V device and diode simulation limits

### 2026-12-22

- **PR #327**: docs: point signoff generators to the pinned regeneration commands
- **Issue #319** (closed): Drop the stale regeneration command from the three signoff generator docstrings (it omits the KLayout engine pin)
- **PR #325**: docs: quantify clamp trigger node settling against the rail
- **PR #323**: docs(sim): fix clamp-trigger-probe 5 us bound and 7.75 us GATE cell
- **PR #314**: docs: record gate G2 skew evidence and the PVT set adoption
- **PR #321**: docs(sim): correct two clamp-trigger-probe README statements
- **PR #318**: docs: propose G6 clamp trigger envelope and compare the clamps
- **PR #312**: docs: classify the Magic drc(full) errors the pinned klt deck misses
- **PR #317**: chore(loom): resync installed Loom to v0.20.165
- **PR #315**: docs(spec): record the G8 tool-coverage disposition and tracker
- **PR #310**: chore(loom): resync installed Loom to v0.20.164
- **PR #307**: docs(spec): adopt foundry 6 µm tap limit and record the G4 method
- **Issue #324** (closed): clamp-trigger-probe README: the G2 rail claim and the "seven digits" claim go beyond the log
- **Issue #322** (closed): Correct the clamp-trigger probe’s 5 µs settling bound and 7.75 µs I/O table entry
- **Issue #297** (closed): G2: Record 5 V skew-corner evidence and decide the PVT set
- **Issue #320** (closed): clamp-trigger-probe README: two statements disagree with its own log
- **Issue #308** (closed): SIGN.1: classify the 14 Magic drc(full) error kinds the pinned klt deck does not report
- **Issue #303** (closed): G8: Resolve the latch-up and ESD tool-coverage disposition
- **PR #306**: docs: record gate G1 device limit evidence in decision 0004

### 2026-12-21

- **PR #295**: docs: refresh the roadmap to 2026-12-21

### 2026-12-17

- **PR #293**: Bump Repo Skills 0.26.1 -> 0.29.20

### 2026-12-16

- **PR #292**: chore(loom): resync installed Loom to v0.20.144
- **PR #291**: chore(loom): resync installed Loom to v0.20.136

### 2026-12-13

- **PR #287**: chore(loom): resync installed Loom to v0.20.125
- **PR #289**: feat: add single-cell GPIO post-layout extraction probe and binder
- **Issue #288** (closed): T1 item 7 — qualify a single GPIO extraction against the existing probe

### 2026-12-08

- **PR #285**: chore(loom): resync installed Loom to v0.20.112

### 2026-12-07

- **PR #283**: chore(loom): resync installed Loom to v0.20.108
- **PR #282**: chore(loom): resync installed Loom to v0.20.103
- **PR #281**: chore(loom): resync installed Loom to v0.20.101
- **PR #280**: chore: drop sim/*/corners/ log un-ignore from .gitignore
- **Issue #279** (closed): Remove the sim/*/corners/ log un-ignore from .gitignore: it advertises an evidence path neither CI gate protects
- **Issue #273** (closed): Eight standalone edge-cell streams still fail tap.enclosed.nwell.1 (difftap.10); their committed DRC 'clean' claims go stale on the next klt pin bump
- **Issue #270** (closed): Corner cell tap ring has 0 um Nwell enclosure (sky130 difftap.10)
- **Issue #199** (closed): Judge docs-only fast path always fails closed: gh 2.102.0 has no 'baseRepository' field on gh pr view
- **Issue #112** (closed): Nothing gates an LVS body_verification regression: gen_lvs_reports.py keys its exit on status alone and CI never re-runs klt lvs

### 2026-12-06

- **PR #272**: fix(layout): enclose the corner tap at both abutment edges
- **PR #275**: fix(layout): enclose the edge-cell guard tap at both abutment edges

### 2026-12-05

- **PR #268**: chore(loom): resync installed Loom to v0.20.92

### 2026-12-04

- **PR #266**: chore(loom): resync installed Loom to v0.20.87
- **PR #263**: chore(loom): resync installed Loom to v0.20.84

### 2026-12-03

- **PR #257**: refactor: remove unreachable sky130 layout and ERC-spec dead code
- **Issue #256** (closed): Remove unused layout placement, core cache, device names, and ERC well metadata

### 2026-12-02

- **PR #251**: fix(sim): require at least one --log in simrec.py write
- **Issue #230** (closed): Require a simulation log before simrec can report convergence
- **PR #249**: refactor: remove dead options and duplicate helper from layout generator
- **Issue #248** (closed): Remove dead build_layout options, unused NAME constant, stale GPIO LVS docstring, and duplicate transform helper in layout/
- **PR #247**: test(ci): move ProseCitations cases into prose_citation_cases.py
- **Issue #245** (closed): Move the prose-citation tests out of the shared checker runner
- **PR #243**: docs(sim): remove stale layout mismatch claim in diode-unit-probe
- **Issue #242** (closed): Remove the obsolete layout mismatch claim from the diode-unit probe README
- **PR #241**: refactor(sim): share the smoke bias-circuit emitter between probes
- **Issue #239** (closed): Share the smoke-device circuit emitter between pdk-smoke and corner-skew-probe
- **PR #240**: refactor(sim): copy netlist snapshots with cp instead of a dead sch_path scrub
- **Issue #238** (closed): Remove dead pre-#124 sch_path sed scrub from three sim netlist snapshots
- **PR #236**: refactor(sim): emit probe deck bodies once in four runners
- **Issue #234** (closed): Emit the probe deck body once in the four remaining probe runners
- **PR #233**: refactor(sim): emit the diode-probe deck body once for both decks
- **Issue #232** (closed): Generate the diode probe deck body once for simulation and archival
- **Issue #3** (closed): Track the gap to T1 (klayout-tools design-evidence-tiers.md)
- **PR #228**: fix(layout): check psdm/nsdm continuity in ring seam checks
- **Issue #226** (closed): Ring seam continuity check omits both implant bands; the DRC deck's implant enclosure rules are unmodeled
- **PR #225**: refactor(layout): share guard bands between edge and corner cells
- **Issue #224** (closed): Define the guard-strip cross-section once for edge and corner cells
- **PR #219**: refactor: read sky130 clamp device sizes from the clamp netlists
- **Issue #218** (closed): Remove hardcoded clamp device table in sky130_clamp.py: read W/L/m from clamp netlists

### 2026-11-30

- **PR #213**: chore(loom): resync installed Loom to v0.20.59

### 2026-11-29

- **PR #211**: chore: resync installed Loom surfaces

### 2026-11-26

- **PR #209**: fix: validate simulation JSON in named rerun directories
- **Issue #208** (closed): Use the same record-directory rule in both simulation evidence checks
- **PR #207**: docs: link ROADMAP.md from the README repo layout
- **Issue #92** (closed): Link the roadmap from the README repo layout and refresh item 10

### 2026-11-23

- **Issue #100** (closed): Record the sim evidence policy, clean up clamp-probe node mapping, and re-attest item 9
- **PR #188**: feat: widen GPIO pull-up PMOS to W=2.5 for proposed GE.10 pull range
- **Issue #181** (closed): GPIO pull-up resistance is ~98 kohm at tt, outside the proposed GE.10 range
- **PR #201**: refactor: export standalone cell GDS from the checked ring layout
- **Issue #200** (closed): Export standalone GDS cells from the checked layout to avoid nine redraws
- **PR #197**: signoff: pin clamp_common.sh and smoke_devices.sh in the item-9 inventory
- **Issue #195** (closed): Signoff item-9 attestation does not pin the sim/lib files its testbenches source (ESD.7 limits now unpinned)
- **PR #194**: refactor(sim): hoist shared clamp scaffolding into sim/lib/clamp_common.sh
- **Issue #193** (closed): Dedupe clamp-probe and clamp-trigger-probe: ~100 shared lines incl. ESD.7 limits
- **PR #190**: refactor: remove dead helpers, unused parameters and duplicate layer alias from layout generator
- **PR #186**: feat(sim): add G6 follow-up clamp-trigger probe (rise-time bracket, settled leakage)
- **Issue #189** (closed): Remove dead annulus helper, Draw wrapper, unused parameters/returns, and duplicate layer alias from layout generator
- **Issue #178** (closed): Gate G6 follow-up probe: resolve the clamp false-trigger transition between 1 us and 10 us supply rise, with a settled leakage

### 2026-11-22

- **PR #185**: test: fold ProseCitations seeded setup into check_after_replacement
- **Issue #179** (closed): Consolidate repeated setup in 40 prose citation tests

### 2026-11-21

- **PR #182**: feat: add single-corner GPIO probe and PDK-independent measurement deck
- **Issue #177** (closed): Add the first GPIO testbench: a single-corner (tt) probe of the drawn GPIO cell using the GE/GF rows' measurement definitions

### 2026-11-19

- **PR #174**: test: define deck/input hash fixtures once in ProseCitations
- **PR #172**: docs: resolve split-pin rule contradiction in citation checker docstrings
- **Issue #173** (closed): Define the deck and input hash fixtures once in the prose citation tests
- **Issue #170** (closed): Consolidate the conflicting split-pin rules in citation checker docstrings
- **PR #168**: sim: remove dead node() in clamp-probe, add decision 0005, re-attest item 9

### 2026-11-18

- **PR #166**: ci: add least-privilege permissions block and re-attest item 10
- **PR #164**: ci: add merge_group trigger; append-only gate fails closed on an unusable base
- **Issue #165** (closed): ci.yml: add an explicit least-privilege permissions block (CodeQL alert 3)
- **Issue #162** (closed): Merge queue: add the merge_group trigger and adapt the PR-metadata gates

### 2026-11-17

- **PR #158**: chore(loom): resync installed Loom to v0.19.1306

### 2026-11-16

- **PR #154**: chore(loom): resync installed Loom to v0.19.1302
- **PR #152**: ci: narrow prose split-pin lookahead to the immediately-next line
- **Issue #151** (closed): check_prose_citations: the split-pin lookahead also completes across a blank line and across list items

### 2026-11-15

- **PR #150**: ci: catch prose hash pins split across lines by a reflow
- **Issue #148** (closed): check_prose_citations: a pin de-pinned by an un-backticked path name, or by a reflow onto the next line, still degrades to membership silently
- **PR #147**: ci: error on near-miss prose hash pins that silently degrade to membership
- **PR #145**: ci: catch omitted, mis-attributed and fenced-away prose citations
- **PR #143**: ci: assert prose citations against the signoff evidence they cite
- **PR #142**: docs: state the path-key separator rule as R3 in sim/README.md and qualify the #134 citation
- **PR #139**: docs: qualify the sim probe-index preamble for the pdk-smoke outlier row
- **PR #131**: netlist: adopt klt netlist --relative-paths so committed netlists are checkout-independent
- **Issue #146** (closed): check_prose_citations: a role-pinned hash degrades silently to membership-only on three phrasing variants
- **Issue #144** (closed): check_prose_citations: three measured residual gaps in the citation-drift class
- **Issue #140** (closed): Record path-key separator convention is documented only in the CI-gate docs, not in sim/README.md's record field conventions
- **Issue #137** (closed): No CI check cross-validates signoff prose citations against the committed evidence JSON
- **Issue #127** (closed): sim/README.md probe-table preamble is inaccurate for pdk-smoke (no README.md, kind: pdk-smoke)
- **Issue #124** (closed): Committed netlists carry absolute host paths: adopt klt netlist --relative-paths so regeneration is checkout-independent
- **PR #138**: docs: state the path-key separator convention for evidence records
- **PR #136**: docs: quote DRC report's voltage_domain_warnings; fix stale deck hash in signoff README
- **PR #132**: refactor(sim): extract the copy-pasted run.sh preamble and record tail into sim/lib/run_common.sh
- **PR #135**: ci: enforce record field-naming (R1), document conventions, diode-unit erratum
- **PR #128**: fix: reason-appropriate path-check failures; check dirs values in evidence format
- **PR #129**: docs: align ROADMAP and rule-coverage claims with the committed DRC report
- **PR #126**: ci: gate LVS report contents and freshness, exit 6 on unverified bodies
- **PR #125**: ci: scope the append-only guard to sim/ record directories
- **PR #123**: fix: carry diode area/perim in instance units (um2/um), drop refuted x1e12 conversion
- **PR #121**: fix: attribute the four unmet T1 items to the recorded no_evidence reason
- **PR #117**: Add diode-unit-probe: settle sky130 diode area/perim unit as um2/um
- **PR #115**: docs: count the supply clamps in the ring DRC envelope
- **PR #114**: refactor(layout): drop dead state, the region wrapper and seven ignored parameters
- **PR #111**: ci: commit sim probe logs without -f and reject dangling log references
- **PR #91**: docs: roadmap as of 2026-11-13
- **Issue #134** (closed): Evidence checker: PATH_KEY_RE needs a separator, so logdir/logfile-style keys are never path-checked
- **Issue #130** (closed): Rule-coverage doc omits the DRC report's voltage_domain_warnings; signoff/README.md quotes a superseded deck hash
- **Issue #122** (closed): ROADMAP.md: two coverage/gate claims are conservative but imprecise against their own cited sources
- **Issue #120** (closed): sim/ record provenance: two fields misreport what they hold (misnamed unit suffix, and ciel recorded 'unavailable' when installed)
- **Issue #118** (closed): Evidence checker: existence failures report as 'is not repo-relative', plus two doc/comment inaccuracies
- **Issue #113** (closed): Consolidate the copy-pasted sim run.sh preamble and record tail into one sim/lib helper (copies have already drifted)
- **Issue #116** (closed): Layout generator converts diode area/perim by the refuted x1e12 convention; drawn and simulated diode geometry disagree by 1e12
- **Issue #109** (closed): The append-only guard freezes sim/README.md, so the sim index cannot be updated and is stale
- **Issue #107** (closed): Establish the unit convention for sky130 diode area/perim, so G1 sizing has a defined starting point
- **Issue #106** (closed): A new sim probe's record/logs/*.log is gitignored, and a dangling log reference passes CI
- **Issue #99** (closed): Remove dead state, a passthrough wrapper and 7 ignored parameters from the layout generator
- **Issue #93** (closed): README attributes the four unmet T1 items to spec ratification; the record says no_evidence
- **Issue #90** (closed): README understates ring DRC coverage: "(but no supply clamp)" contradicts layout/ and signoff/ READMEs

### 2026-11-14

- **PR #110**: fix(layout): name every rail band in every edge cell so clamp bodies resolve to VSS
- **PR #108**: feat(sim): add G2 corner-skew probe for the 5 V thick-oxide devices
- **PR #105**: sim: add the G1/ESD.3 pad-diode probe at the ESD.2 current
- **PR #104**: test: collapse the twin open-guard-ring tests into one loop over GUARDED
- **PR #103**: refactor: drop the unread KINDS constants and the _tap_for pass-through
- **PR #101**: refactor(layout): draw clamp contact columns from the one sky130_devices rule
- **Issue #98** (closed): Collapse the duplicated open-guard-ring tests into one loop over GUARDED (and cover gpio_pulls)
- **Issue #97** (closed): Remove duplicated licon rule math: sky130_clamp._licons is sky130_devices._contacts
- **Issue #96** (closed): Single-corner probe: pad diode forward drop at the ESD.2 pulse current
- **Issue #95** (closed): vdd LVS report has body_verification "unverified" for 815 nfet bodies; find the cause
- **Issue #94** (closed): Gate G2 probe: do the sky130 skew corners move the 5 V devices?
- **Issue #88** (closed): Remove the never-used KINDS and FILL_KINDS constants from layout/sky130_cells.py
- **PR #89**: docs: align README status, evidence and layout block with the signoff record
- **Issue #86** (closed): README overstates and understates repo state: four claims contradicted by signoff evidence (fix requires re-pinning the item-10 attestation)

### 2026-11-12

- **PR #83**: Bump Repo Skills 0.25.10 -> 0.26.1

### 2026-11-10

- **PR #80**: chore: remove diag_lvs_without_diodes.py and fix stale gpio LVS note
- **Issue #75** (closed): Remove diag_lvs_without_diodes.py: klt 0.9.x resolves the diode cards it works around

### 2026-11-07

- **PR #77**: Bump Repo Skills 0.25.1 -> 0.25.10

### 2026-11-06

- **PR #74**: feat(sim): add G6 single-corner RC clamp probe
- **Issue #72** (closed): Add the G6 single-corner probe: RC supply clamps under a power-up ramp and an HBM pulse
- **PR #73**: feat(signoff): bump klt to 0.9.1 and cite ring LVS match for item 4
- **PR #70**: chore(signoff): bump klt to 0.9.0 and regenerate evidence; gpio LVS matches
- **Issue #44** (closed): Draw device-bearing GPIO and clamp layout so klt lvs can match the cells and the ring

### 2026-10-31

- **PR #68**: Bump Repo Skills 0.24.7 -> 0.25.1

### 2026-10-30

- **PR #66**: feat: check fill_1 DRC in abutment context with klt --tile
- **Issue #32** (closed): T1 item 3 (DRC clean): klt drc clean on every cell and the assembled ring, coverage quoted against spec/klt-rule-coverage.md

### 2026-10-29

- **PR #57**: fix(signoff): model VDD-bodied GPIO wells and label internal nets for clean ring ERC
- **Issue #56** (closed): ERC: 56 missing_tie + 1 unlabelled_conductor on the ring with GPIO devices (PR #54)

### 2026-10-27

- **PR #62**: docs(layout): drop stale TAP_SPAN literal from README
- **Issue #60** (closed): layout/README.md states TAP_SPAN as 14 um; sky130_blocks.py sets 18.0 um
- **PR #59**: feat(layout): ring every pad-connected GPIO bank and tap long groups for LU.2
- **Issue #53** (closed): GPIO: tap distance (LU.2) fails and only the driver banks have guard rings (LU.4)
- **PR #54**: feat: draw wired GPIO devices from the netlists, re-record DRC and LVS evidence
- **Issue #46** (closed): Draw device-bearing GPIO sub-block layout so klt lvs matches sky130_ioring_gpio
- **Issue #52** (closed): Clamp drawing shorts VDDIO, VDD and VSS in the ring (erc.supply_short)
- **PR #51**: feat(layout): draw supply clamp devices in vddio and vdd at netlist W/L/m
- **Issue #48** (closed): Draw supply clamp layout and get klt lvs past the MIM m=2 refusal for vddio, vdd and ring
- **PR #50**: feat(signoff): klt erc supply spec, ring ERC report and split-seam negative check
- **Issue #36** (closed): T1 item 11 (power delivery): klt erc supply spec for VDDIO/VDD/VSS ring continuity
- **PR #45**: feat(signoff): add klt lvs report generator and per-cell LVS evidence
- **Issue #33** (closed): T1 item 4 (LVS clean): klt lvs match of each cell and the ring against the item-1 netlists
- **Issue #47** (closed): x
- **PR #39**: feat(signoff): attest T1 item 10 repo hygiene, bump klt to 0.8.0
- **Issue #35** (closed): T1 item 10 (repo hygiene): hygiene inventory attested with klt signoff --attest 10, README reproduction section
- **PR #40**: feat(design): add sky130 I/O ring xschem sources and netlists for T1 item 1
- **Issue #30** (closed): T1 item 1 (design sources): xschem schematics and derived netlists for the GPIO, VDDIO/VDD/VSS pads, corner, fillers and the demonstration ring
- **PR #42**: feat(signoff): cite ring DRC report for T1 item 3 and re-check reports in CI
- **PR #38**: feat(signoff): attest T1 item 9 testbenches and check the attestation in CI
- **PR #37**: feat(layout): generate closed sky130 I/O ring stream and cite it for T1 item 2
- **Issue #34** (closed): T1 item 9 (testbenches shipped): testbench inventory over the PDK smoke and the cell benches, attested with klt signoff --attest 9
- **Issue #31** (closed): T1 item 2 (layout): drawn GDS for every ring cell and the assembled ring, generated and abutment-clean by construction

