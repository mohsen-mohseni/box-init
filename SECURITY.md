# Security policy

box-init runs on your own machines and installs software into your home directory, so security problems matter. Thank you for reporting them responsibly.

## Supported versions

Only the latest commit on `main` is supported. Update with `./install.sh --update` before reporting.

## Reporting a vulnerability

**Please don't open a public issue.** Report it privately through GitHub instead:

1. Go to the repository's **[Security → Report a vulnerability](https://github.com/mohsen-mohseni/box-init/security/advisories/new)** page.
2. Describe the problem, the affected module or script, and how to reproduce it.

You'll get a first answer within a week. Once a fix is on `main`, the advisory is published with credit to you (unless you prefer otherwise).

## In scope

* The scripts in this repository (`install.sh`, every `*/setup.sh`, `shot/shot`) and the configs they deploy.
* For example: running code from an unexpected source, unsafe handling of downloads, files written with overly broad permissions, secrets leaking into logs, or a config that exposes a service to the network.

## Out of scope

* Vulnerabilities in the tools box-init installs (Neovim, its plugins, Ghostty, ble.sh, lazydocker, GNOME extensions). Please report those to their own projects.
