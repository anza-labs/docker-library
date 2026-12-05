# Rex workspaces

**Public release is not cleared.** All variants include Rex. The [vendor download page](https://www.superlogical.com/rex/download) is not a license to redistribute its binary. Obtain a grant covering public registry images before merging or dispatching a release. Antigravity needs separate redistribution permission. For Claude Code, [Anthropic permits preinstallation under conditions](https://code.claude.com/docs/en/legal-and-compliance); confirm this public image distribution is covered. [Google’s terms](https://policies.google.com/terms) prohibit distributing its software; [Antigravity’s additional terms](https://antigravity.google/terms/) permit running the unmodified harness, not republishing it. [Claude Code’s license](https://github.com/anthropics/claude-code/blob/v2.1.337/LICENSE.md) reserves all rights. See [tool-by-tool obligations](TOOLS.md), including the restrictions on commercial competing uses of Crush.

Inspect an image with `docker image inspect IMAGE --format '{{json .Config.Labels}}'`. The `io.anza-labs.license.<component>` labels identify the bundled applications and link to their upstream terms. Where no license was located, `.source` identifies the vendor instead. The `os-packages` label points into the image to the installed package inventory; Alpine Pi also includes an npm license inventory. Upstream license texts and notices are under `/usr/local/share/rex-upstream-notices/`. These are package-level declarations, not clearance for every statically linked dependency. Review third-party notices and any corresponding-source obligations before publication.

Build a personal [Rex](https://www.superlogical.com/rex/docs/linux/server-modes) workspace with one coding CLI. From the repository root:

```sh
go tool mage build library/rex amd64 debian-codex
sh library/rex/tests/replace.sh ghcr.io/anza-labs/library/rex:1.0.1-amd64
```

The second command starts a non-root server without network access, writes a file to its home volume, replaces the container, and checks that the new server can read the file. It removes its temporary volume when it exits. Replacement stops running programs; the volume is not a process checkpoint.

Renovate tracks Rex in `pkg.toml`, the six CLI release versions in the Dockerfile, and base images through `FROM`. Installers use those versions for both the binaries and release-specific notices. Rex and Antigravity expose rolling manifests: if a manifest no longer matches the requested version, the build fails rather than installing a newer binary.

Use `<base>-<tool>` to select a build:

| Base | Tool |
| --- | --- |
| `alpine`, `debian`, `rocky` | `codex`, `claude-code`, `antigravity`, `pi`, `opencode`, `crush`, `all` |

`all` installs Codex, Claude Code, Google Antigravity CLI, and OpenCode. It excludes Pi and Charmbracelet Crush. The target list is in `pkg.toml`. The recipes do not embed provider credentials. Keep each user's home volume private; logging in to a CLI may store credentials there.

See [the base image notes](BASE.md) for Rex, storage, and OS packages, and [the tool notes](TOOLS.md) for component licenses and installation details. These recipes do not grant permission to redistribute upstream software.
