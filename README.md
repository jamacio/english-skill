# 🗣️ english-skill

AI skills to **practice speaking English** (and learn Spanish at the same time).
Ask about any topic or news and get an 80-word text for your level (A1, B1 or C1), a Google
Translate link with audio (English → Spanish), key words, questions to answer out loud and a
study routine.

Works with Claude Code, GitHub Copilot, Gemini CLI, OpenAI Codex, and ChatGPT / any chat.

## Install

🐧 **Linux / macOS**

```bash
curl -o- https://raw.githubusercontent.com/jamacio/english-skill/main/install.sh | bash
```

```bash
wget -qO- https://raw.githubusercontent.com/jamacio/english-skill/main/install.sh | bash
```

🪟 **Windows (PowerShell)**

```powershell
irm https://raw.githubusercontent.com/jamacio/english-skill/main/install.ps1 | iex
```

Restart your AI tool after installing. Run the same command again to update.

> **ChatGPT / Gemini web / any chat:** the installer also saves `english-a1.md`, `english-b1.md`
> and `english-c1.md` in the `english-skill-prompts` folder of your user folder. Upload one to a
> Custom GPT / Gem (as a knowledge file) or attach it at the start of a chat.

## Uninstall

🐧 **Linux / macOS**

```bash
curl -o- https://raw.githubusercontent.com/jamacio/english-skill/main/uninstall.sh | bash
```

🪟 **Windows (PowerShell)**

```powershell
irm https://raw.githubusercontent.com/jamacio/english-skill/main/uninstall.ps1 | iex
```

## Usage

Use a command or just ask in plain words (any language):

```text
/english-a1 SpaceX
/english-b1 news about the World Cup
/english-c1 https://example.com/some-article
fale sobre SpaceX inglês básico
```

| Level | Command | Words to use |
|---|---|---|
| A1 – Basic | `/english-a1` | basic, básico, A1 |
| B1 – Intermediate | `/english-b1` | intermediate, intermediário, B1 |
| C1 – Advanced | `/english-c1` | advanced, avançado, C1 |

Want a longer text? Say **more words**, **150 words** or **more vocabulary**.

### Example

`fale sobre SpaceX inglês básico`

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
> ## 🗝️ Key words
>
> | English | Say it like (EN) | Español | Say it like (ES) |
> |---|---|---|---|
> | rocket | RAH-kit /ˈrɑː.kɪt/ | cohete | ko-E-te /koˈete/ |
> | company | KUM-pa-nee /ˈkʌm.pə.ni/ | empresa | em-PRE-sa /emˈpɾesa/ |
> | again | a-GEN /əˈɡen/ | otra vez | O-tra BES /ˈotɾa ˈβes/ |
>
> ## 🗣️ Speak now (out loud!)
>
> 1. What does SpaceX make?
> 2. What is the name of the big new rocket?
> 3. Do you want to go to space? Why?
>
> 🇪🇸 Now answer question 1 in Spanish: "SpaceX fabrica cohetes y naves espaciales."
> 🔊 Say it like: es-PEIS-eks fa-BRI-ka ko-E-tes i NA-bes es-pa-SYA-les
>
> ## 📝 Study routine
>
> - 🎧 Listen to the audio **5 times** (Google Translate 🔊 — English, then Spanish).
> - 📖 Read the text **out loud 5 times**.
> - ✍️ Write a **summary in your notebook**.
>
> ➕ Want more? Say **more words**, a number like **150 words**, or **more vocabulary**.

## License

[MIT](LICENSE)
