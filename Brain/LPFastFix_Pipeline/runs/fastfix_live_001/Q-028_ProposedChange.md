## Q-028 Proposed Change — Not Implemented

### Targeted correction

Adjust `HandleLoadArtifactCommandAsync` so that, on successful artifact retrieval, its response explicitly lists the repository-relative paths of the files attached to the response.

The change should:

- Preserve all existing artifact and path validation checks.
- Preserve unrelated command behavior.
- Keep existing failure/rejection details unchanged.
- Retain existing no-retry wording for failures.
- Derive the success summary only from the attachments actually produced by the current retrieval flow.
- Avoid introducing compatibility handling for unobserved or undocumented legacy payload formats.

A representative success-response adjustment would be conceptually similar to:

> Artifact retrieval succeeded. Attached repository-relative files: `path/to/file1`, `path/to/file2`.

The exact wording should follow the surrounding method’s existing response conventions.

### Affected file/path

- **Source file:** the application source file containing `HandleLoadArtifactCommandAsync`.
- **Exact repository-relative path:** not provided in the current instructions and must be confirmed before implementation.
- **Scope:** only the success-reporting portion of `HandleLoadArtifactCommandAsync`; no unrelated source changes.

### Validation considerations

After implementation, verify that:

1. Successful retrieval names every attached file using repository-relative paths.
2. The listed paths match the actual attachment paths.
3. Existing path checks and rejection behavior remain unchanged.
4. Failure responses retain their current rejection details.
5. Failure responses retain their existing no-retry wording.
6. Empty, partial, or multi-file retrieval behavior follows the method’s current semantics without adding new payload interpretation.
7. No backward-compatibility machinery is added for unobserved legacy payload forms.
8. Existing tests and focused Q-028 validation continue to pass without completing or expanding Q-028.

### Explicit limitation

This proposal does not support, infer, or normalize unobserved legacy payload forms. If such a payload is encountered, the existing validation and rejection behavior remains authoritative.

### Cross-lane fallout

Repository-wide file-access security is recorded as cross-lane fallout for **HurleyRaptorAISDLC**. It is outside the scope of Q-028 and should not be addressed by this correction.
