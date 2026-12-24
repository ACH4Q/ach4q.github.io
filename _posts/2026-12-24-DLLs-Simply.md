---
layout: post
title: "DLLs, Simply"
date: 2026-12-24 15:30:00 +0000
author: "ACH4Q"
description: >-
  A developer explanation of Windows DLLs: what the file is, how a process loads it,
  and why a DLL can sit on disk and still fail to load.
tags: ["Windows", "Development", "DLL"]
image:
  path: /assets/images/dlls/dll-cover.jpg
  alt: DLLs, Simply — a library a program borrows while it runs
draft: false
---

I kept seeing `.dll` next to `.exe` and treating them like the same kind of file.

They are related. They are not the same job.

This post is the explanation I wanted as a developer: what a DLL is, how it gets into your program, and why Windows can say a DLL is missing when you can see the file with your own eyes.

## One sentence

A **DLL** is a library of compiled code that Windows loads **into a running process**.

Your `.exe` is the program that starts. The DLL is code that program borrows while it runs.

![What a DLL is](/assets/images/dlls/dll-what.jpg)

## The picture in your head

Think of a small app:

- `notes.exe` — the program you double-click
- `spellcheck.dll` — functions for checking words
- `sqlite3.dll` — functions for talking to a local database

When `notes.exe` starts, it does not contain every function it will ever call. Some of those functions live in the DLLs. Windows loads those libraries into the **same process** as `notes.exe`. After that, a call into `spellcheck.dll` is just a function call inside that process.

That is the part that confused me:

> The DLL is a separate file on disk.  
> Once loaded, its code runs inside your process.

If the DLL crashes, your process can crash with it. There is no polite wall between “my code” and “their code” after the load succeeds.

## Why Windows does this

Developers could paste every function into one giant `.exe`. DLLs exist because that gets painful:

- **Share the same code.** Many programs can use one library.
- **Update one piece.** Fix the library, and programs that load it can pick up the fix. This only helps when the programs actually load the updated file.
- **Keep the program smaller.** The `.exe` stays focused on its own logic.
- **Load extras later.** A plugin can arrive as a DLL and be loaded only when the user opens that feature.

You already use this even if you never wrote a DLL. The Windows API itself is reached through system libraries. Your program calls a function, and the implementation lives in a DLL that ships with Windows.

## `.exe` and `.dll` are both PE files

On Windows, both are usually **PE** files: Portable Executable.

That means both can contain compiled code, imports, and exports.

The practical difference:

- An `.exe` has an entry point. You start it.
- A `.dll` exports functions. Another program loads it and calls those functions.

A DLL can also run a small startup routine when it is loaded. As a developer, treat that as “code that runs because someone loaded me,” and keep it short. Heavy work in that moment makes every program that loads you slower, and failures there are hard to debug.

## Export: the DLL has to say what others may call

A DLL is useful only if other code can find its functions.

The library **exports** a list of names, or sometimes numbers. Your program **imports** the names it needs.

If your code calls `CheckWord` and the DLL you loaded does not export `CheckWord`, the load can succeed and the call still fails. “The file loaded” and “the function exists” are two different checks.

This is also why copying a random DLL next to your `.exe` and hoping is a bad habit. The file name matching is not enough. The exports, the architecture, and the dependencies have to match too.

## Two ways your program loads a DLL

![Two ways a program loads a DLL](/assets/images/dlls/dll-load.jpg)

### 1. At startup, through the import table

This is the common case.

When you build the program, the linker records: “I need `spellcheck.dll`, and from it I need `CheckWord`.”

When the user starts the `.exe`, the Windows loader reads that list and loads those DLLs **before** your `main` really gets going. If a required DLL cannot be loaded, the process often exits with an error. Your code never gets a chance to print a friendly message.

From the developer side, this feels automatic. It is automatic only when the DLL is where the loader expects it, and when that DLL’s own dependencies can be loaded too.

### 2. Later, with `LoadLibrary`

Sometimes the program should start even if an optional piece is absent.

Then the code loads the DLL at runtime:

1. Ask Windows to load a specific DLL.
2. If that works, ask for the address of a function by name.
3. Call the function.
4. Free the library when you are done, if the design allows it.

This is how many plugin systems work. It is also easier to debug, because your code can say exactly which path failed.

In C#, you often meet the same idea through P/Invoke: your managed code declares a function that lives in a native DLL. The runtime still has to find and load that DLL. The rules underneath did not disappear because the call looks like C#.

## A process has one architecture

This one error wastes hours.

- A **64-bit** process loads **64-bit** DLLs.
- A **32-bit** process loads **32-bit** DLLs.

The file can be sitting in the folder, with the correct name, and the load still fails because the architectures do not match.

On 64-bit Windows, a 32-bit program also sees a redirected system folder. That is why “I copied the DLL into System32” is a bad debugging move, and a bad shipping move. Keep your own DLLs with your own app, in the build you actually start.

## “DLL not found” often means a different file

![Why a DLL can be present and still fail](/assets/images/dlls/dll-fails.jpg)

When Windows says it cannot find a module, read the message carefully. The missing name is sometimes a **dependency of your DLL**, not the DLL you were staring at.

Example:

- `notes.exe` needs `spellcheck.dll`
- `spellcheck.dll` needs `grammar.dll`
- `grammar.dll` is missing

You can open the folder, see `spellcheck.dll`, and still get a load failure. The first file was found. The chain behind it was not.

Other common causes, still from the developer chair:

- you started a different `.exe` than the one in the folder you were looking at
- the working directory changed, and the load used a relative path
- a dependency is present in your build output and absent on the other machine
- the DLL was built for the other architecture

## Search order, from the side of the person shipping the app

If a program asks for a DLL by **file name only**, Windows looks in a defined sequence of locations and uses the first match.

As a developer, the safe habit is:

- ship the DLLs your app needs with the app
- load your own libraries by a **full path** you control
- avoid dropping private DLLs into system folders
- treat the current directory as untrusted, because it can change

Windows also has **Safe DLL search** behavior that keeps the application folder ahead of the current directory for many loads. That helps. It does not replace knowing which file your process actually loaded.

A practical check when something looks wrong: after the load, confirm the **full path** of the module that entered the process. The name `helper.dll` is not an identity. The path is.

## How I debug it now

When a Windows program fails on a DLL, I stop guessing and ask four questions:

1. Which `.exe` actually started, and is it 32-bit or 64-bit?
2. Which DLL path did the process load, if it loaded one?
3. Does that DLL export the function the program calls?
4. Which other DLLs does it depend on, and are those present for this architecture?

Tools such as Dependencies, or the older Dependency Walker, exist to show that chain. The tool is secondary. The questions are the skill.

## Final take

A DLL is compiled code in a separate file, loaded into your process, called like a normal function.

Remember the split:

> the file on disk, the load into the process, the function export, the dependencies behind it.

If you write Windows software, learn that chain before you learn any attack name that uses the word DLL. Most real bugs here start as a normal developer problem: wrong build, wrong folder, missing dependency, or a library loaded by a name that was too vague.

The pentest side of the same picture is in [DLLs and Pentest, Simply](/posts/DLLs-and-Pentest-Simply/).
