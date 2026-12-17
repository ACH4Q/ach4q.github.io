---
layout: post
title: "Kerberoasting, Simply"
date: 2026-12-17 18:00:00 +0000
author: "ACH4Q"
tags: ["Active Directory", "Kerberos", "Pentesting", "Windows"]
draft: false
---

# Kerberoasting, Simply

Active Directory can feel huge when you start. Kerberos tickets, SPNs, service accounts… people throw these words around like everyone already knows them.

I didn’t.

So this post is just me explaining **Kerberoasting** the way I wish someone explained it to me the first time: simple, no fluff, and with a clear picture of *why* it works.

## First: what are we even roasting?

In AD, a lot of services (SQL, HTTP, stuff like that) run under a **service account**.

That account often has an **SPN** (Service Principal Name). Think of an SPN as a name tag that says:

> “Hey Domain Controller, this account is linked to this service.”

That’s important, because Kerberos uses it when someone asks for access to that service.

## The idea in one sentence

Kerberoasting is basically:

**ask the Domain Controller for a service ticket, take that ticket home, and try to crack the password offline.**

You’re not “hacking the DC live” in a fancy way. You’re abusing a normal Kerberos feature, then doing the hard work offline.

![Kerberoasting in 4 steps](../assets/images/kerberoasting/kerberoasting-steps.jpg)

## What happens under the hood (still simple)

1. You already have a normal domain user (even a low priv one is enough for this).
2. You look for accounts that have SPNs.
3. You ask the DC for a **TGS** (Ticket Granting Service ticket) for one of those services.
4. The DC gives you a ticket. That ticket is encrypted with something derived from the **service account’s password**.
5. If that password is weak… offline cracking becomes realistic.

![TGS flow for Kerberoasting](../assets/images/kerberoasting/kerberoasting-tgs-flow.jpg)

That’s the whole “aha” moment for me:

> The ticket is useful not only to talk to the service…  
> it can also become a password cracking target.

## Why juniors love this attack (and why defenders should care)

Because it often needs **no admin rights**.

A basic authenticated user can request many of these tickets. Then the cracking happens outside the noisy part of the network.

From a defender view, that means:

- weak service passwords = big problem
- old “svc_” accounts nobody remembers = bigger problem
- long-lived SPNs with bad hygiene = free lunch for attackers

## What makes it easy vs hard

Not every SPN account is roastable in a useful way. The attack becomes interesting when the password behind that service account is guessable.

![Hard to roast vs easy to roast](../assets/images/kerberoasting/kerberoasting-defenses.jpg)

## How I think about fixing it

If I land this in a lab (or see it in a report), my brain goes straight to remediation:

- use **gMSA** / managed service accounts when possible
- make service passwords **long and random** (like, actually random)
- reduce unnecessary SPNs
- monitor weird TGS request patterns
- don’t leave forgotten service accounts with Domain Admin-ish privileges “just in case”

Kerberoasting is not magic. It’s bad password hygiene meeting a normal Kerberos behavior.

## Quick lab mindset

When I practice AD labs, I don’t treat Kerberoasting as “run tool, get DA.”

I treat it as a path:

1. Can I find interesting SPNs?
2. Is the password weak enough to matter?
3. What can that account actually do after I recover it?
4. How would I harden this so the next guy fails?

That last question is the one that makes you sound like a pentester and not just a tool runner.

## Final take

Kerberoasting is one of those AD classics for a reason:

- common in real environments
- easy to understand once you see the ticket encryption idea
- perfect bridge between “I know Kerberos words” and “I understand AD attack paths”

If you’re learning Active Directory right now, learn this one properly. Not the 20 tool flags. The concept.

Next time someone says “we got roasted,” you’ll actually know what they mean.
