# Package Verification

## Windows

- [MSI build](windows-wix-build.jpg) shows the output of a fresh WiX build in Notepad.
- [Installation and execution](windows-install-and-run.jpg) shows the Windows Installer log and the greeting from the installed application in Notepad.
- [Installed program](windows-installed.jpg) shows the package in Programs and Features.
- [Package metadata](windows-metadata.jpg) shows the properties read by WiX, the Windows Installer result, and the installed program output in Notepad.
- [Verification output](windows-verification.txt) includes the MSI digest, installer log excerpts, and the greeting printed by the installed executable.

## Debian

- [DEB build](debian-build.png) shows `dpkg-deb` building the submitted amd64 package on Debian 12.
- [Installation and execution](debian-install-and-run.png) shows `dpkg -i`, the installed package in `dpkg -l`, and the greeting printed by `helloworld`.

The screenshots and submitted DEB came from the same GitHub Actions run. [Debian verification run](https://github.com/NatalioH/Natalio_Hassoun_Lab11/actions/runs/46493757784)
