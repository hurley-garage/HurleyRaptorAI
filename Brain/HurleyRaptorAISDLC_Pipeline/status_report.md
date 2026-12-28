# HurleyRaptorAISDLC Status Report

**Lane:** HurleyRaptorAISDLC  
**Updated:** 2026-12-27  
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

## Deferred
| ID | Priority | Summary | Next Action |
|---|---|---|---|
| Q-012 | P3 | Investigate workspace-specific agent role mapping and ActiveDirectory overrides | Deferred backlog item; no implementation during standup |

## Cross-Lane Escalations
*(none)*
