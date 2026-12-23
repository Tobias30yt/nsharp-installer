# N# Installer source

This public repository contains the Windows bootstrap MSI source for N#.
Release automation and the full development kit live in
[`Tobias30yt/nsharp`](https://github.com/Tobias30yt/nsharp). Installer binaries,
portable SDK archives, and their checksums are published in
[`Tobias30yt/nsharp-releases`](https://github.com/Tobias30yt/nsharp-releases).

The MSI uses Windows `curl.exe` to download release assets over HTTPS. It does
not clone a Git repository on the user's computer. See [`installer/README.md`](installer/README.md)
for the installer flow and local build command.
