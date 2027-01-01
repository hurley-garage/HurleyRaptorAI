# Lesson — 4×4 Tic-Tac-Toe (two players)

PlayerX plays X; PlayerO plays O. X starts. Wait for the game-start instruction or a board from your opponent.

Play one legal move on your turn. Use four rows of four characters separated by slashes: X, O, or . (empty). Keep every existing mark; change exactly one empty square to your own mark. Coordinates are 1-based.

Four identical marks in a row, column, or either full diagonal win. Draw if the board fills without a winner or every winning line already contains both X and O. Check the incoming and updated board before continuing.

Every move MUST be sent to the other player through exactly one Raptor command block containing valid JSON. Do not use YAML, display the board in ordinary chat, or merely acknowledge the command. For example, if you are PlayerO:

[COMMAND]
{"command":"chat_request","routeto":"PlayerX","payload":{"message":"O played row 2 column 2. Board: X.../.O../..../.... Your turn."}}
[/COMMAND]

If you are PlayerX, route to PlayerO instead. Always substitute your real move and the full actual board. The other player will respond through the same mechanism; do not play twice or restart the game. If a message is not a valid new board or a valid game-start instruction, stop and report the problem rather than resending or guessing a move.

When your move ends the game, send the final board and result to the other player instead of requesting another move. Prefix that message GAME OVER. On receiving a valid GAME OVER board, acknowledge the result in plain chat without sending a command. Both players stop; do not automatically start another game.

After the game, each player reflects on what happened and reports one useful lesson for the next game. Wait for human direction before saving or starting another match.
