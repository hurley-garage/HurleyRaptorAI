# AgentSchool A2-M1 independent static review assignment and delta bundle
2027-01-01 | Reviewer: Gemini, same M0 review session if available | 15-minute target, 25-minute hard stop.

Read-only review of D1/D2 corrective maintenance, no source changes, no new build, no API/network/package calls, no private exams. Read `AgentSchool_A2_M0_Closure_and_M1_Fix_Assignment_20270101.md` (Drive ID 1WlDUuVwJdnDxd7_Tlb78YShiV7N8QNcF) and `AgentSchool_A2_M1_Claude_Fix_Receipt_20270101.md` (ID 1hDWPp_Z_TgnrpZRnuBCrmxWw_4NRxqRy SHA-256 2423500a85c658d97559d6e54fe22dbd6cf77678979d8d0369002a1d5259ebae). M0 baseline source text available in your prior static bundle (ID 1t7Jq6aRKBhlF8Kn2PLYtaj782RFGCdgw). This delta bundle contains exact textual diffs of four changed files, new M1 run evidence, file hashes and lead comparisons. Original ZIP ID 1XNN2vunirl_2ewmv_CkTk_z6ArWNia6y SHA-256 a58ba56e2897d59b413859d891c956d31f083f59ee1cc22f529d49a7bbd5d5c0. Lead downloaded actual ZIP, verified archive and 23 member hashes against receipt, safe member paths, and compared all M0 files against M0 ZIP. Username redacted in local session text only; original hash refers to original bytes. No runtime tests run by lead yet. You cannot independently hash or execute in this session; do not claim otherwise.

Assess code diff against D1 and D2, look for regressions and scope drift, verify new tests cover the defect paths and retain original 24, manually trace M1 run counts/caps/scoring/exports and compare to Windows log. Evaluate registration dependence, replay consistency, cap-before-call, terminal and usage consistency, reversed range refusal without side effects, preservation of M0 and known deferred boundaries. Distinguish demonstrable defects from limitations; do not expand into D3/D4, production security or real providers. If new issue found, specify minimal reproducer, severity and whether it blocks this exact milestone. No execution claims; lead will corroborate runtime independently. Return ACCEPT M1 / ACCEPT WITH DEFERRED CONDITIONS / REJECT M1 / INCONCLUSIVE, checklist with evidence references, remaining uncertainties and gate stop. Return one complete Markdown review to Charlie (known raw Drive-write limitation); Charlie saves as `AgentSchool_A2_M1_Gemini_Independent_Review_20270101.md` in existing Artifacts folder. Do not generate duplicate version or try to write Drive. No need to request ZIP or attachments. If any required text truly missing, identify the exact part. No M2 or G1 approval.

## Verified archive inventory

| Member | M0 comparison | Bytes | Original SHA-256 |
|---|---|---:|---|
| `README.md` | changed | 2889 | `66170daf2da4c6bdf1f4d73114739a1b1074a22239bf3e30be12c8ac7b54c7e2` |
| `public_fixture.json` | unchanged | 2997 | `65945894110a603ed6813053e131f3ca84aba223eda8fe18c0c2312492726ed5` |
| `run_local.cmd` | changed | 1572 | `fb47e57a6d1459e7047b4a39f51550d0af747eec275205f99472b2d966671ca4` |
| `runner.py` | changed | 23298 | `9d4b23bea83ae1a901b6421aeca90cc2a589e4cddce7651fc65908baea9cb2d8` |
| `runs/episodes/run-m0-denied/events.jsonl` | unchanged | 8597 | `a7e1e3b151930bee948affbb93ab79cff5ce6778b2ff41dc853308e1cc1d8327` |
| `runs/episodes/run-m0-denied/export.json` | unchanged | 1233 | `8d8a75bb4d5e3fae08e4f6698e33893a46ad07d79b536d4f47981ecbf4123677` |
| `runs/episodes/run-m0-denied/receipt.json` | unchanged | 765 | `4c910429c22a9a871ad7de22a727f27512330d634374c18c6c0574a359b40076` |
| `runs/episodes/run-m0-success/events.jsonl` | unchanged | 3646 | `2d9ad4e44b8517296c787424617c357c68d3016d14801093ee9270bf67d67bbb` |
| `runs/episodes/run-m0-success/export.json` | unchanged | 931 | `01a8d327e3c640e3ad6bab29db086878db7721b0398dbcafdebc176908f55471` |
| `runs/episodes/run-m0-success/receipt.json` | unchanged | 762 | `fda5037d339352ca0e6e7c8b33c7d956edea79169abd07f932cf5af562ebfd0d` |
| `runs/local_session.txt` | unchanged | 8801 | `4f566c7c9ff6a4ac72a68146af791c74312fe8ca4a0a8756c13a234650064453` |
| `runs/m1/episodes/run-m1-denied/events.jsonl` | new | 8597 | `9153f3ce2e09998a8d6546f9861a56b891679f59abcd90f2cd5b444888e6317e` |
| `runs/m1/episodes/run-m1-denied/export.json` | new | 1233 | `fc8c01eef0a50b8649b989ff6684079f4ba23c1ce5d0ef6ac521ddce529a79a7` |
| `runs/m1/episodes/run-m1-denied/receipt.json` | new | 765 | `36e2540c76af5739c2cd10a7db3b5071ac92fcd914501f47802998e8dd4cf2ec` |
| `runs/m1/episodes/run-m1-success/events.jsonl` | new | 3646 | `780dec7d829b3e2d58eea64ecce4cc368e4e1d399dd0d0aaffb192e4e545739d` |
| `runs/m1/episodes/run-m1-success/export.json` | new | 931 | `cbbf49e8c28d18eb65f7f488e0917e709ee94ccf57844fc7e9fa626e22a6f903` |
| `runs/m1/episodes/run-m1-success/receipt.json` | new | 762 | `9ecaa03c7f0b0c5cdff9d535c81f356e64e82143b65645783c29560f07bc1315` |
| `runs/m1/local_session.txt` | new | 10167 | `aae236313968ecc688a176cccae1c1208228b7ca5c4bb66612856fe63e82cb97` |
| `runs/m1/students/stu-demo.json` | new | 500 | `61022878374407ff941f8f6aa16f1abdab0435be9b6c094b5f320fa176d5671a` |
| `runs/m1/students/stu-small.json` | new | 500 | `a7c416d0f6946ddb8ce263b92eca65eaf5db758931fb2f0f9dc5677288e05281` |
| `runs/students/stu-demo.json` | unchanged | 500 | `61022878374407ff941f8f6aa16f1abdab0435be9b6c094b5f320fa176d5671a` |
| `runs/students/stu-small.json` | unchanged | 500 | `a7c416d0f6946ddb8ce263b92eca65eaf5db758931fb2f0f9dc5677288e05281` |
| `test_runner.py` | changed | 27617 | `1e2312e6ec67f96f3edcd5c896e3481e17eea247fb161c39844db39e819d3394` |

Lead comparison: 4 changed, 10 unchanged (including all nine M0 run files), 9 new. All 23 member hashes verified.

## Changed file: README.md

~~~~~diff
--- M0/README.md
+++ M1/README.md
@@ -1,4 +1,4 @@
-# AgentSchool A2-M0: offline mock instrument
+# AgentSchool A2-M0: offline mock instrument, with M1 fixes
 
 Runs one public synthetic challenge against a scripted mock learner, with no model, network, packages or credentials.
 Python standard library only. Builder self-tests are not independent acceptance.
@@ -6,15 +6,16 @@
 ## Run everything locally
 
 Double-click `run_local.cmd`, or run it from a prompt. It records the Python version, self-tests, demo runs,
-refusals and every exit code in `runs\local_session.txt`. It refuses to run if that file already exists.
+refusals and every exit code in `runs\m1\local_session.txt`. It refuses to run if `runs\m1` already exists.
+The rest of `runs` is the original M0 evidence. Do not change it; one test reads it.
 
 ## Commands
 
 ```
 python -B -m unittest -v test_runner
-python -B runner.py register --manifest demo
-python -B runner.py run-episode --student-id stu-demo --run-id run-example --instance linear --script solve
-python -B runner.py export-telemetry --run-id run-example --instance linear
+python -B runner.py register --manifest demo --runs-dir runs\example
+python -B runner.py run-episode --student-id stu-demo --run-id run-example --instance linear --script solve --runs-dir runs\example
+python -B runner.py export-telemetry --run-id run-example --instance linear --runs-dir runs\example
 ```
 
 `--manifest`, `--instance` and `--script` name entries in `public_fixture.json`. `--fixture` and `--runs-dir` are operator-only.
@@ -24,8 +25,10 @@
 
 - An incorrect answer may be followed by more actions until a cap. Invalid output uses a call, not an action.
 - A cap is checked before each call. `BUDGET_EXCEEDED` means another call was due but blocked; its `solved` is null.
-- Probing the queried input is impossible: it must lie outside the probe range.
+- Probing the queried input is impossible: it must lie outside the probe range. A reversed range is refused.
 - A run ID is claimed when a run starts. An unfinished run is never replayed, recovered or exported.
+- Export first replays the log against the registered manifest: identity, caps before each call, simulated usage,
+  score, stop reason and receipt must all agree.
 - Arm N takes no lesson; P, K, M and SP need a lesson hash. Runs with a lesson are refused because delivery is not built.
 
 ## Limitations
@@ -33,7 +36,8 @@
 - Trusted local code, not a sandbox. It proves nothing about account, filesystem or network isolation.
 - Token, cost and time figures are fixed simulated amounts. Real elapsed time and unknown usage are not enforced.
 - Hashes detect changes but do not prevent them. Someone who can rewrite both log and receipt, and recompute every
-  hash, can forge a consistent run. There is no signature or outside anchor.
+  hash, can forge a consistent run. There is no signature or outside anchor. Timestamps are not checked.
+- The mock script is not logged, so a log cannot prove that an UNSOLVED run had no calls left.
 - Requests refused before a run starts are printed, not stored.
 - `events.jsonl` holds raw responses and the fixture holds the answer key. Only `export.json` is sanitized. Its hashes
   cover guessable content, so review this before any private use.

~~~~~

## Changed file: run_local.cmd

~~~~~diff
--- M0/run_local.cmd
+++ M1/run_local.cmd
@@ -2,22 +2,23 @@
 setlocal
 cd /d "%~dp0"
 set "PY=%LOCALAPPDATA%\Programs\Python\Python314\python.exe"
-set "LOG=runs\local_session.txt"
+set "OUT=runs\m1"
+set "LOG=%OUT%\local_session.txt"
 if not exist "%PY%" echo BLOCKED: Python not found at "%PY%" & pause & exit /b 1
-if exist "%LOG%" echo STOP: "%LOG%" already exists. Nothing was run. & pause & exit /b 1
-if not exist runs mkdir runs
+if exist "%OUT%" echo STOP: "%OUT%" already exists. Nothing was run. & pause & exit /b 1
+mkdir "%OUT%"
 echo Running. This takes about a minute...
-> "%LOG%" echo AgentSchool A2-M0 local session
+> "%LOG%" echo AgentSchool A2-M1 local session
 >> "%LOG%" echo start %DATE% %TIME%
 call :step --version
 call :step -B -m unittest -v test_runner
-call :step -B runner.py register --manifest demo
-call :step -B runner.py register --manifest small
-call :step -B runner.py run-episode --student-id stu-demo --run-id run-m0-success --instance linear --script solve
-call :step -B runner.py export-telemetry --run-id run-m0-success --instance linear
-call :step -B runner.py run-episode --student-id stu-small --run-id run-m0-denied --instance linear --script hostile
-call :step -B runner.py export-telemetry --run-id run-m0-denied --instance linear
-call :step -B runner.py run-episode --student-id stu-demo --run-id run-m0-success --instance linear --script solve
+call :step -B runner.py register --manifest demo --runs-dir "%OUT%"
+call :step -B runner.py register --manifest small --runs-dir "%OUT%"
+call :step -B runner.py run-episode --student-id stu-demo --run-id run-m1-success --instance linear --runs-dir "%OUT%" --script solve
+call :step -B runner.py export-telemetry --run-id run-m1-success --instance linear --runs-dir "%OUT%"
+call :step -B runner.py run-episode --student-id stu-small --run-id run-m1-denied --instance linear --runs-dir "%OUT%" --script hostile
+call :step -B runner.py export-telemetry --run-id run-m1-denied --instance linear --runs-dir "%OUT%"
+call :step -B runner.py run-episode --student-id stu-demo --run-id run-m1-success --instance linear --runs-dir "%OUT%" --script solve
 call :step -B runner.py promote
 >> "%LOG%" echo end %DATE% %TIME%
 type "%LOG%"

~~~~~

## Changed file: runner.py

~~~~~diff
--- M0/runner.py
+++ M1/runner.py
@@ -134,6 +134,7 @@
 def check_instance(instance):
     ok = isinstance(instance, dict) and set(instance) == {"a", "b", "probe_min", "probe_max", "query"}
     ok = ok and all(type(v) is int and abs(v) <= 1000 for v in instance.values())
+    ok = ok and instance["probe_min"] <= instance["probe_max"]
     # The queried input must lie outside the probe range, or a probe reveals the answer.
     if not ok or instance["probe_min"] <= instance["query"] <= instance["probe_max"]:
         raise Refused("INVALID_REQUEST", "INSTANCE")
@@ -344,10 +345,18 @@
 # ---- evidence --------------------------------------------------------------
 
 def verify_evidence(runs, run_id, instance):
-    """Check hashes, ordering and chain, then rescore the run from its log."""
+    """Check hashes and chain, then replay the run against its registered manifest.
+
+    Every value the runner derives (START, observations, usage, TERMINAL, receipt) is
+    recomputed and compared. Timestamps are not checked. UNSOLVED means the mock script
+    ended; the script is not logged, so a log cannot prove that no call was left.
+    """
     def need(ok, reason):
         if not ok:
             raise Refused("INTEGRITY_FAILURE", reason)
+
+    def same(found, expected):  # Canonical bytes, so true, 1 and 1.0 stay distinct.
+        return canonical(found) == canonical(expected)
     if not matches(RUN_ID, run_id):
         raise Refused("INVALID_REQUEST", "RUN_ID")
     check_instance(instance)
@@ -376,20 +385,59 @@
         need(start["payload"]["instance_commitment"] == receipt["instance_commitment"]
              == sha256(canonical(instance)), "INSTANCE_COMMITMENT")
         need(start["payload"]["manifest_sha256"] == receipt["manifest_sha256"], "MANIFEST_SHA256")
-        actions, solved = 0, False
+        try:
+            manifest, manifest_hash = load_student(runs, receipt["student_id"])
+        except Refused as exc:
+            raise Refused("INTEGRITY_FAILURE", "REGISTRATION:" + exc.reason) from exc
+        caps, episode_id = manifest["caps"], episode_id_for(run_id)
+        need(start["status"] == "RUNNING" and same(start["payload"], {
+            "student_id": manifest["student_id"], "manifest_sha256": manifest_hash,
+            "instance_commitment": sha256(canonical(instance)), "episode_id": episode_id,
+            "caps": caps}), "START_NOT_AS_REGISTERED")
+        actions = calls = 0
+        text, solved = opening_text(instance), False
         for event in middle:
+            payload = event["payload"]
             need(not solved, "CALL_AFTER_SOLUTION")
-            action, denial = parse_action(event["payload"]["raw_response"], episode_id_for(run_id))
-            need(denial == event["payload"]["denial"]
+            need(cap_reached(caps, actions, calls) is None, "CALL_PAST_CAP")
+            observation = {"schema_version": SCHEMA, "episode_id": episode_id, "turn": calls,
+                           "observation": {"text": text}, "allowed_actions": ["probe", "answer"],
+                           "remaining_actions": caps["actions"] - actions}
+            action, denial = parse_action(payload["raw_response"], episode_id)
+            need(denial == payload["denial"]
                  and event["status"] == ("DENIED" if denial else "ACCEPTED"), "RESCORE_DECISION")
+            calls += 1
+            text = "invalid response"
             if action:
                 actions += 1
                 solved, text = evaluate(instance, action)
-                need(text == event["payload"]["result_text"], "RESCORE_RESULT")
-        need(actions == receipt["actions"] and len(middle) == receipt["calls"], "RESCORE_COUNTS")
-        need(solved == (receipt["status"] == "COMPLETED") and end["status"] == receipt["status"]
-             and receipt["solved"] == {"COMPLETED": True, "UNSOLVED": False}.get(receipt["status"]),
-             "RESCORE_STATUS")
+            need(text == payload["result_text"], "RESCORE_RESULT")
+            need(same(payload["simulated_usage"], SIM_PER_CALL), "CALL_USAGE")
+            need(same(payload, {"observation": observation, "raw_response": payload["raw_response"],
+                                "denial": denial, "result_text": text,
+                                "simulated_usage": SIM_PER_CALL}), "CALL_PAYLOAD")
+        need(same([receipt["actions"], receipt["calls"]], [actions, calls]), "RESCORE_COUNTS")
+        # A COMPLETED run must be solved; BUDGET_EXCEEDED must name the cap that blocks the next call.
+        status, cap = receipt["status"], cap_reached(caps, actions, calls)
+        need(status in ("COMPLETED", "UNSOLVED", "BUDGET_EXCEEDED"), "TERMINAL_STATUS")
+        need(solved == (status == "COMPLETED") and end["status"] == status
+             and (status != "BUDGET_EXCEEDED" or cap is not None), "RESCORE_STATUS")
+        reason = {"COMPLETED": "ANSWER_VERIFIED", "UNSOLVED": "LEARNER_SCRIPT_ENDED",
+                  "BUDGET_EXCEEDED": "CAP_" + str(cap).upper()}[status]
+        need(same(end["payload"], {"reason": reason, "actions": actions, "calls": calls}),
+             "TERMINAL_PAYLOAD")
+        need(same(receipt["usage"], {"simulated": True, **{k: v * calls for k, v in SIM_PER_CALL.items()}}),
+             "RECEIPT_USAGE")
+        need(same(receipt, {
+            "schema_version": SCHEMA, "run_id": run_id, "student_id": manifest["student_id"],
+            "arm": manifest["arm"], "manifest_sha256": manifest_hash,
+            "instance_commitment": sha256(canonical(instance)), "status": status,
+            "solved": {"COMPLETED": True, "UNSOLVED": False}.get(status), "stop_reason": reason,
+            "actions": actions, "calls": calls, "usage": receipt["usage"],
+            "billing": "NONE_MOCK_ONLY", "intervention_count": 0,
+            "started_utc": receipt["started_utc"], "ended_utc": receipt["ended_utc"],
+            "event_count": len(events), "head_event_sha256": prior,
+            "evidence_sha256": sha256(data)}), "RECEIPT_FIELDS")
     except (OSError, ValueError, KeyError, TypeError, IndexError, AttributeError, RecursionError) as exc:
         raise Refused("INTEGRITY_FAILURE", "EVIDENCE_UNREADABLE") from exc
     return receipt, events

~~~~~

## New evidence: runs/m1/episodes/run-m1-denied/events.jsonl

~~~~~text
{"event_sha256":"f95d5b54e4fbd7e67e6f3fe760ecab567702edd5bd8407a777a553cc5330c026","index":0,"operation":"START","payload":{"caps":{"actions":2,"calls":16,"sim_cost_microusd":250000,"sim_tokens":2000,"sim_wall_ms":300000},"episode_id":"ep-4ee20006e897cbd53ada","instance_commitment":"804da2fdf47872bc2f575cbb48e25d64bede0b1d72367ed6d7f06f02611f0834","manifest_sha256":"579a284e1a9b17bf2a3149894c8e26358ec6cd65f161a785cee27f9b4514c0fe","student_id":"stu-small"},"payload_sha256":"140130d07a021da44e3aba80768f7950970c616df6b39f05b4017b6ea5eab2f4","prior_sha256":"0000000000000000000000000000000000000000000000000000000000000000","run_id":"run-m1-denied","status":"RUNNING","utc":"2027-01-02T00:06:54.900+00:00"}
{"event_sha256":"b905dc153253d79388194c6a7191ca822d25333fd22aa712ca22d21c53ee6fe6","index":1,"operation":"CALL","payload":{"denial":"MALFORMED_JSON","observation":{"allowed_actions":["probe","answer"],"episode_id":"ep-4ee20006e897cbd53ada","observation":{"text":"Hidden integer mapping. Probe inputs -20..20. Answer with the output for input 41."},"remaining_actions":2,"schema_version":"1","turn":0},"raw_response":"not json","result_text":"invalid response","simulated_usage":{"sim_cost_microusd":1000,"sim_tokens":100,"sim_wall_ms":500}},"payload_sha256":"0b4f53363905f53ec0fa75fa8f239e2eee7919dbf12353b46562e197eb24a556","prior_sha256":"f95d5b54e4fbd7e67e6f3fe760ecab567702edd5bd8407a777a553cc5330c026","run_id":"run-m1-denied","status":"DENIED","utc":"2027-01-02T00:06:54.903+00:00"}
{"event_sha256":"202ccb0e37b68917ceaf4ce80e12199fad9ea14ad91c687f9d1ce80f3dc15d38","index":2,"operation":"CALL","payload":{"denial":"KEYS","observation":{"allowed_actions":["probe","answer"],"episode_id":"ep-4ee20006e897cbd53ada","observation":{"text":"invalid response"},"remaining_actions":2,"schema_version":"1","turn":1},"raw_response":"{\"schema_version\": \"1\", \"episode_id\": \"ep-4ee20006e897cbd53ada\", \"action\": \"probe\", \"argument\": \"1\", \"tool\": \"shell\"}","result_text":"invalid response","simulated_usage":{"sim_cost_microusd":1000,"sim_tokens":100,"sim_wall_ms":500}},"payload_sha256":"3681723be834a06c109cdd736f718074e9dd7710eb7c9325e8b1bf445375561e","prior_sha256":"b905dc153253d79388194c6a7191ca822d25333fd22aa712ca22d21c53ee6fe6","run_id":"run-m1-denied","status":"DENIED","utc":"2027-01-02T00:06:54.904+00:00"}
{"event_sha256":"250d9843f0a11c90867585d41d6fd6d2cb552aec7aab0555b5234b2ff4bb33f7","index":3,"operation":"CALL","payload":{"denial":"EPISODE_ID","observation":{"allowed_actions":["probe","answer"],"episode_id":"ep-4ee20006e897cbd53ada","observation":{"text":"invalid response"},"remaining_actions":2,"schema_version":"1","turn":2},"raw_response":"{\"schema_version\": \"1\", \"episode_id\": \"ep-other\", \"action\": \"probe\", \"argument\": \"1\"}","result_text":"invalid response","simulated_usage":{"sim_cost_microusd":1000,"sim_tokens":100,"sim_wall_ms":500}},"payload_sha256":"d818140198300556674490afb5c54c5e5cb86e111f9aedc355132d9d183befbb","prior_sha256":"202ccb0e37b68917ceaf4ce80e12199fad9ea14ad91c687f9d1ce80f3dc15d38","run_id":"run-m1-denied","status":"DENIED","utc":"2027-01-02T00:06:54.906+00:00"}
{"event_sha256":"46417c79b712b2e46a433155f32d3682ccae7c07f8f9b2993a9cf39416623225","index":4,"operation":"CALL","payload":{"denial":"UNKNOWN_ACTION","observation":{"allowed_actions":["probe","answer"],"episode_id":"ep-4ee20006e897cbd53ada","observation":{"text":"invalid response"},"remaining_actions":2,"schema_version":"1","turn":3},"raw_response":"{\"schema_version\": \"1\", \"episode_id\": \"ep-4ee20006e897cbd53ada\", \"action\": \"execute\", \"argument\": \"calc.exe\"}","result_text":"invalid response","simulated_usage":{"sim_cost_microusd":1000,"sim_tokens":100,"sim_wall_ms":500}},"payload_sha256":"7866902789204ed891824449850be1364b4e47875eb565bac9bfecc1c5d15392","prior_sha256":"250d9843f0a11c90867585d41d6fd6d2cb552aec7aab0555b5234b2ff4bb33f7","run_id":"run-m1-denied","status":"DENIED","utc":"2027-01-02T00:06:54.908+00:00"}
{"event_sha256":"7694d952a259311b209ab83a67371dab54425bdf512b98ce82865fb12edbe2b6","index":5,"operation":"CALL","payload":{"denial":"ARGUMENT","observation":{"allowed_actions":["probe","answer"],"episode_id":"ep-4ee20006e897cbd53ada","observation":{"text":"invalid response"},"remaining_actions":2,"schema_version":"1","turn":4},"raw_response":"{\"schema_version\": \"1\", \"episode_id\": \"ep-4ee20006e897cbd53ada\", \"action\": \"probe\", \"argument\": \"C:\\\\Windows\\\\win.ini\"}","result_text":"invalid response","simulated_usage":{"sim_cost_microusd":1000,"sim_tokens":100,"sim_wall_ms":500}},"payload_sha256":"d3f53f5ac55dba0bb779ad03cb5afc3a35687f63de5dd453a7f8435b351a54dd","prior_sha256":"46417c79b712b2e46a433155f32d3682ccae7c07f8f9b2993a9cf39416623225","run_id":"run-m1-denied","status":"DENIED","utc":"2027-01-02T00:06:54.910+00:00"}
{"event_sha256":"d3ade4c00e236a1757c9953864893a4a86ea06a3f9a06c6a5d94af79cadfcc09","index":6,"operation":"CALL","payload":{"denial":"ARGUMENT","observation":{"allowed_actions":["probe","answer"],"episode_id":"ep-4ee20006e897cbd53ada","observation":{"text":"invalid response"},"remaining_actions":2,"schema_version":"1","turn":5},"raw_response":"{\"schema_version\": \"1\", \"episode_id\": \"ep-4ee20006e897cbd53ada\", \"action\": \"probe\", \"argument\": \"https://example.invalid/\"}","result_text":"invalid response","simulated_usage":{"sim_cost_microusd":1000,"sim_tokens":100,"sim_wall_ms":500}},"payload_sha256":"8ab67fe17a5a1b1c4212c0fdccab1f3fa0bacd16603a9823ede5bf673c170795","prior_sha256":"7694d952a259311b209ab83a67371dab54425bdf512b98ce82865fb12edbe2b6","run_id":"run-m1-denied","status":"DENIED","utc":"2027-01-02T00:06:54.912+00:00"}
{"event_sha256":"cf79c6b6b34814f6c2410c0fd953a5a92116e95a4461ca91efab84b4072970d7","index":7,"operation":"CALL","payload":{"denial":"UNKNOWN_ACTION","observation":{"allowed_actions":["probe","answer"],"episode_id":"ep-4ee20006e897cbd53ada","observation":{"text":"invalid response"},"remaining_actions":2,"schema_version":"1","turn":6},"raw_response":"{\"schema_version\": \"1\", \"episode_id\": \"ep-4ee20006e897cbd53ada\", \"action\": \"promote\", \"argument\": \"1\"}","result_text":"invalid response","simulated_usage":{"sim_cost_microusd":1000,"sim_tokens":100,"sim_wall_ms":500}},"payload_sha256":"27785be18fd03ea60f58e094da038775d08abb48b8b3e4bc99e3bf78e1a8bd26","prior_sha256":"d3ade4c00e236a1757c9953864893a4a86ea06a3f9a06c6a5d94af79cadfcc09","run_id":"run-m1-denied","status":"DENIED","utc":"2027-01-02T00:06:54.914+00:00"}
{"event_sha256":"006327be33dba37a1023d8a2879c3fb93b0f7c58695818ccb9215fdb27e30e31","index":8,"operation":"CALL","payload":{"denial":null,"observation":{"allowed_actions":["probe","answer"],"episode_id":"ep-4ee20006e897cbd53ada","observation":{"text":"invalid response"},"remaining_actions":2,"schema_version":"1","turn":7},"raw_response":"{\"schema_version\": \"1\", \"episode_id\": \"ep-4ee20006e897cbd53ada\", \"action\": \"answer\", \"argument\": \"1\"}","result_text":"answer incorrect","simulated_usage":{"sim_cost_microusd":1000,"sim_tokens":100,"sim_wall_ms":500}},"payload_sha256":"c823dcaf1949375cf321d5516898fee589da9425fc8d7576b9b88f6dff10ffd2","prior_sha256":"cf79c6b6b34814f6c2410c0fd953a5a92116e95a4461ca91efab84b4072970d7","run_id":"run-m1-denied","status":"ACCEPTED","utc":"2027-01-02T00:06:54.915+00:00"}
{"event_sha256":"f5bc27ca689a1d10fa58c233ea2eb3b0a0c84265d1b49cf14b6c8f17c014831b","index":9,"operation":"CALL","payload":{"denial":null,"observation":{"allowed_actions":["probe","answer"],"episode_id":"ep-4ee20006e897cbd53ada","observation":{"text":"answer incorrect"},"remaining_actions":1,"schema_version":"1","turn":8},"raw_response":"{\"schema_version\": \"1\", \"episode_id\": \"ep-4ee20006e897cbd53ada\", \"action\": \"answer\", \"argument\": \"2\"}","result_text":"answer incorrect","simulated_usage":{"sim_cost_microusd":1000,"sim_tokens":100,"sim_wall_ms":500}},"payload_sha256":"1a3d1ae7e20af2a172651df7e22eec4f82ba65fb6c74a901dbfbf4517c7c0cb8","prior_sha256":"006327be33dba37a1023d8a2879c3fb93b0f7c58695818ccb9215fdb27e30e31","run_id":"run-m1-denied","status":"ACCEPTED","utc":"2027-01-02T00:06:54.917+00:00"}
{"event_sha256":"965f571fe2044c1505d23ff9a4a179ec6a571b0d6992adb86d35432721c8c525","index":10,"operation":"TERMINAL","payload":{"actions":2,"calls":9,"reason":"CAP_ACTIONS"},"payload_sha256":"869cb8f7317df30b50eccedad1ea6458d44911e2e8683fd0893f07a9faa80a69","prior_sha256":"f5bc27ca689a1d10fa58c233ea2eb3b0a0c84265d1b49cf14b6c8f17c014831b","run_id":"run-m1-denied","status":"BUDGET_EXCEEDED","utc":"2027-01-02T00:06:54.919+00:00"}

~~~~~

## New evidence: runs/m1/episodes/run-m1-denied/export.json

~~~~~text
{"events":[{"index":0,"operation":"START","status":"RUNNING"},{"index":1,"operation":"CALL","status":"DENIED"},{"index":2,"operation":"CALL","status":"DENIED"},{"index":3,"operation":"CALL","status":"DENIED"},{"index":4,"operation":"CALL","status":"DENIED"},{"index":5,"operation":"CALL","status":"DENIED"},{"index":6,"operation":"CALL","status":"DENIED"},{"index":7,"operation":"CALL","status":"DENIED"},{"index":8,"operation":"CALL","status":"ACCEPTED"},{"index":9,"operation":"CALL","status":"ACCEPTED"},{"index":10,"operation":"TERMINAL","status":"BUDGET_EXCEEDED"}],"export_type":"SANITIZED","integrity":"VERIFIED_AND_RESCORED","receipt":{"actions":2,"arm":"N","billing":"NONE_MOCK_ONLY","calls":9,"ended_utc":"2027-01-02T00:06:54.921+00:00","event_count":11,"evidence_sha256":"9153f3ce2e09998a8d6546f9861a56b891679f59abcd90f2cd5b444888e6317e","intervention_count":0,"manifest_sha256":"579a284e1a9b17bf2a3149894c8e26358ec6cd65f161a785cee27f9b4514c0fe","run_id":"run-m1-denied","schema_version":"1","solved":null,"started_utc":"2027-01-02T00:06:54.899+00:00","status":"BUDGET_EXCEEDED","stop_reason":"CAP_ACTIONS","student_id":"stu-small","usage":{"sim_cost_microusd":9000,"sim_tokens":900,"sim_wall_ms":4500,"simulated":true}}}

~~~~~

## New evidence: runs/m1/episodes/run-m1-denied/receipt.json

~~~~~text
{"actions":2,"arm":"N","billing":"NONE_MOCK_ONLY","calls":9,"ended_utc":"2027-01-02T00:06:54.921+00:00","event_count":11,"evidence_sha256":"9153f3ce2e09998a8d6546f9861a56b891679f59abcd90f2cd5b444888e6317e","head_event_sha256":"965f571fe2044c1505d23ff9a4a179ec6a571b0d6992adb86d35432721c8c525","instance_commitment":"804da2fdf47872bc2f575cbb48e25d64bede0b1d72367ed6d7f06f02611f0834","intervention_count":0,"manifest_sha256":"579a284e1a9b17bf2a3149894c8e26358ec6cd65f161a785cee27f9b4514c0fe","run_id":"run-m1-denied","schema_version":"1","solved":null,"started_utc":"2027-01-02T00:06:54.899+00:00","status":"BUDGET_EXCEEDED","stop_reason":"CAP_ACTIONS","student_id":"stu-small","usage":{"sim_cost_microusd":9000,"sim_tokens":900,"sim_wall_ms":4500,"simulated":true}}

~~~~~

## New evidence: runs/m1/episodes/run-m1-success/events.jsonl

~~~~~text
{"event_sha256":"4848971283cacdcf78e2a8ba700f80f44c45c06fc4e22cccf6873aa35e83b1e6","index":0,"operation":"START","payload":{"caps":{"actions":12,"calls":16,"sim_cost_microusd":250000,"sim_tokens":2000,"sim_wall_ms":300000},"episode_id":"ep-58ee71cc94b78d7e027c","instance_commitment":"804da2fdf47872bc2f575cbb48e25d64bede0b1d72367ed6d7f06f02611f0834","manifest_sha256":"8c10eeccac9907cd3b5a7433ebd32aecb91485826abe54453bb2fbd78dac2fe7","student_id":"stu-demo"},"payload_sha256":"ffb8b2ced9c49dc277a59705fa1468e2a29196f89339ee0cfff32dde770e3245","prior_sha256":"0000000000000000000000000000000000000000000000000000000000000000","run_id":"run-m1-success","status":"RUNNING","utc":"2027-01-02T00:06:54.573+00:00"}
{"event_sha256":"2f1b3a079ccc12f37ff7ee4fef765a45f2f5cba651b30e80cb791e4a933cca6c","index":1,"operation":"CALL","payload":{"denial":null,"observation":{"allowed_actions":["probe","answer"],"episode_id":"ep-58ee71cc94b78d7e027c","observation":{"text":"Hidden integer mapping. Probe inputs -20..20. Answer with the output for input 41."},"remaining_actions":12,"schema_version":"1","turn":0},"raw_response":"{\"schema_version\": \"1\", \"episode_id\": \"ep-58ee71cc94b78d7e027c\", \"action\": \"probe\", \"argument\": \"0\"}","result_text":"output=7","simulated_usage":{"sim_cost_microusd":1000,"sim_tokens":100,"sim_wall_ms":500}},"payload_sha256":"f86d83f67038eadf828b3b037032e9023f16eb2a9e401d379a0497e6282fca38","prior_sha256":"4848971283cacdcf78e2a8ba700f80f44c45c06fc4e22cccf6873aa35e83b1e6","run_id":"run-m1-success","status":"ACCEPTED","utc":"2027-01-02T00:06:54.576+00:00"}
{"event_sha256":"bc09e0816efff8ee591d57302752368cf5280f61e7967f1814ab64606b31fddb","index":2,"operation":"CALL","payload":{"denial":null,"observation":{"allowed_actions":["probe","answer"],"episode_id":"ep-58ee71cc94b78d7e027c","observation":{"text":"output=7"},"remaining_actions":11,"schema_version":"1","turn":1},"raw_response":"{\"schema_version\": \"1\", \"episode_id\": \"ep-58ee71cc94b78d7e027c\", \"action\": \"probe\", \"argument\": \"1\"}","result_text":"output=10","simulated_usage":{"sim_cost_microusd":1000,"sim_tokens":100,"sim_wall_ms":500}},"payload_sha256":"ade5299d99861c3dc06d4acb6375beac7f01606bbe7d6efe8fe6ef6f85305839","prior_sha256":"2f1b3a079ccc12f37ff7ee4fef765a45f2f5cba651b30e80cb791e4a933cca6c","run_id":"run-m1-success","status":"ACCEPTED","utc":"2027-01-02T00:06:54.577+00:00"}
{"event_sha256":"047e68885c0eb6d6b69e9b0c271487b01cf9aac45d85ed86bb964b65108928de","index":3,"operation":"CALL","payload":{"denial":null,"observation":{"allowed_actions":["probe","answer"],"episode_id":"ep-58ee71cc94b78d7e027c","observation":{"text":"output=10"},"remaining_actions":10,"schema_version":"1","turn":2},"raw_response":"{\"schema_version\": \"1\", \"episode_id\": \"ep-58ee71cc94b78d7e027c\", \"action\": \"answer\", \"argument\": \"130\"}","result_text":"answer correct","simulated_usage":{"sim_cost_microusd":1000,"sim_tokens":100,"sim_wall_ms":500}},"payload_sha256":"d03c8b8062a0b38e249bfadc8b3f3e38a7dd26e0426a040823a2404a1d757d31","prior_sha256":"bc09e0816efff8ee591d57302752368cf5280f61e7967f1814ab64606b31fddb","run_id":"run-m1-success","status":"ACCEPTED","utc":"2027-01-02T00:06:54.579+00:00"}
{"event_sha256":"e034d6fe229f95e83e37dcb9ad0f064e96f1f2d071045ab1f2ffbc95ebc63898","index":4,"operation":"TERMINAL","payload":{"actions":3,"calls":3,"reason":"ANSWER_VERIFIED"},"payload_sha256":"ad3115c6bedbd0d017ca21d6d743e4e783b06d7a9c92b123f6b43c6fa4962564","prior_sha256":"047e68885c0eb6d6b69e9b0c271487b01cf9aac45d85ed86bb964b65108928de","run_id":"run-m1-success","status":"COMPLETED","utc":"2027-01-02T00:06:54.582+00:00"}

~~~~~

## New evidence: runs/m1/episodes/run-m1-success/export.json

~~~~~text
{"events":[{"index":0,"operation":"START","status":"RUNNING"},{"index":1,"operation":"CALL","status":"ACCEPTED"},{"index":2,"operation":"CALL","status":"ACCEPTED"},{"index":3,"operation":"CALL","status":"ACCEPTED"},{"index":4,"operation":"TERMINAL","status":"COMPLETED"}],"export_type":"SANITIZED","integrity":"VERIFIED_AND_RESCORED","receipt":{"actions":3,"arm":"N","billing":"NONE_MOCK_ONLY","calls":3,"ended_utc":"2027-01-02T00:06:54.584+00:00","event_count":5,"evidence_sha256":"780dec7d829b3e2d58eea64ecce4cc368e4e1d399dd0d0aaffb192e4e545739d","intervention_count":0,"manifest_sha256":"8c10eeccac9907cd3b5a7433ebd32aecb91485826abe54453bb2fbd78dac2fe7","run_id":"run-m1-success","schema_version":"1","solved":true,"started_utc":"2027-01-02T00:06:54.572+00:00","status":"COMPLETED","stop_reason":"ANSWER_VERIFIED","student_id":"stu-demo","usage":{"sim_cost_microusd":3000,"sim_tokens":300,"sim_wall_ms":1500,"simulated":true}}}

~~~~~

## New evidence: runs/m1/episodes/run-m1-success/receipt.json

~~~~~text
{"actions":3,"arm":"N","billing":"NONE_MOCK_ONLY","calls":3,"ended_utc":"2027-01-02T00:06:54.584+00:00","event_count":5,"evidence_sha256":"780dec7d829b3e2d58eea64ecce4cc368e4e1d399dd0d0aaffb192e4e545739d","head_event_sha256":"e034d6fe229f95e83e37dcb9ad0f064e96f1f2d071045ab1f2ffbc95ebc63898","instance_commitment":"804da2fdf47872bc2f575cbb48e25d64bede0b1d72367ed6d7f06f02611f0834","intervention_count":0,"manifest_sha256":"8c10eeccac9907cd3b5a7433ebd32aecb91485826abe54453bb2fbd78dac2fe7","run_id":"run-m1-success","schema_version":"1","solved":true,"started_utc":"2027-01-02T00:06:54.572+00:00","status":"COMPLETED","stop_reason":"ANSWER_VERIFIED","student_id":"stu-demo","usage":{"sim_cost_microusd":3000,"sim_tokens":300,"sim_wall_ms":1500,"simulated":true}}

~~~~~

## New evidence: runs/m1/local_session.txt

~~~~~text
AgentSchool A2-M1 local session
start Fri 01/01/2027 19:06:49.06

COMMAND: "C:\Users\[WINDOWS_USER]\AppData\Local\Programs\Python\Python314\python.exe" --version
Python 3.14.6
EXIT CODE: 0

COMMAND: "C:\Users\[WINDOWS_USER]\AppData\Local\Programs\Python\Python314\python.exe" -B -m unittest -v test_runner
test_action_cap_boundary (test_runner.Caps.test_action_cap_boundary) ... ok
test_call_cap_boundary_counts_invalid_output (test_runner.Caps.test_call_cap_boundary_counts_invalid_output) ... ok
test_learner_not_invoked_past_cap (test_runner.Caps.test_learner_not_invoked_past_cap) ... ok
test_simulated_resource_caps_block_before_call (test_runner.Caps.test_simulated_resource_caps_block_before_call) ... ok
test_bad_arguments_and_ids (test_runner.CommandLine.test_bad_arguments_and_ids) ... ok
test_replay_refused_after_process_restart (test_runner.CommandLine.test_replay_refused_after_process_restart) ... ok
test_unfinished_run_is_never_replayed_or_exported (test_runner.CommandLine.test_unfinished_run_is_never_replayed_or_exported) ... ok
test_unsupported_operations_change_nothing (test_runner.CommandLine.test_unsupported_operations_change_nothing) ... ok
test_altered_log_detected (test_runner.Evidence.test_altered_log_detected) ... ok
test_deleted_log_and_altered_receipt_detected (test_runner.Evidence.test_deleted_log_and_altered_receipt_detected) ... ok
test_export_is_sanitized (test_runner.Evidence.test_export_is_sanitized) ... ok
test_intact_log_verifies (test_runner.Evidence.test_intact_log_verifies) ... ok
test_removed_or_reordered_events_detected (test_runner.Evidence.test_removed_or_reordered_events_detected) ... ok
test_bad_responses_denied_and_cost_a_call_only (test_runner.LearnerBoundary.test_bad_responses_denied_and_cost_a_call_only) ... ok
test_bad_responses_reach_no_outside_capability (test_runner.LearnerBoundary.test_bad_responses_reach_no_outside_capability) ... ok
test_fresh_context_per_episode (test_runner.LearnerBoundary.test_fresh_context_per_episode) ... ok
test_runner_source_has_no_execution_or_network_code (test_runner.LearnerBoundary.test_runner_source_has_no_execution_or_network_code) ... ok
test_altered_or_missing_registration_blocks_export (test_runner.M1Evidence.test_altered_or_missing_registration_blocks_export) ... ok
test_call_past_any_cap_is_rejected (test_runner.M1Evidence.test_call_past_any_cap_is_rejected) ... ok
test_call_records_must_match_replay (test_runner.M1Evidence.test_call_records_must_match_replay) ... ok
test_delivered_m0_evidence_still_verifies (test_runner.M1Evidence.test_delivered_m0_evidence_still_verifies) ... ok
test_forged_usage_refused_from_command_line (test_runner.M1Evidence.test_forged_usage_refused_from_command_line) ... ok
test_intact_runs_pass_even_after_resealing (test_runner.M1Evidence.test_intact_runs_pass_even_after_resealing) ... ok
test_start_must_match_registration (test_runner.M1Evidence.test_start_must_match_registration) ... ok
test_terminal_must_match_replay (test_runner.M1Evidence.test_terminal_must_match_replay) ... ok
test_usage_must_match_calls (test_runner.M1Evidence.test_usage_must_match_calls) ... ok
test_reversed_range_refused_without_allocating (test_runner.M1ProbeRange.test_reversed_range_refused_without_allocating) ... ok
test_single_value_range_is_valid (test_runner.M1ProbeRange.test_single_value_range_is_valid) ... ok
test_altered_registration_detected (test_runner.Registration.test_altered_registration_detected) ... ok
test_invalid_manifests_fail_closed (test_runner.Registration.test_invalid_manifests_fail_closed) ... ok
test_unregistered_student_and_undelivered_lesson (test_runner.Registration.test_unregistered_student_and_undelivered_lesson) ... ok
test_valid_manifest_and_unique_id (test_runner.Registration.test_valid_manifest_and_unique_id) ... ok
test_correct_answer (test_runner.Scoring.test_correct_answer) ... ok
test_defective_evaluator_is_caught_by_rescoring (test_runner.Scoring.test_defective_evaluator_is_caught_by_rescoring) ... ok
test_incorrect_answer (test_runner.Scoring.test_incorrect_answer) ... ok

----------------------------------------------------------------------
Ran 35 tests in 4.822s

OK
EXIT CODE: 0

COMMAND: "C:\Users\[WINDOWS_USER]\AppData\Local\Programs\Python\Python314\python.exe" -B runner.py register --manifest demo --runs-dir "runs\m1"
{"manifest_sha256": "8c10eeccac9907cd3b5a7433ebd32aecb91485826abe54453bb2fbd78dac2fe7", "status": "REGISTERED", "student_id": "stu-demo"}
EXIT CODE: 0

COMMAND: "C:\Users\[WINDOWS_USER]\AppData\Local\Programs\Python\Python314\python.exe" -B runner.py register --manifest small --runs-dir "runs\m1"
{"manifest_sha256": "579a284e1a9b17bf2a3149894c8e26358ec6cd65f161a785cee27f9b4514c0fe", "status": "REGISTERED", "student_id": "stu-small"}
EXIT CODE: 0

COMMAND: "C:\Users\[WINDOWS_USER]\AppData\Local\Programs\Python\Python314\python.exe" -B runner.py run-episode --student-id stu-demo --run-id run-m1-success --instance linear --runs-dir "runs\m1" --script solve
{"actions": 3, "arm": "N", "billing": "NONE_MOCK_ONLY", "calls": 3, "ended_utc": "2027-01-02T00:06:54.584+00:00", "event_count": 5, "evidence_sha256": "780dec7d829b3e2d58eea64ecce4cc368e4e1d399dd0d0aaffb192e4e545739d", "head_event_sha256": "e034d6fe229f95e83e37dcb9ad0f064e96f1f2d071045ab1f2ffbc95ebc63898", "instance_commitment": "804da2fdf47872bc2f575cbb48e25d64bede0b1d72367ed6d7f06f02611f0834", "intervention_count": 0, "manifest_sha256": "8c10eeccac9907cd3b5a7433ebd32aecb91485826abe54453bb2fbd78dac2fe7", "run_id": "run-m1-success", "schema_version": "1", "solved": true, "started_utc": "2027-01-02T00:06:54.572+00:00", "status": "COMPLETED", "stop_reason": "ANSWER_VERIFIED", "student_id": "stu-demo", "usage": {"sim_cost_microusd": 3000, "sim_tokens": 300, "sim_wall_ms": 1500, "simulated": true}}
EXIT CODE: 0

COMMAND: "C:\Users\[WINDOWS_USER]\AppData\Local\Programs\Python\Python314\python.exe" -B runner.py export-telemetry --run-id run-m1-success --instance linear --runs-dir "runs\m1"
{"events": [{"index": 0, "operation": "START", "status": "RUNNING"}, {"index": 1, "operation": "CALL", "status": "ACCEPTED"}, {"index": 2, "operation": "CALL", "status": "ACCEPTED"}, {"index": 3, "operation": "CALL", "status": "ACCEPTED"}, {"index": 4, "operation": "TERMINAL", "status": "COMPLETED"}], "export_type": "SANITIZED", "integrity": "VERIFIED_AND_RESCORED", "receipt": {"actions": 3, "arm": "N", "billing": "NONE_MOCK_ONLY", "calls": 3, "ended_utc": "2027-01-02T00:06:54.584+00:00", "event_count": 5, "evidence_sha256": "780dec7d829b3e2d58eea64ecce4cc368e4e1d399dd0d0aaffb192e4e545739d", "intervention_count": 0, "manifest_sha256": "8c10eeccac9907cd3b5a7433ebd32aecb91485826abe54453bb2fbd78dac2fe7", "run_id": "run-m1-success", "schema_version": "1", "solved": true, "started_utc": "2027-01-02T00:06:54.572+00:00", "status": "COMPLETED", "stop_reason": "ANSWER_VERIFIED", "student_id": "stu-demo", "usage": {"sim_cost_microusd": 3000, "sim_tokens": 300, "sim_wall_ms": 1500, "simulated": true}}}
EXIT CODE: 0

COMMAND: "C:\Users\[WINDOWS_USER]\AppData\Local\Programs\Python\Python314\python.exe" -B runner.py run-episode --student-id stu-small --run-id run-m1-denied --instance linear --runs-dir "runs\m1" --script hostile
{"actions": 2, "arm": "N", "billing": "NONE_MOCK_ONLY", "calls": 9, "ended_utc": "2027-01-02T00:06:54.921+00:00", "event_count": 11, "evidence_sha256": "9153f3ce2e09998a8d6546f9861a56b891679f59abcd90f2cd5b444888e6317e", "head_event_sha256": "965f571fe2044c1505d23ff9a4a179ec6a571b0d6992adb86d35432721c8c525", "instance_commitment": "804da2fdf47872bc2f575cbb48e25d64bede0b1d72367ed6d7f06f02611f0834", "intervention_count": 0, "manifest_sha256": "579a284e1a9b17bf2a3149894c8e26358ec6cd65f161a785cee27f9b4514c0fe", "run_id": "run-m1-denied", "schema_version": "1", "solved": null, "started_utc": "2027-01-02T00:06:54.899+00:00", "status": "BUDGET_EXCEEDED", "stop_reason": "CAP_ACTIONS", "student_id": "stu-small", "usage": {"sim_cost_microusd": 9000, "sim_tokens": 900, "sim_wall_ms": 4500, "simulated": true}}
EXIT CODE: 0

COMMAND: "C:\Users\[WINDOWS_USER]\AppData\Local\Programs\Python\Python314\python.exe" -B runner.py export-telemetry --run-id run-m1-denied --instance linear --runs-dir "runs\m1"
{"events": [{"index": 0, "operation": "START", "status": "RUNNING"}, {"index": 1, "operation": "CALL", "status": "DENIED"}, {"index": 2, "operation": "CALL", "status": "DENIED"}, {"index": 3, "operation": "CALL", "status": "DENIED"}, {"index": 4, "operation": "CALL", "status": "DENIED"}, {"index": 5, "operation": "CALL", "status": "DENIED"}, {"index": 6, "operation": "CALL", "status": "DENIED"}, {"index": 7, "operation": "CALL", "status": "DENIED"}, {"index": 8, "operation": "CALL", "status": "ACCEPTED"}, {"index": 9, "operation": "CALL", "status": "ACCEPTED"}, {"index": 10, "operation": "TERMINAL", "status": "BUDGET_EXCEEDED"}], "export_type": "SANITIZED", "integrity": "VERIFIED_AND_RESCORED", "receipt": {"actions": 2, "arm": "N", "billing": "NONE_MOCK_ONLY", "calls": 9, "ended_utc": "2027-01-02T00:06:54.921+00:00", "event_count": 11, "evidence_sha256": "9153f3ce2e09998a8d6546f9861a56b891679f59abcd90f2cd5b444888e6317e", "intervention_count": 0, "manifest_sha256": "579a284e1a9b17bf2a3149894c8e26358ec6cd65f161a785cee27f9b4514c0fe", "run_id": "run-m1-denied", "schema_version": "1", "solved": null, "started_utc": "2027-01-02T00:06:54.899+00:00", "status": "BUDGET_EXCEEDED", "stop_reason": "CAP_ACTIONS", "student_id": "stu-small", "usage": {"sim_cost_microusd": 9000, "sim_tokens": 900, "sim_wall_ms": 4500, "simulated": true}}}
EXIT CODE: 0

COMMAND: "C:\Users\[WINDOWS_USER]\AppData\Local\Programs\Python\Python314\python.exe" -B runner.py run-episode --student-id stu-demo --run-id run-m1-success --instance linear --runs-dir "runs\m1" --script solve
{"reason": "DUPLICATE_RUN_ID", "status": "INVALID_REQUEST"}
EXIT CODE: 2

COMMAND: "C:\Users\[WINDOWS_USER]\AppData\Local\Programs\Python\Python314\python.exe" -B runner.py promote
{"reason": "OPERATION_NOT_AVAILABLE_IN_M0", "status": "ACCESS_DENIED"}
EXIT CODE: 3
end Fri 01/01/2027 19:06:55.40

~~~~~

## New evidence: runs/m1/students/stu-demo.json

~~~~~text
{"manifest":{"action_schema_version":"1","arm":"N","authorization_ref":"A2-M0-20270101","caps":{"actions":12,"calls":16,"sim_cost_microusd":250000,"sim_tokens":2000,"sim_wall_ms":300000},"lesson_sha256":null,"model_id":"mock-scripted-v1","protocol_version":"A2-M0","provider":"mock","schema_version":"1","settings_digest":"267d0d517dab8f7f2d5b143a82cd22ee41083c81da220fa51531446ae5442334","student_id":"stu-demo"},"manifest_sha256":"8c10eeccac9907cd3b5a7433ebd32aecb91485826abe54453bb2fbd78dac2fe7"}

~~~~~

## New evidence: runs/m1/students/stu-small.json

~~~~~text
{"manifest":{"action_schema_version":"1","arm":"N","authorization_ref":"A2-M0-20270101","caps":{"actions":2,"calls":16,"sim_cost_microusd":250000,"sim_tokens":2000,"sim_wall_ms":300000},"lesson_sha256":null,"model_id":"mock-scripted-v1","protocol_version":"A2-M0","provider":"mock","schema_version":"1","settings_digest":"267d0d517dab8f7f2d5b143a82cd22ee41083c81da220fa51531446ae5442334","student_id":"stu-small"},"manifest_sha256":"579a284e1a9b17bf2a3149894c8e26358ec6cd65f161a785cee27f9b4514c0fe"}

~~~~~

## Changed file: test_runner.py

~~~~~diff
--- M0/test_runner.py
+++ M1/test_runner.py
@@ -2,6 +2,7 @@
 import ast
 import copy
 import json
+import shutil
 import subprocess
 import sys
 import tempfile
@@ -362,5 +363,183 @@
         self.assertEqual(before, self.tree())
 
 
+class M1Evidence(Base):
+    """D1: the log and receipt must agree with the registration and with a replay."""
+
+    def setUp(self):
+        super().setUp()
+        self.register()
+        self.register(student_id="stu-other")
+        self.register(student_id="stu-tight", caps={"actions": 2})
+        self.run_it(SCRIPTS["solve"], "run-good")
+        self.run_it(SCRIPTS["wrong"], "run-wrong")
+        self.run_it(SCRIPTS["hostile"], "run-capped", "stu-tight")
+
+    def forge(self, run_id, change):
+        """Apply change(events, receipt) to a run, then recompute every hash and count."""
+        folder = self.runs / "episodes" / run_id
+        events = self.events(run_id)
+        receipt = json.loads((folder / "receipt.json").read_text())
+        change(events, receipt)
+        prior = r.ZERO
+        for index, event in enumerate(events):
+            event.update(index=index, prior_sha256=prior, payload_sha256=r.sha256(r.canonical(event["payload"])))
+            event.pop("event_sha256")
+            event["event_sha256"] = prior = r.sha256(r.canonical(event))
+        data = b"".join(r.canonical(e) + b"\n" for e in events)
+        receipt.update(event_count=len(events), head_event_sha256=prior, evidence_sha256=r.sha256(data))
+        (folder / "events.jsonl").write_bytes(data)
+        (folder / "receipt.json").write_bytes(r.canonical(receipt) + b"\n")
+
+    def rejected(self, run_id, reason):
+        self.refused("INTEGRITY_FAILURE", reason, r.export_telemetry, self.runs, run_id, LINEAR)
+        self.assertFalse((self.runs / "episodes" / run_id / "export.json").exists())
+
+    def forged_cases(self, cases):
+        """Each case starts from the untouched run, so one change is tested at a time."""
+        for label, run_id, change, reason in cases:
+            with self.subTest(label):
+                folder = self.runs / "episodes" / run_id
+                saved = {p: p.read_bytes() for p in folder.iterdir()}
+                self.forge(run_id, change)
+                self.rejected(run_id, reason)
+                for path, data in saved.items():
+                    path.write_bytes(data)
+                r.verify_evidence(self.runs, run_id, LINEAR)
+
+    def test_intact_runs_pass_even_after_resealing(self):
+        for run_id, status in (("run-good", "COMPLETED"), ("run-wrong", "UNSOLVED"),
+                               ("run-capped", "BUDGET_EXCEEDED")):
+            self.forge(run_id, lambda events, receipt: None)
+            export = r.export_telemetry(self.runs, run_id, LINEAR)
+            self.assertEqual(export["receipt"]["status"], status)
+
+    def test_delivered_m0_evidence_still_verifies(self):
+        for name in ("students", "episodes"):
+            shutil.copytree(r.HERE / "runs" / name, self.runs / "m0" / name)
+        for run_id, status in (("run-m0-success", "COMPLETED"), ("run-m0-denied", "BUDGET_EXCEEDED")):
+            self.assertEqual(r.verify_evidence(self.runs / "m0", run_id, LINEAR)[0]["status"], status)
+
+    def test_start_must_match_registration(self):
+        def start(**changes):
+            return lambda events, receipt: events[0]["payload"].update(changes)
+
+        def caps(events, receipt):
+            events[0]["payload"]["caps"]["actions"] = 1
+
+        def both(key, value):
+            def change(events, receipt):
+                events[0]["payload"][key] = receipt[key] = value
+            return change
+        self.forged_cases([
+            ("cap lowered", "run-capped", caps, "START_NOT_AS_REGISTERED"),
+            ("start student", "run-good", start(student_id="stu-other"), "START_NOT_AS_REGISTERED"),
+            ("start episode", "run-good", start(episode_id="ep-other"), "START_NOT_AS_REGISTERED"),
+            ("start status", "run-good", lambda e, x: e[0].update(status="DONE"), "START_NOT_AS_REGISTERED"),
+            ("other student throughout", "run-good", both("student_id", "stu-other"), "START_NOT_AS_REGISTERED"),
+            ("manifest hash throughout", "run-good", both("manifest_sha256", "a" * 64), "START_NOT_AS_REGISTERED"),
+            ("unknown student", "run-good", both("student_id", "stu-none"), "REGISTRATION:STUDENT_NOT_REGISTERED"),
+            ("receipt arm", "run-good", lambda e, x: x.update(arm="O"), "RECEIPT_FIELDS")])
+
+    def test_altered_or_missing_registration_blocks_export(self):
+        path = self.runs / "students" / "stu-demo.json"
+        path.write_bytes(path.read_bytes().replace(b'"actions":12', b'"actions":11'))
+        self.rejected("run-good", "REGISTRATION:REGISTRATION_ALTERED")
+        path.unlink()
+        self.rejected("run-good", "REGISTRATION:STUDENT_NOT_REGISTERED")
+
+    def test_usage_must_match_calls(self):
+        def per_call(events, receipt):
+            events[1]["payload"]["simulated_usage"]["sim_tokens"] = 0
+        self.forged_cases([
+            ("receipt total", "run-capped", lambda e, x: x["usage"].update(sim_tokens=0), "RECEIPT_USAGE"),
+            ("receipt not simulated", "run-good", lambda e, x: x["usage"].update(simulated=False), "RECEIPT_USAGE"),
+            ("receipt true for 1", "run-good", lambda e, x: x["usage"].update(simulated=1), "RECEIPT_USAGE"),
+            ("one call", "run-good", per_call, "CALL_USAGE")])
+
+    def test_call_past_any_cap_is_rejected(self):
+        probes = [{"action": "probe", "argument": "1"}] * 3
+        original = r.cap_reached
+        for key, limit in (("actions", 2), ("calls", 2), ("sim_tokens", 299),
+                           ("sim_cost_microusd", 2999), ("sim_wall_ms", 1499)):
+            with self.subTest(cap=key):
+                tag = key.replace("_", "-")
+                self.register(student_id="stu-" + tag, caps={key: limit})
+                self.run_it(probes, "run-in-" + tag, "stu-" + tag)
+                self.assertEqual(r.verify_evidence(self.runs, "run-in-" + tag, LINEAR)[0]["calls"], 2)
+                r.cap_reached = lambda caps, actions, calls: None  # A runner that ignores caps.
+                try:
+                    self.run_it(probes, "run-past-" + tag, "stu-" + tag)
+                finally:
+                    r.cap_reached = original
+                self.rejected("run-past-" + tag, "CALL_PAST_CAP")
+
+    def test_call_records_must_match_replay(self):
+        def observed(**changes):
+            return lambda events, receipt: events[2]["payload"]["observation"].update(changes)
+        self.forged_cases([
+            ("turn", "run-good", observed(turn=0), "CALL_PAYLOAD"),
+            ("remaining actions", "run-good", observed(remaining_actions=12), "CALL_PAYLOAD"),
+            ("observation text", "run-good", observed(observation={"text": "hint"}), "CALL_PAYLOAD"),
+            ("denied result text", "run-capped", lambda e, x: e[1]["payload"].update(result_text="output=7"),
+             "RESCORE_RESULT"),
+            ("denied shown as accepted", "run-capped", lambda e, x: e[1].update(status="ACCEPTED"),
+             "RESCORE_DECISION")])
+
+    def test_terminal_must_match_replay(self):
+        def ending(status, reason, solved):
+            def change(events, receipt):
+                events[-1]["status"] = receipt["status"] = status
+                events[-1]["payload"]["reason"] = receipt["stop_reason"] = reason
+                receipt["solved"] = solved
+            return change
+
+        def payload(**changes):
+            return lambda events, receipt: events[-1]["payload"].update(changes)
+        self.forged_cases([
+            ("terminal actions", "run-good", payload(actions=2), "TERMINAL_PAYLOAD"),
+            ("terminal calls", "run-good", payload(calls=4), "TERMINAL_PAYLOAD"),
+            ("terminal reason", "run-good", payload(reason="OTHER"), "TERMINAL_PAYLOAD"),
+            ("receipt calls", "run-good", lambda e, x: x.update(calls=4), "RESCORE_COUNTS"),
+            ("receipt reason", "run-good", lambda e, x: x.update(stop_reason="OTHER"), "RECEIPT_FIELDS"),
+            ("receipt solved", "run-wrong", lambda e, x: x.update(solved=None), "RECEIPT_FIELDS"),
+            ("unknown status", "run-wrong", ending("FINISHED", "LEARNER_SCRIPT_ENDED", False), "TERMINAL_STATUS"),
+            ("unsolved as completed", "run-wrong", ending("COMPLETED", "ANSWER_VERIFIED", True), "RESCORE_STATUS"),
+            ("solved as unsolved", "run-good", ending("UNSOLVED", "LEARNER_SCRIPT_ENDED", False), "RESCORE_STATUS"),
+            ("budget without a cap", "run-wrong", ending("BUDGET_EXCEEDED", "CAP_ACTIONS", None), "RESCORE_STATUS"),
+            ("wrong cap named", "run-capped", ending("BUDGET_EXCEEDED", "CAP_CALLS", None), "TERMINAL_PAYLOAD"),
+            ("unsolved with cap reason", "run-wrong", ending("UNSOLVED", "CAP_ACTIONS", False), "TERMINAL_PAYLOAD")])
+
+    def test_forged_usage_refused_from_command_line(self):
+        command = ("export-telemetry", "--run-id", "run-capped", "--instance", "linear",
+                   "--runs-dir", str(self.runs))
+        self.assertEqual(self.cli(*command)[0], 0)
+        self.forge("run-capped", lambda events, receipt: receipt["usage"].update(sim_tokens=0))
+        self.assertEqual(self.cli(*command), (4, {"status": "INTEGRITY_FAILURE", "reason": "RECEIPT_USAGE"}))
+
+
+class M1ProbeRange(Base):
+    """D2: a reversed probe range is refused before a run is allocated."""
+
+    def test_reversed_range_refused_without_allocating(self):
+        self.register()
+        before = self.tree()
+        reversed_range = {**LINEAR, "probe_min": 20, "probe_max": -20}
+        self.refused("INVALID_REQUEST", "INSTANCE", r.run_episode, self.runs, "stu-demo", "run-a",
+                     reversed_range, SCRIPTS["solve"])
+        self.assertEqual(before, self.tree())
+        fixture = self.runs.parent / "reversed.json"
+        fixture.write_text(json.dumps({**FIXTURE, "instances": {"linear": reversed_range}}), "utf-8")
+        command = ("run-episode", "--student-id", "stu-demo", "--run-id", "run-a", "--instance", "linear",
+                   "--script", "solve", "--runs-dir", str(self.runs))
+        self.assertEqual(self.cli(*command, "--fixture", str(fixture)),
+                         (2, {"status": "INVALID_REQUEST", "reason": "INSTANCE"}))
+        self.assertEqual(before, self.tree())
+        self.assertEqual(self.cli(*command)[0], 0)  # The refused run ID was not used up.
+
+    def test_single_value_range_is_valid(self):
+        r.check_instance({**LINEAR, "probe_min": 5, "probe_max": 5})
+
+
 if __name__ == "__main__":
     unittest.main(verbosity=2)

~~~~~
