# About `the-third-degree`

<img width="49%" height="772" alt="Screenshot 2026-12-21 215501" src="https://github.com/user-attachments/assets/38382a7b-ea19-4c7a-bb1f-1d44e12618e3" />
<img width="49%" height="766" alt="Screenshot 2026-12-21 215421" src="https://github.com/user-attachments/assets/283a2c48-21d2-4fff-a543-20db97e8878d" />

# Creator
- Keith Ashly M. Domingo

**Date: October, 2026**

# Description

## Summary
**`The Third Degree`** is a short, text-driven interrogation game played over five days. You are an interrogator with a stack of case files and a daily quota. Read each suspect's temperament, press them with evidence or bluff when you have none, and decide how far you're willing to go to get a confession. As the days pass, the evidence thins, the charges weaken, and the line between a confession and a coerced one begins to blur.

## Rationale
**`The Third Degree`** was created as a solo entry for Filipino Horror Game Jam 2026. It explores how a quota-driven system can wear down a person's sense of right and wrong, and tells that story through gameplay pressure rather than cutscenes. It draws on the history of coercive interrogation and on research into false confessions, which found that a confession and the truth are not the same thing.

> *"Confessio est regina probationum."*

## The Twist: Confessions That Don't Mean What They Should
Every suspect has two bars. **Resolve** is how close they are to confessing. **Guard** is how afraid or comfortable they feel. Real evidence always lands, but the files get thinner every day. By the later days you are pressing people with nothing, and the only tools left are fear, false comfort, and accusing someone with no proof at all.

The story is linear. Every player reaches the same last day, and the question is what it cost to get there.

The game also changes visually. The world is rendered through a dither shader whose palette shifts as the story darkens.

# Features

- **Five-day linear story** with an opening and closing monologue for each day
- **Daily quota and time limit.** Miss the quota and the day repeats
- **Seven suspect natures.** Each suspect responds differently to pressure, and their nature is revealed through conversation
- **Evidence system.** Statements are earned through conversation, and some are backed by real evidence
- **Question vs. Lie.** Press on a statement, or bluff when you have nothing solid
- **Accuse with nothing.** Once the files run dry, you can confront a suspect with no evidence at all
- **Guard management.** Push too far toward fear and the suspect shuts down and is dismissed
- **Special suspects** with unique rules
- **Blackouts between suspects**, like the lights being switched off and on
- **Dithered 1-bit style visuals** with a palette that shifts as the days progress
- **Intentionally silent.** No music or sound
- **Fully mouse- or touch-controlled**, playable in the browser

# Game Mechanic

## Core Loop
Each day you are given a list of suspects and a limited amount of time. For each suspect, you build Resolve until they confess or Guard collapses and they are dismissed. Reach the day's quota of confessions before time runs out to move on. If you miss it, the day starts over.

## Actions

| Action | Cost | Effect |
|---|---|---|
| Talk | 1 | Gets the suspect speaking. May reveal a statement and their nature |
| Review | 0 | Opens your gathered statements, then choose Question or Lie |
| Question | 1 | Presses a statement. Evidence-backed statements are guaranteed to land |
| Lie | 1 | Bluffs on a statement. Riskier, but works with nothing solid |
| Threaten | 2 | Pushes Guard toward fear |
| Coerce | 2 | Pushes Guard toward false comfort |

Before you commit to Question or Lie, the game tells you roughly how likely it is to work.

## Resolve and Guard

| Bar | Meaning |
|---|---|
| Resolve | Fill it to 100 and the suspect confesses |
| Guard | Success is best near the middle. If it hits 0, the suspect shuts down and is dismissed |

A failed Question or Lie pushes Guard toward an extreme, so repeated failure ends the interrogation.

## Natures
Talking to a suspect eventually reveals their nature. Once you know it, you can play to it.

| Nature | How they behave |
|---|---|
| Nervous | Weak to pressure and lies |
| Cautious | Gives more the more comfortable they feel |
| Stoic | Threats and comfort barely move them |
| Aggressive | Every failure makes the next one worse |
| Regretful | Much more open to being questioned |
| Crazy | Nothing lands the same way twice |
| Patient | Very hard to get anything out of |

## Daily Quota

| Days | Time per day | Quota |
|---|---|---|
| 1 – 4 | 30 | 2 confessions |
| 5 | Unlimited | 5 confessions |

# Controls Documentation

The game is played entirely with the mouse or touch.

| Input | Action |
|---|---|
| Action buttons (bottom) | Talk, Review, Threaten, Coerce |
| Question / Lie buttons | Appear after choosing a statement in Review |
| Arrow on the right edge | Open the suspect's profile |
| Left click / tap anywhere | Advance dialogue and monologues |

# Limitations and Issues

## Known Issues
- Game is still unfinished, so assets may seem lacking or plain.
- Currently no sound has been implemented.
- Balance is still being tuned, so some suspects may feel noticeably easier or harder than others.
- Very large source images can slow loading on low-memory devices in the browser.

## Content Note
This game contains coercion, threats, wrongful accusations and executions, a violent jump scare, and themes of suicide.

# Graphics and Tools
- Game Engine: [Godot](https://godotengine.org/)
- Visual Effect: Dither Shader inspired from `Who's Lila`

# Credits
- Font: [Dogica](https://www.dafont.com/dogica.font) by Roberto Mocci

Sprites and assets not credited here were created by the developer.

# AI Usage Disclosure
Claude (by Anthropic) was used as a coding assistant for debugging and writing GDScript, including interrogation balance, day-end and transition logic, UI behavior, the dither shader, and web-export fixes. Claude also helped draft the game design document and the first-pass placeholder text for the monologues, suspect case files, evidence statements, and default dialogue lines.

# Getting Started: Players
1. Open the game [Here](https://fakethird.itch.io/the-third-degree)
2. Click anywhere to advance text, and use the buttons at the bottom to act.
3. Reach the quota each day.

# License
- This game was created a solo entry for Filipino Horror Game Jam 2026.
- Third-party assets belong to their respective owners.
- Original assets are free for personal, non-commercial use.
