# Package Verification

## Windows

- [Installed program](windows-installed.jpg) shows the package in Programs and Features.
- [Package metadata](windows-metadata.jpg) shows the properties read by WiX, the Windows Installer result, and the installed program output in Notepad.
- [Verification output](windows-verification.txt) includes the MSI digest, installer log excerpts, and the greeting printed by the installed executable.

## Debian

The submitted amd64 DEB contains a Linux executable cross-compiled from `src/helloworld.c` with Zig's C compiler. Its Debian archive, control metadata, file permissions, and executable format were checked on the Windows host. Local Debian installation and execution are pending because no Linux environment could start on this host.

The [Debian verification workflow](../.github/workflows/verify-debian.yml) checks the submitted DEB in a Debian 12 container, then rebuilds it with GCC and `dpkg-deb` and checks the native build. After a push, the **Build and verify Debian package** workflow publishes the native installer and verification transcript in its **lab11-debian** artifact.
