# N# Installer source

This public repository contains the Windows bootstrap MSI source for N#.
The full development kit lives in [`Tobias30yt/nsharp`](https://github.com/Tobias30yt/nsharp).
Installer binaries, portable SDK archives, and their checksums are published in
[`Tobias30yt/nsharp-releases`](https://github.com/Tobias30yt/nsharp-releases).

The MSI uses Windows `curl.exe` to download release assets over HTTPS. It does
not clone a Git repository on the user's computer. See [`installer/README.md`](installer/README.md)
for the installer flow and local build command. The release repo builds the
installer from these public sources and writes assets using its own GitHub
Actions token, so no personal token is stored in Actions.
