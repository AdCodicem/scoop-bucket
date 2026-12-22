# AdCodicem's Scoop bucket

Scoop manifests for the tools of [AdCodicem.Pdf](https://github.com/AdCodicem/AdCodicem.Pdf).

## adpdf

`adpdf` reads, validates, repairs, merges and splits PDF documents. [The adpdf command](https://adcodicem.github.io/AdCodicem.Pdf/docs/reference/tool/)
describes it.

```powershell
scoop bucket add adcodicem https://github.com/AdCodicem/scoop-bucket
scoop install adcodicem/adpdf
adpdf --version
```

It installs the Native AOT executable for Windows x64 that the AdCodicem.Pdf release attaches, with its notices. It
needs nothing else to run. It is the same file that `dotnet tool install AdCodicem.Pdf.Tool` installs on Windows x64.
Elsewhere, install the .NET tool, as [Install the tool](https://adcodicem.github.io/AdCodicem.Pdf/docs/guides/installing-the-tool)
says.

The executable is not code-signed. Where Smart App Control is on, Windows may refuse to run it.

The manifest follows the latest stable release of AdCodicem.Pdf, or the latest preview while there is none.
`scoop update adpdf` takes the latest. [`update`](.github/workflows/update.yml) writes the manifest each day. The workflow:

- checks every file against the build provenance attestation of the release;
- pins each download to that file's SHA-256;
- installs the manifest with Scoop on Windows, runs `adpdf --version` and a repair of a small PDF
  ([`test/blank.pdf`](test/blank.pdf)), and checks the installed executable against the attestation;
- then commits the manifest.

A change made to `bucket/adpdf.json` by hand is overwritten by the next release.

The installed file is the release's executable. It can be verified with the GitHub CLI, as AdCodicem.Pdf's
[`SECURITY.md`](https://github.com/AdCodicem/AdCodicem.Pdf/blob/main/SECURITY.md#verifying-a-release) says, at
`$(scoop prefix adpdf)\adpdf.exe`.

A problem with the tool belongs in [AdCodicem.Pdf's issues](https://github.com/AdCodicem/AdCodicem.Pdf/issues); one
with the manifest, here.

## License

[MIT](LICENSE), as AdCodicem.Pdf is.
