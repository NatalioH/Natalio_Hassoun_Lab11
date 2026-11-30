# Lab 11 Configuration and Deployment Tools

Natalio Hassoun · Software Tools Lab · Fall 2026–2027

This lab packages a console application for Windows and Debian-based Linux. Both implementations print the same greeting:

```text
Hello, World from Natalio_Hassoun!
```

## Submission files

| File | Contents |
| --- | --- |
| `dist/helloworld_Natalio_Hassoun.msi` | Windows installer |
| `dist/helloworld_Natalio_Hassoun.deb` | Debian installer for amd64 |
| `dist/source.zip` | Application source, installer definitions, documentation, and build scripts |
| `packaging/debian/control` | Debian package metadata |
| `packaging/windows/HelloWorld.wxs` | WiX installer source |
| `evidence/` | Build and installation verification |

## Windows build and verification

Build on 64-bit Windows with the .NET Framework 4.x compiler and [WiX Toolset 3.14.1](https://github.com/wixtoolset/wix3/releases/tag/wix3141rtm). Extract the portable WiX binaries, then run from the repository root in PowerShell:

```powershell
.\scripts\build-msi.ps1 -WixBin 'C:\tools\wix'
& .\build\windows\helloworld.exe
```

The script compiles the C# console app, compiles the WiX source with `candle.exe`, and links the MSI with `light.exe`. The MSI installs the files for the current user. To install and run it:

```powershell
$msi = (Resolve-Path '.\dist\helloworld_Natalio_Hassoun.msi').Path
Start-Process msiexec.exe -ArgumentList "/i `"$msi`" /qb" -Wait
& "$env:LOCALAPPDATA\Lab 11 Hello World\helloworld.exe"
```

In Windows Settings, open **Apps → Installed apps** and search for **Lab 11 Hello World** to view or remove the installed product.

### MSI structure

The MSI is a database with an embedded cabinet containing the executable, README, and user guide. The feature is the installable grouping presented to Windows Installer. It refers to the component that groups the application files and uses an HKCU registry value as its key path. The directory tree resolves the target directory to `%LOCALAPPDATA%\Lab 11 Hello World`.

## Debian build and verification

Build on amd64 Debian 12 or a compatible Debian-based system with GCC and dpkg. Run from the repository root:

```bash
sudo apt-get install build-essential dpkg-dev
gcc -std=c11 -Wall -Wextra -o /tmp/lab11-helloworld src/helloworld.c
/tmp/lab11-helloworld
bash scripts/build-deb.sh
```

The build script stages the compiled binary and documentation in a temporary Linux directory and calls [`dpkg-deb --build`](https://manpages.debian.org/bookworm/dpkg/dpkg-deb.1.en.html). To inspect, install, and execute the package:

```bash
dpkg-deb --info dist/helloworld_Natalio_Hassoun.deb
dpkg-deb --contents dist/helloworld_Natalio_Hassoun.deb
sudo dpkg -i dist/helloworld_Natalio_Hassoun.deb
dpkg -l helloworld
helloworld
```

Remove the package with `sudo dpkg --remove helloworld`.

### Debian archive structure

The DEB archive contains the format marker `debian-binary`, a control archive, and a data archive. The staged `DEBIAN/control` file supplies the package name, version, architecture, dependency, maintainer, and description. The data archive contains the executable under `/usr/local/bin` as specified by the lab and the documentation under `/usr/share/doc/helloworld`.

## Source archive

From the repository root in PowerShell, run `.\scripts\build-source-zip.ps1` to regenerate `dist/source.zip`.
