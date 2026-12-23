# N# Windows installer

`NSharp-Setup-v0.0.6-alpha.msi` is a small per-user bootstrap MSI. It contains
only the PowerShell installer and MSI UI. During setup it downloads the matching
portable NSDK ZIP and SHA-256 file from the GitHub release, verifies the archive,
installs it under `%LOCALAPPDATA%\Programs\NSharp\NSDK`, and adds `bin` to the
current user's PATH. The Feature Selection page has an optional checkbox for
the bundled VS Code extension. VS Code must already be installed to select it.

The public `Tobias30yt/nsharp-installer` repository holds this installer source.
The release workflow runs from `Tobias30yt/nsharp-releases`, checks the public
SDK and installer source repositories, and publishes all three assets into its
own Releases page. It checks hourly for a new source tag matching `VERSION` and
also supports a manual run by exact tag. It uses the built-in GitHub Actions
token for its own repository; no cross-repository write token is needed. The installer downloads its ZIP over
HTTPS from `nsharp-releases` with Windows `curl.exe`. Current release assets are
`NSDK-0.0.6-alpha-windows-x86_64.zip`, its `.sha256` file, and
`NSharp-Setup-v0.0.6-alpha.msi`.

Build the MSI locally on a machine with the .NET SDK and WiX Toolset v4 or later:

```powershell
dotnet tool install --global wix
wix extension add WixToolset.UI.wixext
wix build installer/Product.wxs -arch x64 -ext WixToolset.UI.wixext `
  -d ReleaseTag=v0.0.6-alpha -d MsiVersion=0.0.6 `
  -o dist/NSharp-Setup-v0.0.6-alpha.msi
```
