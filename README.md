# 🗣️ english-skill — Speak English (and learn Spanish at the same time) with AI

A set of **AI skills / prompts** that turn any topic or news story into a short,
speaking-focused study card. They work with **Claude Code, GitHub Copilot, ChatGPT, Gemini,
Codex** and any chat assistant that accepts instructions.

Ask for *"SpaceX in basic English"* and you get:

1. 📖 An **80-word text** in English, written for your level (A1, B1 or C1). Want more? Ask for
   **more words**.
2. 🌎 A **Google Translate link** (English → Spanish) that already contains the text, so you can
   **listen** to it in English and in Spanish with one click.
3. 🗝️ **Key words** with pronunciation and their Spanish translation.
4. 🗣️ **Questions to answer out loud**, with an example answer in English *and* Spanish.
5. 📝 A **study routine**: listen 5 times, read out loud 5 times, write a summary in your notebook.

You can also send back your summary or your spoken answers (typed or dictated) and the
assistant corrects them.

---

## Contents

- [Why this method](#-why-this-method)
- [The three levels](#-the-three-levels)
- [Installation](#-installation)
  - [Claude Code](#claude-code)
  - [GitHub Copilot](#github-copilot)
  - [ChatGPT](#chatgpt)
  - [Gemini](#gemini)
  - [OpenAI Codex](#openai-codex)
  - [Any other AI chat](#any-other-ai-chat)
- [Usage](#-usage)
- [Asking for more words](#-asking-for-more-words)
- [Example output](#-example-output)
- [The study routine, explained](#-the-study-routine-explained)
- [Customizing](#-customizing)
- [Repository structure](#-repository-structure)
- [Uninstall](#-uninstall)
- [FAQ](#-faq)
- [License](#-license)

---

## 💡 Why this method

Most people learn to *read* English but freeze when they have to *speak*. This skill is built
around **input you can hear + output you have to say**:

| Step | Skill it trains |
|---|---|
| Short text (80 words) on a topic **you** care about | Reading, motivation |
| Listening to the audio 5× | Listening, rhythm, pronunciation model |
| Reading out loud 5× | Speaking fluency, mouth "muscle memory" |
| Answering questions out loud | Real speaking, building sentences on your own |
| Writing a summary in a notebook | Memory, active vocabulary |
| Getting corrections from the AI | Fixing mistakes before they become habits |

**Spanish comes for free:** the Google Translate link shows the same text in Spanish, with
audio. Because you already understand the content in English, the Spanish version is easy to
follow, and every key word comes with its Spanish translation.

---

## 🎚️ The three levels

| Skill | CEFR level | Who it is for | What the text looks like |
|---|---|---|---|
| `english-a1` | **A1 – Basic** | Beginners | Short sentences (5–10 words), present simple, the 1,000 most common words. |
| `english-b1` | **B1 – Intermediate** | You understand simple texts and want to speak more naturally | Past, present perfect, connectors (`however`, `although`), common phrasal verbs. |
| `english-c1` | **C1 – Advanced** | You want to sound fluent and precise | Magazine-style English: strong verbs, collocations, idioms, complex grammar. |

Not sure about your level? Start with **A1**. If it feels too easy, move up.

---

## 📦 Installation

Every option starts from the same three files in [`skills/`](skills/). The
[`install.sh`](install.sh) script (macOS / Linux / WSL / Git Bash) converts them to the format
each tool expects. **By default every install is global**: the files go to your home folder and
the skills work in all your projects. Nothing is written into the repository.

```bash
git clone https://github.com/jamacio/english-skill.git
cd english-skill
./install.sh --help
```

| Tool | Command | Where the files go (all projects) |
|---|---|---|
| Claude Code | `./install.sh` | `~/.claude/skills/` |
| GitHub Copilot (VS Code and Copilot CLI) | `./install.sh copilot` | `~/.copilot/skills/` |
| Gemini CLI | `./install.sh gemini` | `~/.gemini/commands/` |
| OpenAI Codex | `./install.sh codex` | `~/.agents/skills/` |
| ChatGPT, Gemini web, any chat | `./install.sh export` | `~/english-skill-prompts/` (files to upload or paste) |
| Everything at once | `for t in claude copilot gemini codex export; do ./install.sh $t; done` | all of the above |

**Only one project instead?** Add `--project` and run the script from that project's folder,
using its full path. Supported for Claude Code (`./.claude/skills/`), Copilot
(`./.github/skills/`) and Gemini CLI (`./.gemini/commands/`):

```bash
cd ~/my-project
~/english-skill/install.sh copilot --project
```

The script refuses `--project` inside the `english-skill` folder itself, so the repository
never gets copies of its own files.

### Claude Code

**Option A — script:** `./install.sh` (all projects) or `./install.sh claude --project` (one project).
Commands: `/english-a1`, `/english-b1`, `/english-c1`.

**Option B — manual:** copy the three folders from `skills/` to `~/.claude/skills/` or to
`<your-project>/.claude/skills/`.

Restart Claude Code and type `/` to see the commands.

### GitHub Copilot

**VS Code (Copilot Chat) and Copilot CLI:** run `./install.sh copilot`. It copies the skills to
`~/.copilot/skills/`, the personal skills folder Copilot reads in **every workspace**. Restart
VS Code, then in Copilot Chat type `/english-a1 SpaceX`, or ask in plain words
(`talk about SpaceX in basic English`).

Manual alternative: copy the three folders from `skills/` to `~/.copilot/skills/` (all projects)
or to `<your-project>/.github/skills/` (one project).

> Copilot in VS Code also reads `~/.claude/skills/`. If you installed for Claude Code too, you
> may see each skill twice; uninstall one of them if that bothers you.

**Copilot on the web (github.com/copilot) or in Microsoft Copilot:** use
[Any other AI chat](#any-other-ai-chat).

### ChatGPT

Run `./install.sh export` (or download the files from `skills/`; the header block at the top
can stay). Then choose one way:

**Option A — a Custom GPT (best for daily use):**

1. Go to **Explore GPTs → Create → Configure**.
2. Name: `English A1 Coach` (one GPT per level, or upload all three files to one GPT).
3. **Knowledge:** upload `english-a1.md` (and/or `english-b1.md`, `english-c1.md`).
4. **Instructions:** paste this:

   ```text
   You are an English speaking coach. Follow the uploaded file english-a1.md exactly
   for every message: same rules, same output format, same Google Translate link.
   If several level files are uploaded, use the level the user asks for
   (basic = A1, intermediate = B1, advanced = C1); default to A1.
   ```

5. **Capabilities:** turn on **Web Search** (for real news) and **Code Interpreter** (for exact
   word counts and correct links).
6. Save, then type `SpaceX` or `talk about SpaceX in basic English`.

> The files are longer than the 8,000-character limit of the Instructions box, which is why
> they go in **Knowledge**.

**Option B — a ChatGPT Project:** create a project, add `english-a1.md` to the project
files, and put the instructions above in the project instructions.

**Option C — one chat:** attach `english-a1.md` (or paste its content) as the first message,
then send your topic.

### Gemini

**Gemini CLI:** `./install.sh gemini` creates `/english-a1`, `/english-b1` and `/english-c1`
commands. Usage: `/english-a1 SpaceX`.

**Gemini web app (Gems):**

1. Open **Gem manager → New Gem**.
2. Name: `English A1 Coach`.
3. **Instructions:** paste the full content of `~/english-skill-prompts/english-a1.md`
   (or attach it as a knowledge file).
4. Save, then type your topic.

### OpenAI Codex

`./install.sh codex` copies the skills to `~/.agents/skills/` (all projects). Restart Codex and ask in plain
words, e.g. `talk about SpaceX in basic English`.

### Any other AI chat

Works in any assistant that follows instructions (Microsoft Copilot, Cursor, Windsurf,
Perplexity, DeepSeek, Le Chat, local models…):

1. Open [`skills/english-a1/SKILL.md`](skills/english-a1/SKILL.md) (or B1 / C1), or run
   `./install.sh export`.
2. Paste the content (or attach the file) at the start of a new chat.
3. Send your topic, e.g. `SpaceX`.

For editors with rule files (e.g. Cursor `.cursor/rules/`), you can save the file there.

---

## 🚀 Usage

### Commands (Claude Code, Copilot, Gemini CLI)

```text
/english-a1 SpaceX
/english-b1 news about the World Cup
/english-c1 https://example.com/some-article
/english-a1 coffee, 120 words
```

### Plain language (every tool, any language)

Mention the topic and the level:

| You type | Level |
|---|---|
| `talk about SpaceX in basic English` | A1 |
| `fale sobre SpaceX inglês básico` | A1 |
| `notícia sobre a NASA em inglês intermediário` | B1 |
| `latest news about AI, advanced English` | C1 |
| `texto em inglês C1 sobre economia` | C1 |

### What you can send as the topic

| Input | What happens |
|---|---|
| **A topic** – `SpaceX`, `football`, `coffee` | A text about the topic. |
| **"News" + topic** – `news about SpaceX` | If the assistant can search the web, it looks up the **latest news** and adds the source link and date. Without web access, it says so and writes a general text. |
| **A link** to an article | The assistant reads it (if it can open links) and retells it at your level. |
| **Pasted text** (a news article, an email, a post) | Retold at your level. |
| **Nothing** – `surprise me` | The assistant picks an interesting topic. |

### After the card

- **Send your summary or answers** (typed, or dictated with your phone/computer voice input) to
  get corrections, explanations and a pronunciation tip.
- Ask for **"another one"**, **"harder"** or **"easier"** to keep going.

---

## ➕ Asking for more words

The default text has **80 words**. Change it at any time, in English, Portuguese or Spanish:

| You say | Result |
|---|---|
| `120 words` · `150 palavras` · `200 palabras` | The card is written with that many words (40 to 400). The new length is kept for the next cards. |
| `more words` · `longer` · `mais palavras` · `texto maior` · `más palabras` | Same topic, **+40 words**, with new information and a new link. |
| `+60` | Same topic, +60 words. |
| `shorter` · `menos palavras` · `-20` | Same topic, 20 words fewer (minimum 40). |
| `more vocabulary` · `mais vocabulário` · `más vocabulario` | Same text, plus a table of **6 more** words or expressions from it. |

You can also say it in the first message: `/english-b1 SpaceX, 150 words`.

Every card ends with a reminder:
*➕ Want more? Say **more words** (longer text, +40), a number like **150 words**, or
**more vocabulary**.*

> Above 400 words the Google Translate link becomes too long, so the assistant offers to
> split the text into two cards.

---

## 🧾 Example output

Prompt: `fale sobre SpaceX inglês básico`

> # 🚀 SpaceX — English A1
>
> ## 📖 Text (80 words)
>
> SpaceX is an American company. It makes rockets and spaceships. Elon Musk started the company in 2002. Its big rocket is called Falcon 9. This rocket can fly to space and come back to Earth. Then the company can use it again. This saves a lot of money. SpaceX also takes astronauts to the space station. Now the company is building Starship, a very big new rocket. One day, it wants to take people to the Moon and to Mars.
>
> ## 🌎 English → Spanish
>
> 👉 [Open in Google Translate (with audio)](https://translate.google.com/?sl=en&tl=es&text=SpaceX%20is%20an%20American%20company.%20It%20makes%20rockets%20and%20spaceships.%20Elon%20Musk%20started%20the%20company%20in%202002.%20Its%20big%20rocket%20is%20called%20Falcon%209.%20This%20rocket%20can%20fly%20to%20space%20and%20come%20back%20to%20Earth.%20Then%20the%20company%20can%20use%20it%20again.%20This%20saves%20a%20lot%20of%20money.%20SpaceX%20also%20takes%20astronauts%20to%20the%20space%20station.%20Now%20the%20company%20is%20building%20Starship%2C%20a%20very%20big%20new%20rocket.%20One%20day%2C%20it%20wants%20to%20take%20people%20to%20the%20Moon%20and%20to%20Mars.&op=translate)
>
> Click 🔊 on the English side and on the Spanish side.
>
> ## 🗝️ Key words
>
> | English | Say it like | Español |
> |---|---|---|
> | rocket | RAH-kit /ˈrɑː.kɪt/ | cohete |
> | company | KUM-pa-nee /ˈkʌm.pə.ni/ | empresa |
> | space | SPAYS /speɪs/ | espacio |
> | again | a-GEN /əˈɡen/ | otra vez |
> | money | MUH-nee /ˈmʌn.i/ | dinero |
> | building | BIL-ding /ˈbɪl.dɪŋ/ | construyendo |
>
> ## 🗣️ Speak now (out loud!)
>
> 1. What does SpaceX make?
> 2. What is the name of the big new rocket?
> 3. Do you want to go to space? Why?
>
> 💡 Example answer: "SpaceX makes rockets and spaceships."
> 🇪🇸 Now answer question 1 in Spanish: "SpaceX fabrica cohetes y naves espaciales."
>
> ## 📝 Study routine
>
> - 🎧 Listen to the audio **5 times** (Google Translate 🔊 — English, then Spanish).
> - 📖 Read the text **out loud 5 times**.
> - ✍️ Write a **summary in your notebook** (2–3 short sentences in English).
> - 🎙️ Optional: send me your summary or your spoken answers (type or dictate) and I will correct them.
>
> ➕ Want more? Say **more words** (longer text, +40), a number like **150 words**, or **more vocabulary**.

The same topic at **B1** and **C1** is shown at the end of
[`skills/english-b1/SKILL.md`](skills/english-b1/SKILL.md) and
[`skills/english-c1/SKILL.md`](skills/english-c1/SKILL.md).

### About the Google Translate link

The link has this shape:

```text
https://translate.google.com/?sl=en&tl=es&text=<the text, URL-encoded>&op=translate
```

- `sl=en` → source language English, `tl=es` → target language Spanish.
- `text=` holds the whole English text, so you don't need to copy and paste anything.
- On the page, click the **🔊 speaker icon** under each side to hear English and Spanish.
  On a phone, the Google Translate app opens the same link.

---

## 📝 The study routine, explained

Do this for every card. It takes about **15–20 minutes**.

1. **🎧 Listen 5 times.** Open the Google Translate link and play the English audio 5 times.
   The first times, just listen. Then follow the text with your eyes. After that, play the
   Spanish audio too and notice the similar words (*company → compañía*, *astronaut →
   astronauta*).
2. **📖 Read out loud 5 times.** Out loud, not in your head. Copy the rhythm of the audio
   (this is called *shadowing*). Each time, try to read a little faster and more smoothly.
3. **✍️ Write a summary in your notebook.** Close the text and write, by hand, a short summary
   in English (2–3 sentences at A1, 3–4 at B1, 4–5 at C1). Add the key words with the Spanish
   translation. Writing by hand helps you remember.
4. **🗣️ Answer the questions out loud.** Then say one answer in Spanish.
5. **🎙️ (Optional) Get feedback.** Send your summary or dictate your answers to the assistant.

Tip: keep one notebook just for this, with the date and topic on each page. In a few weeks you
will have your own personal textbook, made of topics you chose.

---

## 🛠️ Customizing

Each skill is a single Markdown file in [`skills/`](skills/). Edit it, then run `install.sh`
again (or re-upload the file to your GPT / Gem).

| You want to… | Edit in each `SKILL.md` |
|---|---|
| Change the default length (80 words) | "Exactly 80 words" in section 2 |
| Change how much "more words" adds (+40) | Section 2.1 |
| Use another target language (e.g. French) | `tl=es` → `tl=fr` in section 3, and the Spanish columns/lines in section 4 |
| Use another Google domain (e.g. `translate.google.com.br`) | The link format in section 3 |
| Change the number of repetitions | The "Study routine" block in section 4 |
| Add an A2, B2 or C2 level | Copy a skill folder, rename it (`english-b2`), update `name`, `description` and the writing rules, and add it to `SKILLS=(...)` in `install.sh` |

---

## 🗂️ Repository structure

```text
english-skill/
├── skills/                  # the skills: plain Markdown, the single source for every tool
│   ├── english-a1/SKILL.md  # Basic (A1)
│   ├── english-b1/SKILL.md  # Intermediate (B1)
│   └── english-c1/SKILL.md  # Advanced (C1)
├── install.sh               # installs/converts the skills for each AI tool
├── LICENSE
└── README.md
```

The repository is tool-neutral: there are no tool-specific folders. `install.sh` creates
them only on your machine, in the place each tool expects.

---

## 🧹 Uninstall

Add `--uninstall` to the same command you used to install:

| Installed with | Remove with |
|---|---|
| `./install.sh` | `./install.sh --uninstall` |
| `./install.sh copilot` | `./install.sh copilot --uninstall` |
| `./install.sh gemini` | `./install.sh gemini --uninstall` |
| `./install.sh codex` | `./install.sh codex --uninstall` |
| `./install.sh export` | `./install.sh export --uninstall` |
| `… --project` | the same command with `--project --uninstall`, run in that project |
| ChatGPT GPT / Gemini Gem | Delete the GPT or Gem |

---

## ❓ FAQ

**The assistant didn't use the skill when I typed in plain language.**
Mention the level (`basic`, `intermediate`, `advanced`, `A1`, `B1`, `C1`, or in Portuguese
`básico`, `intermediário`, `avançado`). Or use the command directly (`/english-a1 …`).

**The news is old or generic.**
Real news needs web access. Turn on web search in your tool (e.g. *Web Search* in a Custom GPT),
or paste the article text or a link.

**The Google Translate link is broken or has a different text.**
Tools that can run code build the link with Python and get it right every time; turn on code
execution if you can (e.g. *Code Interpreter* in ChatGPT). Otherwise ask: "regenerate the link".

**Is the text always exactly 80 words?**
The target is 80 (±3), or the number you asked for. Tools that can run code count the words.

**Can I learn only English, without Spanish?**
Yes. Ignore the Spanish parts, or remove them from the `SKILL.md` (see
[Customizing](#-customizing)).

**Does `install.sh` work on Windows?**
Use WSL or Git Bash. Or install manually: copy the files as described for each tool.

---

## 📄 License

[MIT](LICENSE). Contributions are welcome: open an issue or a pull request with new levels,
target languages, tools or improvements to the prompts.
