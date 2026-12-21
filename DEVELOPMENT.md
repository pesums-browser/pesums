# How Pesums is developed

Pesums is built by one person, Younis, a self-taught developer. This file explains honestly how the code is made, including where AI is used.

## How a feature gets built

1. **I start with the idea.** I decide what the browser needs and check whether it is possible with the code I already understand.
2. **I write the first prototype myself.**
3. **I use Claude (by Anthropic) to upgrade it.** Claude is the only AI tool I use. I use it as a helper on top of my own prototype. I do not use it to generate the whole app.
4. **I test it.** I run every feature on my own phone, on real websites, before it is released.
5. **I make sure I understand how it works**, and then I improve and customize it myself: the UI, the fonts, the behavior and the details.

## What AI did and did not do

- AI helped with code and with writing text in English (it is not my first language). The README, this file and some posts were written with Claude's help.
- The product decisions, the architecture and the final testing are all mine.
- I don't release code that I haven't run and understood.

## Honest limits

- There is no second reviewer. I am the only developer. Every change is reviewed only by me and by testing.
- There is no formal written process yet for deciding which web standards to follow or when to break a website. I decide case by case, and one rule is fixed: no tracker is allowed through.
- Please read the source and open an issue if you find anything wrong. Pesums is AGPL-3.0 so that anyone can check it.

## Data flow

- Shield (the blocking layer) runs on the device.
- Pesums does not collect or send user data.
- Browsing history, tabs, recent searches and saved passwords are stored encrypted on the device.
