# App map

## Launch

- Start: `[command]`, then open [URL]
- Needs: [env vars, seed command, services such as a database]
- Check it's the right app: [how to confirm the running server is this branch's: its folder, its port, and the command that shows its migrations are current]
- Second copy: [how to run another worktree's copy at the same time: what sets each port, how to give it its own database and test database, and what stays shared. If it can't be done, say so and why]
- Test user: [the env var that holds the login, or how to create one; never the login itself]. Read it inside the script that drives the app, so the value never shows in a command or its output.

## Drive

[How an agent operates the app: the e2e harness command, a browser tool, HTTP calls or the CLI.]

## Features

### [Screen, route or command]

- **Where:** `[URL path or command]`, code in `[path]`
- **Main actions:** [what a user does here]
- **Proof it works:** [what to check after driving it: what shows on screen, a stored value, the command's output]
