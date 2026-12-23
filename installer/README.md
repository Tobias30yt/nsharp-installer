# N# Windows installer

The installer displays the proprietary N# license before setup. It permits
personal or internal use of the unmodified kit and prohibits changing or
redistributing the kit and its source code, subject to non-waivable rights
under applicable law. See the repository's `LICENSE` for the full text.

`NSharp-Setup-v0.0.6-alpha.msi` is a small per-user bootstrap MSI. It contains
only the PowerShell installer and MSI UI. During setup it downloads the matching
portable NSDK ZIP and SHA-256 file from the GitHub release, verifies the archive,
installs it under `%LOCALAPPDATA%\Programs\NSharp\NSDK`, and adds `bin` to the
current user's PATH. The Feature Selection page has an optional checkbox for
the bundled VS Code extension. VS Code must already be installed to select it.

The public `Tobias30yt/nsharp-installer` repository holds this installer source.
The release workflow runs from `Tobias30yt/nsharp-releases`. When a release
with the portable SDK ZIP and checksum is published, it builds the MSI from the
public installer source and attaches it to that release. It can also be started
manually for an existing release. It uses the built-in GitHub Actions token for
its own repository; no cross-repository write token is needed. The installer
downloads its ZIP over HTTPS from `nsharp-releases` with Windows `curl.exe`.
Current release assets are `NSDK-0.0.6-alpha-windows-x86_64.zip` and its
`.sha256`, plus `NSharp-Setup-v0.0.6-alpha.msi` and its `.sha256`.

Build the MSI locally on a machine with the .NET SDK and WiX Toolset 5.0.2:

```powershell
dotnet tool install --global wix --version 5.0.2
wix extension add --global WixToolset.UI.wixext/5.0.2
wix build installer/Product.wxs -arch x64 -ext WixToolset.UI.wixext `
  -d ReleaseTag=v0.0.6-alpha -d MsiVersion=0.0.6 `
  -o dist/NSharp-Setup-v0.0.6-alpha.msi
```
