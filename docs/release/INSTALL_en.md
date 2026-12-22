# Installing BoKo (for parents and guardians)

BoKo is a 3D adventure game where children aged 8–12 learn coding by snapping blocks together.
You do not need to be good with computers to follow this guide. Each step is one thing to do.

한국어: [INSTALL_ko.md](INSTALL_ko.md)

## Before you start

**You will see a security warning the first time you open BoKo. That is expected.**

- BoKo has not gone through the process that registers its maker with Apple or Microsoft (called signing and notarizing).
- So your computer says it could not check who made it. It does not mean something bad was found.
- The warning is there to protect you. Follow the steps below **only if someone you know gave you the BoKo file directly**.
- If you do not know where the file came from, do not open it. Delete it.

**Which part do I read?**

| Computer | Where things stand | Read |
|---|---|---|
| Mac (macOS) | This is the kind of computer we build and test on | Part 1, then Part 2 |
| Windows | **Not checked yet.** We make the file, but we have never opened it on Windows | Part 1, then Part 3 |
| Linux | **Check postponed.** We make the file, but we have never opened it on Linux | Part 1, then Part 4 |

Where you see `[not checked]`, we have not seen that part with our own eyes yet. Your screen may look a little different.

## 1. Check the file you received

1. Find the file. If it came by email or a messaging app, it is usually in your **Downloads** folder.
2. Look at the file name. It should look like one of these. The number (0.3.5) changes with each new version.

   | Computer | File name |
   |---|---|
   | Mac | `BoKo-0.3.5-macos-universal.dmg` |
   | Windows | `BoKo-0.3.5-windows-x86_64.zip` |
   | Linux | `BoKo-0.3.5-linux-x86_64.tar.gz` |

3. Think about who gave it to you. If it came directly from someone you know, go on.

If you would like to make sure the file was not changed on the way, see "Extra: compare the file's checksum" at the end. You can skip it.

## 2. Install on a Mac (macOS)

**You need**: macOS 11 or later. Macs with an Apple chip (M1, M2 and so on) need macOS 13 or later [not checked M-1].
To see your version, click the **Apple menu** in the top left corner, then **About This Mac**.

### 2-1. Put BoKo in the Applications folder

1. Double-click `BoKo-0.3.5-macos-universal.dmg`.
   → A window with BoKo in it opens. [not checked M-2]

   > Picture goes here (taken in stage 3) — M-a: the window you see after opening the file

2. Drag **BoKo** onto the **Applications** folder shown in the same window. The text files next to it are notes for you.
   → Wait a moment for it to copy. If you are asked for a password, use the one you log in to this Mac with.
3. In the menu at the very top of the screen, click **Go**, then **Applications**.
   → If BoKo is in the Applications folder, it worked.

   > Picture goes here (taken in stage 3) — M-b: BoKo in the Applications folder

4. Close the window from step 1. You can leave the file you received where it is.

### 2-2. First time only: getting past the warning

1. In the Applications folder, double-click **BoKo**.
   → A window says **"BoKo" Not Opened**. [not checked M-3]
   Under it you will read: 'Apple **could not verify** "BoKo" is free of malware…'
   That means "we could not check". It does not mean malware was found.

   > Picture goes here (taken in stage 3) — M-c: the warning the first time you open BoKo

2. Click **Done**. **Do not click Move to Trash.**
   (If you did, just start again from 2-1.)
3. Click the **Apple menu** in the top left corner, then **System Settings**.
4. In the list on the left, click **Privacy & Security**.
5. Scroll down on the right until you see the heading **Security**.
   → You will see: "BoKo" was blocked to protect your Mac.

   > Picture goes here (taken in stage 3) — M-d: the text under "Security" and the Open Anyway button

6. Check that the name is **BoKo**, then click **Open Anyway** next to it.
7. If you are asked once more, click **Open Anyway**. [not checked M-4]
8. If you are asked for your password or fingerprint, do the same as when you log in to your Mac. On a child's account you may need the name and password of a grown-up's (administrator) account.
   → BoKo opens.

   > Picture goes here (taken in stage 3) — M-e: the second question and the password window

**From now on, just double-click BoKo.**

Does your screen look different?

- **I cannot see Open Anyway** → Double-click BoKo again, click Done, then go straight back to step 5. [not checked M-5]
- **It opened with no warning** → That is fine. A file that did not come over the internet, such as from a USB stick, may not show the warning. [not checked M-6]
- **I have an older Mac (macOS 14 or earlier) and there is no such text in System Settings** → In the Applications folder, **right-click BoKo, click Open, then Open** again. [not checked M-7]

### 2-3. Stop if you see one of these

If the text says Apple "**could not verify**" the app, that is the normal warning from 2-2, even though the word "malware" is in it. Stop if you see one of these instead.

| What the window says | What it means | What to do |
|---|---|---|
| "was not opened because it **contains malware**" or "**Malware Blocked**" | Your Mac really found something dangerous | Do not open it. Delete the file and tell the person who gave it to you |
| "is **damaged** and can't be opened" | The file is incomplete or was changed | Delete it and get the file again |

You never need to switch off your Mac's security or allow apps from "Anywhere". If someone tells you to, please don't.

### 2-4. Did it work?

If you see the main menu with a **Start** button, you are done. If the text is in Korean, click **설정 → 언어 → English**.

> Picture goes here (taken in stage 3) — M-f: the main menu

## 3. Install on Windows — not checked yet

> **We have never opened this game file on Windows.** The steps and button names below may not match your screen.
> If something does not work, do not force it. Tell the person who gave you the file, as in Part 7. All of this part is [not checked].

**You need**: BoKo is made with Windows 10 and 11 (64-bit) in mind.

### 3-1. Extract everything

1. **Right-click** `BoKo-0.3.5-windows-x86_64.zip`.
2. Click **Extract All…**
3. In the new window, click **Extract**.
   → A folder named `BoKo` appears.

   > Picture goes here (taken when Windows is checked — empty for now) — W-a: "Extract All"

4. Open the `BoKo` folder and check that **BoKo.exe** and **BoKo.pck** are both there.

**Do not start the game from inside the zip file.** The game's contents are in BoKo.pck, so both files must stay in the same folder. Do not move just one of them.

### 3-2. Open it the first time

1. In the `BoKo` folder, double-click **BoKo.exe**. (You may see only "BoKo".)
   → A window saying **"Windows protected your PC"** may appear. Windows shows it for programs whose maker is not registered.

   > Picture goes here (taken when Windows is checked — empty for now) — W-b: the security warning

2. Click **More info**.
3. Click **Run anyway**.

**Is it blocked with no Run anyway button?** Newer Windows 11 PCs may have Smart App Control switched on. It blocks every program that is not registered, so BoKo cannot run on that PC. Please do not switch off your security; tell the person who gave you the file.

If your antivirus says it found a "virus" or a "threat", do not open the game. Tell the person who gave you the file.

## 4. Install on Linux — check postponed

> **We have never opened this game file on Linux.** All of this part is [not checked].

1. Right-click `BoKo-0.3.5-linux-x86_64.tar.gz` and extract it.
   → A folder named `BoKo` appears.
2. Double-click **BoKo.x86_64** in that folder. It must stay in the same folder as **BoKo.pck**.
3. If it does not start, open the properties of BoKo.x86_64, allow it to run as a program, and try again.

## 5. Where your child's progress is kept

The game saves progress by itself. It is kept in a **different folder** from the game, so it stays when you change to a new version.

| Computer | Progress folder | How to open it |
|---|---|---|
| Mac | `~/Library/Application Support/BoKo` | Click **Finder** (the smiling face at the bottom of the screen). In the menu at the very top, click **Go → Go to Folder…**, paste the text on the left and press return |
| Windows [not checked] | `%APPDATA%\BoKo` | Press **⊞ + R**, paste the text on the left and press Enter |
| Linux [not checked] | `~/.local/share/BoKo` | Paste the text on the left into your file manager's address box and press Enter |

- You can also see the place inside the game: **Grown-ups → Records and islands**.
- The only personal detail kept is the **nickname** your child picks. Please have them use a nickname, not a real name.

**To start only your child's progress over**

1. From the main menu, open **Grown-ups**. You need to hold the button for 2 seconds.
2. Under **Danger zone**, hold **Start over (hold 3 s)** for 3 seconds.
3. Read the question and decide. One copy of the old progress stays in the same folder.

## 6. Internet, accounts, ads and payments

There are **none**.

- It works without an internet connection. Nothing in the game uses the internet.
- There is no sign-up and no login.
- There are no ads and no links to other sites.
- Nothing costs money. The coins in the game are earned by playing and cannot be bought.
- Your child's progress is never sent anywhere.

## 7. If something goes wrong

| What you see | What to try |
|---|---|
| "BoKo is already on!" | Look for a BoKo window that is already open. If you just closed it, wait about 20 seconds and try again |
| "Oops, the game couldn't start." | Click Quit and open it again. If it happens again, see "Telling us" below |
| "Saving didn't work." | Check that your computer has free storage space. Make some room and open the game again |
| "This save is from a newer version." | You opened an older BoKo. Open the newer one. The progress is still there |
| It is slow or jerky | Close other programs. Check that **Settings → Display → Graphics** is set to Low |
| The text is small | Set **Settings → Easy view → Text size** to Large |
| There is no sound | Turn up your computer's sound, then look at **Settings → Sound**. The game may be set to go quiet while you use another window |
| The movement feels dizzy | Turn on **Settings → Easy view → Less motion** |

**Telling us**

1. Open the progress folder from Part 5.
2. In its **logs** folder, find the file **boko.log** and send it to the person who gave you the game.
3. One line about what you were doing and what computer you use helps a lot.

boko.log only lists what the game did. We built it to leave out your child's nickname, your computer user name and folder locations, and an automatic test checks this.
Nothing is ever sent by itself. You do not need to send the **saves** folder, which has the nickname in it.

## 8. Removing BoKo

**Remove the game**

- Mac: click **Finder** at the bottom of the screen, then **Go → Applications** in the menu at the very top. Move **BoKo** to the Trash.
- Windows and Linux: delete the **BoKo** folder you extracted.

**Remove the progress too**

Your child's progress stays after you remove the game. To remove it as well, move the **BoKo** progress folder from Part 5 to the Trash.
Once you empty the Trash, it cannot be brought back.

**Change to a new version**

Close the game and follow this guide again from Part 1 with the new file. If you are told the name is already in use, choose **Replace**. Leave the progress folder alone.

## Extra: compare the file's checksum (optional)

A checksum (SHA-256) is a long line of letters and numbers that works like a fingerprint. If even one bit of the file changes, the whole line changes.
Ask the person who gave you BoKo for `BoKo-0.3.5-SHA256SUMS.txt` as well.

- **Mac**
  1. In the Applications folder, open the **Utilities** folder and then **Terminal**. It is a window with only text in it.
  2. Type `shasum -a 256 ` with one space at the end.
  3. Drag the dmg file into the Terminal window and press return.
  4. Compare the long line with the line for the same file name in the SHA256SUMS file.
- **Windows** [not checked]
  1. Open **PowerShell** from the Start menu.
  2. Type `Get-FileHash ` with one space at the end.
  3. Drag the zip file into the window and press Enter.
  4. Compare the result. Capital and small letters do not matter.

If the lines are different, do not open the file. Get it again.

---

© 2026 BoKo · All rights reserved

## For the makers — not checked yet (check in stage 3, then remove this part)

The Mac wording was read from the system text tables of the Mac this project is built on (macOS 27.2). **We have not yet seen the windows themselves or the order they appear in.** Reasons and evidence for each mark are in the Korean guide's last part.

| Mark | To check |
|---|---|
| M-1 | The oldest supported macOS version |
| M-2 | What the dmg window looks like, what is in it, and whether opening it shows a warning |
| M-3 | Whether the warning says "BoKo" or "BoKo – Coding Adventure" |
| M-4 | Whether a second question and a password window follow Open Anyway |
| M-5 | How long the Open Anyway button stays |
| M-6 | Whether a file copied from a USB stick opens without a warning |
| M-7 | The order on macOS 14 and earlier |
| All W | Windows steps, button names and pictures W-a and W-b — put off until Windows is checked (D-165) |
| All L | Linux steps and progress folder — postponed (D-040, D-165) |
