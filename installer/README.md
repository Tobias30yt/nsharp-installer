# N# Windows installer

`NSharp-Setup-v0.0.6-alpha.msi` is a small per-user bootstrap MSI. It contains
only the PowerShell installer and MSI UI. During setup it downloads the matching
portable NSDK ZIP and SHA-256 file from the GitHub release, verifies the archive,
installs it under `%LOCALAPPDATA%\Programs\NSharp\NSDK`, and adds `bin` to the
current user's PATH. The Feature Selection page has an optional checkbox for
the bundled VS Code extension. VS Code must already be installed to select it.

The release workflow runs from the main `nsharp` repository, tests and builds
the ZIP and MSI, syncs installer source files into the public
`Tobias30yt/nsharp-installer` source repository, then publishes all three
assets to the matching release in the public `Tobias30yt/nsharp-releases`
repository. The tag must match `v` plus the contents of `VERSION`. Add a
fine-grained GitHub token with Contents read/write permission on both repos as
the `PUBLIC_REPOS_TOKEN` Actions secret in the main repository. The installer
downloads its ZIP over HTTPS from `nsharp-releases` with Windows `curl.exe`.
Current release assets are
`NSDK-0.0.6-alpha-windows-x86_64.zip`, its `.sha256` file, and
`NSharp-Setup-v0.0.6-alpha.msi`.

Build the MSI locally on a machine with the .NET SDK and WiX Toolset v4 or later:

```powershell
dotnet tool install --global wix
wix extension add WixToolset.UI.wixext
wix build installer/Product.wxs -arch x64 -ext WixToolset.UI.wixext `
  -d ReleaseTag=v0.0.6-alpha -o dist/NSharp-Setup-v0.0.6-alpha.msi
```
