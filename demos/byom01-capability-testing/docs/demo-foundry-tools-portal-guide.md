# Demo script: Foundry Tools (short)

## 1. Read the PDF

1. Open **https://ai.azure.com** → byom01 project → **Build** → **Models** → **AI services** → **Content Understanding Playground**
2. Analyzer: **Layout**
3. Upload the PDF (download link):

```text
https://assets.publishing.service.gov.uk/media/5e55205d86650c10e8754e54/English_proficiency_of_EAL_pupils.pdf
```

4. **Run** → scroll to a table

> Say: "No LLM. Headings and tables come out ready for search."

## 2. Mask personal details

1. **AI services** → **Azure-Language-Text-PII redaction**
2. Language: **French**
3. Paste:

```text
Madame, Monsieur,
Je m'appelle Camille Durand et nous allons nous installer en Angleterre en janvier avec mon fils Lucas, âgé de 9 ans. Je souhaiterais connaître la procédure d'inscription à l'école primaire et savoir quel accompagnement est prévu pour les élèves qui apprennent l'anglais. Lucas bénéficie actuellement d'un soutien pour la dyslexie.
Mon enfant comprend des consignes simples en anglais, mais a besoin d'aide pour participer aux activités en classe. De quel soutien linguistique un enfant à ce stade a-t-il généralement besoin ?
Vous pouvez me joindre au 06 12 34 56 78 ou par courriel à camille.durand@example.fr. Notre adresse actuelle est 12 rue des Lilas, 69003 Lyon.
Je vous remercie par avance de votre aide.
Cordialement,
Camille Durand
```

4. **Run** → copy the masked text

> Say: "Mask personal details first, before anything else sees them."

## 3. Translate

1. **AI services** → **Azure Translator – Text Translation**
2. Model: **Azure-MT** · From: **auto-detect** · To: **English**
3. Paste the masked text from step 2 → **Translate**

> Say: "Not an LLM. It detected French itself, and the masks survive."

## 4. Same thing in code

1. Open `notebooks/demo-foundry-tools.ipynb`
2. **Run All**
3. Scroll through sections 1–5

> Say: "Same settings, now chained and repeatable. Steps 1–4 use non-LLM tools. Step 5 uses our configured Foundry LLM to answer the parent's language-support question from the report."

## 5. Answer the parent's question

1. Step 5 calls the Foundry model through the existing APIM Chat Completions route
   using `APIM_*` settings from notebook 05b, not the Foundry project endpoint.
   It prefers a configured API key; otherwise it uses Microsoft Entra ID.
2. Read the brief answer about general English-language support for a child who
   understands simple instructions but needs help participating in class.
3. Check its supporting quote against the report's proficiency descriptions.
   The answer is general information, not an individual assessment or dyslexia advice.
4. Model usage is charged. Run with `USE_CACHED = False` after changing the letter
   or prompt; `USE_CACHED = True` then replays the saved answer without another call.
