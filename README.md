<p align="center">
  <img src="docs/assets/header.gif" alt="System Info Gather: Windows system details saved to dated text files" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/VBScript-Windows%20Script%20Host-0078D4?logo=windows&logoColor=white" alt="VBScript on Windows Script Host">
  <img src="https://img.shields.io/badge/platform-Windows-0078D4" alt="Windows">
  <img src="https://img.shields.io/badge/VBScript-being%20deprecated-orange" alt="VBScript is being deprecated">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="MIT licence">
</p>

# System Info Gather

A small VBScript for IT support. It asks where to save, runs a list of Command Prompt commands, and writes each command's output to its own dated text file, so you can collect a PC's details without copying and pasting from a console.

Out of the box it runs `ipconfig /all` and `systeminfo`. You add more commands with one line each.

<p align="center">
  <img src="docs/assets/usage.gif" alt="Terminal: SystemInfoGather.cmd, or cscript //nologo Tester.vbs" width="80%">
</p>

> [!WARNING]
> **VBScript is being deprecated by Microsoft.** It is an optional Windows feature that is still on by default in Windows 11 24H2 and Windows Server 2025. Microsoft plans to turn it off by default in Windows client releases from 2027 (it can be added back under **Settings > System > Optional features**) and to remove it after that. See [VBScript deprecation: timelines and next steps](https://techcommunity.microsoft.com/blog/windows-itpro-blog/vbscript-deprecation-timelines-and-next-steps/4148301). A PowerShell version would be the long-term replacement.

## How it works

1. Shows a banner, then opens a folder picker.
2. Asks you to confirm the folder. Cancelling asks whether to quit.
3. For each `PerformCommand` line in `Tester.vbs`, runs the command through `cmd.exe`, shows the output in the console and saves it, errors included, to a file named:

   ```text
   yyyymmdd-COMPUTERNAME-USERNAME-<label>.txt
   ```

   For example `20261219-PC01-jsmith-IP Check.txt`. Files are saved as Unicode text.
4. Says where the files are and offers to open the folder in Explorer.

## Requirements

- Windows with **Windows Script Host** and the **VBScript** optional feature (on by default today; see the warning above)
- No other software
- Some commands need an administrator prompt to return full results

## Usage

1. Download or clone this repo to a folder, for example `C:\SystemInfoGather`.
2. Double-click **`SystemInfoGather.cmd`**, or run it from a Command Prompt in that folder:

   ```bat
   SystemInfoGather.cmd
   ```

   You can also run the script directly:

   ```bat
   cscript //nologo Tester.vbs
   ```

3. Pick the folder for the reports and confirm it.
4. When it finishes, choose **Yes** to open the folder.

For commands that need admin rights, right-click `SystemInfoGather.cmd` and choose **Run as administrator**.

## Adding commands

Open `Tester.vbs`, find the `' Executable Commands` section and add a line:

```vb
PerformCommand "systeminfo | findstr /C:""OS Version""", "OS Version"
```

- The first value is the command. It runs through `cmd.exe`, so pipes (`|`) and built-in commands work.
- The second value is the label used in the file name.
- Inside a VBScript string, write a double quote as `""`.

Ready-made lines are in [`Commands.txt`](Commands.txt). They use PowerShell `Get-CimInstance`, because **WMIC has been removed from current Windows 11 builds** ([Microsoft KB5067470](https://support.microsoft.com/kb/5067470)).

[`Command-book.xlsx`](Command-book.xlsx) is an older list of ideas with descriptions. Many of its entries use WMIC, and some (`lscpu`, `cat /proc/cpuinfo`, `dmidecode`, `nvidia-smi`, `aticonfig`) are for Linux or need extra software, so check a command in a Command Prompt before adding it.

Only add commands that read information. Don't add commands that ask a question and wait (for example `chkdsk /f /r` on the system drive): the script will hang.

## Project layout

```text
.
├── Tester.vbs             # the script
├── SystemInfoGather.cmd   # launcher: runs Tester.vbs from this folder
├── Commands.txt           # extra PerformCommand lines (PowerShell CIM)
├── Command-book.xlsx      # older reference list of commands
├── docs/assets/           # README GIFs
├── CLAUDE.md              # rules for AI agents working on this repo
└── LICENSE                # MIT
```

## Troubleshooting

- **Empty or "Access is denied" output:** run `SystemInfoGather.cmd` as administrator. Errors are written into the report file so you can see them.
- **"Script file C:\Windows\System32\Tester.vbs not found" when run as administrator:** you are using the old `SystemInfoGather.lnk` shortcut. It ran `Tester.vbs` relative to the current folder, and an elevated window starts in `C:\Windows\System32`. Delete the shortcut and use `SystemInfoGather.cmd`, which finds `Tester.vbs` in its own folder (see [issue #1](https://github.com/DuseTrive/System-Info-Reporter/issues/1)).
- **Script doesn't start on a newer Windows build:** check that the VBScript optional feature is installed.
- **A command hangs:** it is probably waiting for input. Remove it from `Tester.vbs`.

## Security notes

- Report files contain the computer name, user name, IP and MAC addresses, installed software and similar details. Treat them as sensitive and don't commit or share them. Files that start with a date are git-ignored.
- Don't add commands that collect secrets (for example the Windows product key) to reports you plan to share.
- The old `SystemInfoGather.lnk` shortcut was replaced by `SystemInfoGather.cmd` because a shortcut stores the name and account ID of the machine it was made on. `*.lnk` files are now git-ignored.

## License

MIT. See [LICENSE](LICENSE).
