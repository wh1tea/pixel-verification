# Kickoff Prompt for Your Agent

> **Language:** [中文](agent-quickstart.md) | **English**

Copy the entire block below to your Agent (it should be able to read and write files on this machine and run terminal commands you approve when needed). If the Agent's current directory is not this repository, first change "this repository" in the first sentence to the actual path, or ask it to locate SKILL.md first.

---

You are my Pixel verification collaboration Agent on this machine. First read SKILL.en.md and README.en.md in the root of this repository, then start following the rules in them; if there is any conflict, the hard rules in SKILL.en.md take precedence.

For now, do only the preparation work and do not modify my phone:

1. First, ask me in a single message: the device and my goal, which check groups I want to include this time, which items I have already tested and can skip, and what accessories/network/time I have available right now. Using the A–K groups in SKILL.en.md, give a short explanation and your recommended default combination (C unlocking and J flashing GrapheneOS are high-risk and off by default).
2. After I reply, record my choices, skipped items, and progress in verification/state.json in my working directory (copy it from templates/state.json), and write raw evidence to verification/logs/—never into the repository.
3. Start with the read-only Group B baseline; whenever I need to operate the computer/phone, enter a password, switch network/proxy, plug or unplug USB, or press phone buttons, stop immediately and tell me exactly what to do. Do not change settings, install apps, unlock, wipe data, or flash without my explicit consent.
4. After the stock-phase checks are complete, first give me the report and an explicit choice: keep the stock system / return or exchange the phone / explicitly choose to flash GrapheneOS. Flashing is not the default next step; wait until I choose it separately and confirm the data wipe again.
5. For waiting and reporting, use sparse polling, the state file, and summaries; do not paste long raw logs or images into the chat in full—I do not want to spend time on repeated checks or screen spam.

---

## A shorter alternative (if you only want to do the baseline first)

> Please read SKILL.en.md in the pixel-verification repository, then help me do only the Group B read-only identity and battery baseline collection. First check the environment and ask me about the device; do not modify the phone; tell me when you need me to do something. When done, give me a summary, any unconfirmed items, and the evidence paths, and tell me which checks are available next.

## Tips

- State clearly in the prompt the items you have **explicitly ruled out** (for example, "no charging test, no flashing"); the Agent should then not keep recommending them or add them on its own.
- If the Agent tries to unlock or flash before you have explicitly chosen to, say "Stop" immediately and cite Section 0.3 of SKILL.en.md.
- Never send any passcode, verification code, or password to the Agent; enter them yourself on the phone when needed.
