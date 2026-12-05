# Rex base image

The image runs Superlogical Rex 1.0.1 in foreground personal mode as UID 10001. It uses a local Unix socket and exposes no TCP port. It does not include an SSH daemon, a login server, systemd, or OpenRC. For local access, run `docker exec -it CONTAINER rex ls`. For remote clients see [authenticated remote access](https://www.superlogical.com/rex/docs/linux/remote-access).

Mount `/home/rex` for Rex state, CLI configuration and credentials; mount `/workspace` for project files. Both mounts must be writable by the runtime user. Supply a stable, unique `/etc/machine-id` per workspace, not a copy of the host's ID. See `tests/replace.sh` for an example. A mounted volume preserves files, not live processes.

The installer checks archive SHA-256 digests against the requested version’s checksums in [Superlogical's release metadata](https://blob.superlogical.com/api/releases/rex/stable). The [Linux installation guide](https://www.superlogical.com/rex/docs/linux/installation) describes the glibc and Alpine musl builds. The image installs the Rex binary, not a distro init service. The base supplies a shell, Git, TLS certificates and archive tools.

The [Rex download page](https://www.superlogical.com/rex/download) describes Rex as free to use. We have not verified permission to redistribute its binary in a public registry. The repository's Apache-2.0 license covers the build recipes, not Rex, the base distribution, or bundled tools. Consult each distribution's installed package metadata for OS component licenses. `org.opencontainers.image.licenses=NOASSERTION` avoids claiming a single license for the combined image.
