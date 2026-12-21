---
layout: post
title: "SSRF, Simply"
date: 2026-12-21 10:00:00 +0000
author: "ACH4Q"
tags: ["Web", "SSRF", "Pentesting", "OWASP"]
draft: false
---

Active Directory has tickets. Web apps have something quieter and just as dangerous when it goes wrong:

**the server fetching a URL for you.**

That’s **SSRF** — Server-Side Request Forgery. Same vibe as my Kerberoasting post: simple words, clear picture, no tool dump.

## One sentence

SSRF is when a web app can be tricked into requesting an **external IP** — or **localhost / internal stuff** — on the attacker’s behalf.

You’re not browsing the internal network from your laptop.  
**The app is.** And the app is already trusted.

## Where this shows up

Features that “helpfully” go fetch something:

- import image / PDF from URL  
- webhook / callback URL  
- link preview  
- “check this endpoint” health tools  
- some cloud / metadata-style helpers  

If the user controls the URL (or part of it), you’re in SSRF territory.

![SSRF in 4 steps](/assets/images/ssrf/ssrf-steps.jpg)

## Why juniors should care

Your browser is outside the firewall.

The server often sits **inside**:

- `127.0.0.1` (services bound to localhost only)  
- `10.x` / `172.16.x` / internal admin panels  
- cloud instance metadata (classic impact story — talk about it carefully, prove only in scope)  

So SSRF is really a **trust-boundary** bug: the app becomes your HTTP client with better network access than you have.

![Where SSRF can reach](/assets/images/ssrf/ssrf-reach.jpg)

## Blind vs not blind (still simple)

- **Not blind:** you see the response (or part of it) come back through the app.  
- **Blind:** you don’t see the body, but timing, errors, or out-of-band hits still prove the server made the request.

Both are real. Blind just needs a clearer proof story in the report.

## What makes it easy vs hard

Easy SSRF world:

- any URL accepted  
- redirects followed  
- internal IPs allowed  
- raw internal response shown to the user  

Harder SSRF world:

- strict **allowlist** of hosts  
- no open redirects in the fetch chain  
- block loopback / private / link-local  
- egress controls so the app can’t talk to random internals  

Blocklists alone are weak. People bypass them with DNS tricks, redirects, weird IP formats. Allowlists age better.

![Hard vs easy SSRF](/assets/images/ssrf/ssrf-defenses.jpg)

## How I think about it in a lab

1. Find a “fetch this URL” parameter.  
2. Ask: can it hit something **only the server** should reach?  
3. Separate **impact** (internal port, metadata class, admin panel) from noise.  
4. Write the fix like an engineer: allowlist + network controls + don’t reflect internal bodies.

I’m not trying to “hack the cloud” for a blog flex.  
I’m trying to explain **why the design is wrong** when user input becomes a server-side request.

## Final take

SSRF isn’t magic.

It’s:

> user-controlled URL + server-side fetch + too much trust in where that fetch can go.

If you learn web attacks for interviews, learn this one next to XSS and IDOR.  
Different boundary — same lesson: **never let untrusted input choose who the server talks to.**
