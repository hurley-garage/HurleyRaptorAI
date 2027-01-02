# AgentSchool: R02 Closure Receipt (Claude)

Date: 2027-01-01
Scope: targeted design closure check. **No implementation, installation, queueing, experiment or spending is approved by this receipt.**

## Reviewer and read status

**Reviewer:** Claude Opus 5.6 (`claude-opus-5-6`), in the Claude app.

| File | Status |
|---|---|
| `AgentSchool_Master_Plan_v0.2.1_R02_Amendment_20270101.md` | Read in full. SHA-256 matches (`c2618165...c69a`). |
| `AgentSchool_Research_Development_Master_Plan_v0.2_20270101.md` | Read in full for R02, earlier in this conversation. SHA-256 matched then (`d6078f31...ee72b`). |
| `AgentSchool_Design_Review_Claude_R02.md` (`1jupQkfcSKmT2Y0W_dFLfns0dnCVc3GvM`) | My own report, written earlier in this conversation. |

I have not opened the Gemini or Grok R02 reports. I know them only through the amendment.

## Verdict: ACCEPT FOR G0 HUMAN DESIGN APPROVAL

All seven R02 conditions are met in the design. No material condition remains. This accepts the design only. It does not show that any safeguard, control or cost estimate works.

## Conditions checked

| R02 finding | Amendment | Result |
|---|---|---|
| R2-01 capped target | 2.1 | **Met.** The target is on the capped scale and not yet frozen. |
| R2-02 token cap | 2.1, 2.2 | **Met.** It is a safety stop with a 5% trigger and a check by arm. |
| R2-03 promotion checks | 3 | **Met.** Promotion is disabled in Pilot A, and that is tested. |
| R2-04 replication | 2.3 | **Met, modified.** Two far families and six placebos. I accept separate task instances per block. |
| R2-05 exposed far tasks | 2.2, 2.3 | **Met.** Real families are private, and prompts are frozen first. |
| R2-06 calibration | 2.2, 2.3 | **Met.** 36 trials, a reachable control and ordered verdicts. |
| R2-07 support rule | 2.4 | **Met.** Benefit and meaningful benefit are separate claims. |
| R2-08 B pilot size | 4, 5 | **Met.** Six runs. The harness build is inside the A2 ceiling. |
| R2-09 lineages | 4 | **Met.** One lineage per cell is only a case study. S1 versus S0 comes first. |
| R2-10 failed-ticket cost | 4 | **Met.** |
| R2-11 labels | 2.3, 4 | **Met.** |

**Greenfield:** Charlie's from-scratch comparison is preserved as a separately funded feasibility case. It is postponed, not canceled, and cannot be used to rank methods.

**Arithmetic confirmed:** 36 + 240 + 60 + 30 = 366 planned episodes, or $91.50 at the cap. A3 is $82.50 plus a $16.50 reserve, or $99, inside $110. Experiment A totals $150, 24 hours and 24 days.

## Notes for G1 (not conditions)

1. **Who writes the private task families?** The harness builder may not see them, so the custodian must supply or alter working task code. That effort has no separate budget line, and A2 allows Charlie only 4 hours. This is the gate I think is most likely to cause trouble.
2. **A2 is tight.** At full caps, calibration uses $9 of $25. That leaves $16 for building the harness, mock tests and the compatibility spike. Stopping or re-budgeting is the right response if it does not fit.
3. **Block analysis.** Each block has its own author *and* its own placebo, so M-versus-P differences between blocks mix the two. Instance effects also mix with run-to-run noise because nothing is repeated. This is acceptable for an instrument pilot and should be stated in the analysis plan.
4. **Number of lineages.** "At least two" is a floor, not a likely answer. Two give almost no precision. Let the power calculation decide.

## Remaining execution gates

- **G0:** Charlie approves the design, G1 planning scope and explicit limits.
- **G1:** freeze the protocol, model, caps, target, analysis plan, exclusions, isolation method and seed commitments. **Name the role owners:** neutral builder, custodian, prompt author, operator and independent analyst.
- **After G1:** separate approval is required before any installation, code, pilot run or spending.
- **A2:** safety, leakage, accounting, stop and recovery, disabled promotion, and calibration must actually pass.
- **A3:** the projected cost plus reserve must fit before the run starts.
- **Experiment B:** unauthorized. The Raptor audit, hidden-test custody, PB-maintenance and PB-greenfield each need their own approval.

No existing artifact or repository was modified.
