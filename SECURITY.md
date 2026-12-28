# Security and data safety

Engine is pre-1.0 software. Make an independent backup before opening an important Vault. Recoverable drafts are not version history or a complete backup.

The native workspace uses guarded Vault-relative paths and checks source bytes before replacing edited notes. A conflicting external write can cause a save to be refused; the implementation does not promise a cross-process lock or power-loss durability. The [native guide](native/README.md) explains the recovery path and subsystem limits.

The Linux workspace does not execute Vault plugins, arbitrary query scripts or imported settings. There is no account, remote sync or update downloader. Bootstrap is separate from application use and fetches the build dependencies recorded by the native workspace.

Do not publish security exploit details in a public issue. Use the repository's private vulnerability reporting facility when enabled; otherwise contact the repository maintainer privately before disclosure.
