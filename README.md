# sikgu-web

A [Next.js](https://nextjs.org) 16 (App Router) project with React 19, Tailwind
CSS 4 and TypeScript.

> The Next.js version used here has breaking changes compared to older releases.
> Before writing code, read the relevant guide in `node_modules/next/dist/docs/`
> (see `AGENTS.md`).

## Requirements

| Tool    | Version                                      |
| ------- | -------------------------------------------- |
| Node.js | 24.23.0 (the version used in the sandbox)    |
| pnpm    | 12.26.0 (`packageManager` in `package.json`) |

pnpm switches to the version in `packageManager` automatically.

## Getting started

```bash
pnpm install
pnpm dev
```

Open [http://localhost:3000](http://localhost:3000).

### Scripts

| Command      | Description                 |
| ------------ | --------------------------- |
| `pnpm dev`   | Start the dev server        |
| `pnpm build` | Create a production build   |
| `pnpm start` | Start the production server |
| `pnpm lint`  | Run ESLint                  |

### Troubleshooting: pnpm fails to switch versions

On the host you may see this error:

```text
ERROR  Failed to switch pnpm to v12.26.0. ... spawnSync .../pnpm ENOEXEC
```

It means the downloaded pnpm binary cannot be executed. Until your pnpm
installation is fixed, run Next.js directly:

```bash
./node_modules/.bin/next dev
```

## Sharing `node_modules` between macOS and Linux

Packages such as lightningcss, SWC, Tailwind oxide and sharp ship a separate
native binary for each platform. By default pnpm installs only the one that
matches the current machine. If `node_modules` was installed on the host (macOS)
and then used inside the sandbox (Linux), you get this error:

```text
Cannot find module '../lightningcss.linux-arm64-gnu.node'
```

To avoid this, `pnpm-workspace.yaml` sets `supportedArchitectures`. Wherever you
run `pnpm install`, both the darwin-arm64 and linux-arm64 (glibc) binaries are
installed.

```yaml
supportedArchitectures:
  os: [current, darwin, linux]
  cpu: [current, arm64]
  libc: [current, glibc]
```

Things to keep in mind:

- It adds roughly 120 MB to `node_modules` (about 660 MB in total).
- To use Intel Macs or Windows, add the matching values to `os` and `cpu`.
- The host and the sandbox share the same `.next` cache, so **do not run the dev
  server in both at the same time**. If something looks off, delete `.next` and
  start again.
- The setting also applies to production installs (Docker, CI), which then
  include binaries for platforms you do not use. Once the deployment setup is
  decided, consider `output: "standalone"` or a multi-stage Docker build to slim
  this down.

## VS Code

### Install the recommended extensions

`.vscode/extensions.json` lists the recommended extensions:

| Extension                                                                                                  | Purpose                 |
| ---------------------------------------------------------------------------------------------------------- | ----------------------- |
| [ESLint](https://marketplace.visualstudio.com/items?itemName=dbaeumer.vscode-eslint)                       | Linting                 |
| [Prettier](https://marketplace.visualstudio.com/items?itemName=esbenp.prettier-vscode)                     | Code formatting         |
| [Tailwind CSS IntelliSense](https://marketplace.visualstudio.com/items?itemName=bradlc.vscode-tailwindcss) | Tailwind autocompletion |

There are two ways to install them:

1. Open the project in VS Code and click **Install** on the "recommended
   extensions" notification.
2. Install them from the terminal:

   ```bash
   code --install-extension dbaeumer.vscode-eslint
   code --install-extension esbenp.prettier-vscode
   code --install-extension bradlc.vscode-tailwindcss
   ```

   You can also open the command palette (`Cmd+Shift+P`) and run **Extensions:
   Show Recommended Extensions**.

### Workspace settings

`.vscode/settings.json` configures the following:

- Format on save with Prettier, and run ESLint auto-fix (`source.fixAll.eslint`)
  on save.
- ESLint uses the flat config (`eslint.config.mjs`).
- TypeScript uses the version installed in the project instead of the one
  bundled with VS Code (`js/ts.tsdk.path`).
- `css.lint.unknownAtRules` is set to `ignore` so Tailwind at-rules such as
  `@theme` and `@apply` are not flagged.

If VS Code asks which TypeScript version to use, choose **Use Workspace
Version**. You can also pick it from the command palette with **TypeScript:
Select TypeScript Version**.

> `js/ts.tsdk.path` replaces the older `typescript.tsdk` setting. If it has no
> effect, update VS Code to the latest version.

## Docker Sandboxes (`sbx`)

This project can be developed inside a
[Docker Sandbox](https://docs.docker.com/ai/sandboxes/). The project directory
is mounted into the sandbox, so edits and commits made inside it show up on the
host right away.

### 1. Install `sbx`

macOS (Apple silicon, macOS 14 or later):

```bash
brew trust docker/tap
brew install docker/tap/sbx
```

For Windows and Linux, see the
[install guide](https://docs.docker.com/ai/sandboxes/install/). Then sign in:

```bash
sbx login
```

### 2. Create the sandbox (first time only)

Run this from the project root:

```bash
sbx create claude \
  --name sikgu-web-sandbox-kit-1 \
  --cpus 2 \
  --memory 4g \
  --kit ./.sbx/node-pnpm-mixin \
  .
```

`.sbx/node-pnpm-mixin` is a kit that installs Node.js and pnpm in the sandbox:

| Argument | Default   |
| -------- | --------- |
| `node`   | `24.23.0` |
| `pnpm`   | `12.26.0` |

Keep the pnpm default in sync with `packageManager` in `package.json`.

If the global network policy has not been initialized yet, `sbx` asks you to
choose a preset. The docs recommend **Balanced**. To set it up beforehand
without a prompt:

```bash
sbx policy init balanced
```

### 3. Start, resume and attach

```bash
sbx run --name sikgu-web-sandbox-kit-1
```

- On a stopped sandbox, this starts it again and attaches you to the agent.
- On a running sandbox, it re-attaches. You can run it from any directory.
- The agent argument is optional because it is read from the sandbox.
  `sbx run claude --name sikgu-web-sandbox-kit-1` also works.
- Flags that only apply at creation, such as `--mount` and `--publish`, are
  ignored on re-attach. Use `sbx port publish` for ports.

Other useful commands:

```bash
sbx ls                                          # name, agent, status, ports, workspace
sbx exec -it sikgu-web-sandbox-kit-1 bash       # open a shell instead of the agent
sbx stop sikgu-web-sandbox-kit-1                # pause; state is kept
```

Stopping keeps installed packages, images, configuration and command history.
Start it again with `sbx run --name sikgu-web-sandbox-kit-1`.

### 4. View the dev server from the host

Services inside the sandbox are not reachable from the host by default. Publish
the port from a host terminal:

```bash
sbx port publish sikgu-web-sandbox-kit-1 3000:3000/tcp
sbx port ls sikgu-web-sandbox-kit-1
sbx port unpublish sikgu-web-sandbox-kit-1 3000:3000/tcp
```

Then open [http://localhost:3000](http://localhost:3000).

### 5. GitHub access

You can run `git push` and `gh pr create` inside the sandbox. If you get
`fatal: could not read Username for 'https://github.com'`, register a token once
from the host:

```bash
sbx secret set github --sandbox sikgu-web-sandbox-kit-1 -t "$(gh auth token)"
```

### 6. Network policy

Outbound requests from the sandbox are limited by a firewall. If a request is
blocked with HTTP 403, inspect and allow the domain from the host:

```bash
sbx policy log sikgu-web-sandbox-kit-1
sbx policy allow network --sandbox sikgu-web-sandbox-kit-1 <domain>
```

### 7. Clean up

Stop and remove the sandbox:

```bash
sbx stop sikgu-web-sandbox-kit-1
sbx rm sikgu-web-sandbox-kit-1
```

`sbx rm` asks for confirmation and, by default, requires the sandbox to be
stopped. Add `--force` to remove a running one. Removal cannot be undone: the
sandbox container and its state are deleted. Files in the host workspace (this
repository) are kept.

Remove several sandboxes at once:

```bash
sbx prune --dry-run              # preview which stopped sandboxes would be removed
sbx prune --filter until=168h    # skip sandboxes stopped within the last week
sbx prune                        # remove all stopped sandboxes
sbx rm --all --force             # remove every local sandbox, including running ones, without confirmation
```

To recreate the sandbox from scratch, remove it and run the create command in
step 2 again.

## Code style

- Prettier: semicolons, double quotes, trailing commas (`all`), 80 columns
  (`.prettierrc`).
- ESLint: `eslint-config-next` with `eslint-config-prettier`
  (`eslint.config.mjs`).

## References

- [Next.js documentation](https://nextjs.org/docs)
- [Tailwind CSS documentation](https://tailwindcss.com/docs)
- [pnpm `supportedArchitectures`](https://pnpm.io/settings#supportedarchitectures)
- [Docker Sandboxes usage](https://docs.docker.com/ai/sandboxes/usage/) and
  [`sbx` CLI reference](https://docs.docker.com/reference/cli/sbx/)
