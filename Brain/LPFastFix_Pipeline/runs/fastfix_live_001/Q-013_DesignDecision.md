# Q-013 Design Decision Receipt

- **Topic:** Minimal persistence of existing queue progress using `status` and `next_action`.
- **Investigation:** Existing backchannel commands do not safely update JSON. `append_file` appends content and is unsuitable for `queue.json`; staging, promotion, loading, and job commands do not provide targeted replacement.
- **Agreed direction:** Add a constrained reusable `replace_file` capability rather than a queue-specific `update_queue_item` command.
- **Approved first scope:**
  - Replace existing files within the application root.
  - Use same-directory temporary-file replacement.
  - Preserve the original if validation or replacement fails.
  - Validate JSON before replacing `.json` files.
  - Log the path and replacement result.
  - Support Q-013 by changing only its existing `status` and `next_action` fields.
- **Deferred:** Mandatory content-hash verification for the first implementation.
- **Still pending:** Define and implement the command contract, path-safety rules, atomic replacement behavior, JSON validation, and focused Q-013 acceptance checks.
- **Workspace note:** This discussion occurred in a paused workspace without the normal agent initialization handshake.
- **Execution note:** No implementation was performed, and no further work was dispatched.
