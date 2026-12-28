# HurleyRaptorAISDLC Status Report

**Lane:** HurleyRaptorAISDLC  
**Updated:** 2026-12-28  
**Source of truth:** `Brain/HurleyRaptorAISDLC_Pipeline/queue.json`

## Waiting for Human Input / RLH Gate
*(none)*

## In Progress
*(none)*

## Queued (READY)
| ID | Priority | Summary | Next Action |
|---|---|---|---|
| IDEA-001 | P1 | Add `run_id` tag to status bar display | Run baseline HurleyRaptorAISDLC pass |

## Backlog
| ID | Priority | Summary | Origin / Next Action |
|---|---|---|---|
| Q-031 | P2 | Review repository-wide file-access boundaries across retrieval and attachment mechanisms | Origin: LPFastFix Q-028. Architectural review finding, not a demonstrated unauthorized disclosure |
| Q-032 | P3 | Evaluate supported attachment formats and clear rejection behavior | Origin: Q-029 unsupported `.diff` attachment failure |
| Q-033 | P2 | Capture application and provider exceptions in both chat and backchannel logs, with relevant agent, focus, job, lesson and command correlation when available | Origin: Q-029 observed UI-only exception. Distinguish attempted delivery from confirmed delivery and protect sensitive data |
| Q-040 | P2 | Investigate GUI responsiveness under heavy concurrent LLM activity. Evaluate dispatcher/threading behavior; root cause is not yet confirmed. | Origin: human. Future investigation; do not start during backlog intake |
| Q-041 | P3 | Design configurable lifecycle/connectivity hooks with human-readable greetings, verified delivery and failure feedback. | Origin: human. Future design investigation; do not start during backlog intake |
| Q-042 | P2 | Provide a read-only backchannel API for reliable current date, time, time zone and appropriate runtime information. Evaluate additional safe computer-information capabilities as needed. | Origin: human. Future investigation; define and assess read-only runtime-information capabilities without implementation during intake |
| Q-044 | P2 | Independently audit the Living Process by evaluating expected versus observed behavior, recurring fallout, human intervention, evidence reuse, unnecessary work and learning opportunities. | Origin: human. Future independent audit; consider Wolff as responsible auditor without introducing a mandatory workflow gate |

## Deferred
| ID | Priority | Summary | Next Action |
|---|---|---|---|
| Q-012 | P3 | Investigate workspace-specific agent role mapping and ActiveDirectory overrides | Deferred backlog item; no implementation during standup |

## Cross-Lane Escalations
*(none)*
