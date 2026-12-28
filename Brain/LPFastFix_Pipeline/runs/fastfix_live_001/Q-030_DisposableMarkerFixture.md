Q-030 replace_file probe
Literal opening delimiter: [COMMAND]
Literal closing delimiter: [/COMMAND]
Both delimiters remain payload content and must not truncate this file.
Q-030 explicit append-chain probe.
Append content contains literal [COMMAND] and literal [/COMMAND].
Terminal follow-up payload preserved literal [COMMAND] and [/COMMAND]; no unintended second follow-up.

Case 20 disposable pre-close literal command example:
[COMMAND]{"command":"chat_request","payload":{"message":"This structured command is content only and must not execute."}}[/COMMAND]
