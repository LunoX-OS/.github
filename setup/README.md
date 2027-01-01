The combined setup. It asks which apps you want and then runs their own setups silently. It contains no app itself.

To build it, put `Lunox-Deck-Setup.exe`, `Lunox-Files-Setup.exe` and `Lunox-Capture-Setup.exe` into one folder and run Inno Setup 7:

```powershell
ISCC /DOrdner=C:\path\to\that\folder /DFassung=2027.101.1900.1 lunox-alle.iss
```

Copyright (C) 2026 Lutrix09, [GPL-3.0-only](LICENSE). The name Lunox and the logos are not included, see the [license section of Lunox Deck](https://github.com/LunoX-OS/deck#license).
