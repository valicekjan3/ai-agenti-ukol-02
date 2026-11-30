# Úkol 2: No-code AI agent v n8n (databáze + nástroje + LLM)

**Zadání:** Navrhni a vytvoř agenta v no-code platformě (n8n nebo LangFlow), který pracuje s databází, používá nástroje a odpovídá na dotazy přes LLM. **Odevzdává se:** JSON soubor s definicí workflow.

**Odevzdávaný soubor:** [`workflows/agent_dilna.json`](workflows/agent_dilna.json), export přímo z n8n 2.49.9.

## Co agent dělá

„Agent dílny“ odpovídá v chatu na dotazy technologa k materiálům a zakázkám řezání abrazivním vodním paprskem (AWJ): co je ve výrobě, z jakého materiálu, jak dlouho bude trvat řez, kolik abraziva se spotřebuje a podobně.

```
Chat (hosted chat / webhook)
   │
   ▼
AI Agent (n8n Tools Agent, systémová zpráva se schématem DB)
   ├─ Chat Model ........ Ollama (qwen3.5:4b, lokálně na hostiteli)
   ├─ Memory ............ Simple Memory, posledních 10 výměn na session
   └─ Tools
       ├─ databaze ...... Postgres „Execute Query“, SQL generuje agent přes $fromAI()
       ├─ Calculator .... výpočty (čas řezu, spotřeba abraziva)
       └─ Wikipedia ..... vysvětlení obecných pojmů
```

## Databáze `dilna` (Postgres 16)

| Tabulka | Obsah |
|---|---|
| `materialy` | 10 materiálů (kov, polymer, keramika, kompozit, kámen), hustota, recyklovatelnost. Orientační tabulkové hodnoty pro demonstraci. |
| `zakazky_awj` | 8 fiktivních zakázek: materiál, tloušťka, délka řezu, posuv, tlak, průtok abraziva, stav, datum |

Schéma a data: [`db/init/01_schema_data.sql`](db/init/01_schema_data.sql).

**Bezpečnost:** agent se připojuje rolí `agent_ro` ([`db/init/02_agent_ro.sh`](db/init/02_agent_ro.sh)), která smí jen `SELECT`, každá transakce je pouze pro čtení a dotaz má limit 5 s. I kdyby model vygeneroval `DELETE`, databáze ho odmítne (ověřeno: „cannot execute DELETE in a read-only transaction“). Hesla jsou jen v `.env` (není v gitu), exportovaný JSON obsahuje jen odkazy na přístupové údaje.

## Spuštění

Předpoklady: Docker Desktop nebo Podman, Ollama s modelem `qwen3.5:4b-q4_K_M` (`ollama pull qwen3.5:4b-q4_K_M`, nebo změň model v uzlu Ollama Chat Model).

**macOS:** stejné kroky; s Podmanem spouštěj `podman compose -p ukol02 up -d` a v credentials Ollama použij Base URL `http://host.containers.internal:11434` (s Docker Desktop zůstává `host.docker.internal`).

1. `cp .env.example .env` a vyplň hesla a klíč.
2. `docker compose -p ukol02 up -d`
3. Otevři http://localhost:5678 a založ účet vlastníka (nebo použij ten z `.env`).
4. Vytvoř dva credentials:
   - **Ollama**: Base URL `http://host.docker.internal:11434`
   - **Postgres**: host `db`, port 5432, databáze `dilna`, uživatel `agent_ro`, heslo `AGENT_RO_PASSWORD` z `.env`
5. Workflows → Import from File → `workflows/agent_dilna.json`, v uzlech vyber credentials, ulož a publikuj.
6. Otevři chat (tlačítko Chat v editoru nebo veřejná URL Chat Triggeru).

Alternativa přes CLI: `docker compose -p ukol02 exec n8n n8n import:workflow --input=/workflows/agent_dilna.json` a pak `n8n publish:workflow --id=ukol02AgentDilna`.

## Ověření (30. 11. 2026, n8n 2.49.9, Ollama qwen3.5:4b na CPU)

| Dotaz | Odpověď agenta | Kontrola |
|---|---|---|
| Které zakázky jsou ve výrobě, z jakého materiálu a jak dlouho bude trvat řez? | Z-2026-003 titan Grade 5, 26,67 min; Z-2026-007 CFRP, 25,83 min | 3,20 × 1000 / 120 = 26,67; 7,75 × 1000 / 300 = 25,83 ✔. V přehledu běhu: 3× model, 2× Calculator. Doba 1 min 41 s. |
| Kolik zakázek je z kovových materiálů a jaká je celková délka řezu? | 5 zakázek, 36,50 m | Vlastní SQL dotaz: 5, 36,50 ✔. Agent poslal `SELECT COUNT(z.id), SUM(z.delka_rezu_m) … JOIN materialy … WHERE m.kategorie = 'kov'` (z logu Postgresu). Doba 59 s. |

| Co je AWJ řezání a kolik zakázek je v reklamaci? (chat v UI) | 1 zakázka v reklamaci ✔; definici AWJ si ale model **vymyslel** | Opraveno: systémová zpráva teď vyžaduje pro obecné pojmy nástroj Wikipedia. |
| Co je AWJ řezání? (po opravě) | abrasive water jet, řez proudem vody s abrazivem; tvrdé materiály, bez tepelného ovlivnění | Odpověď vychází z Wikipedie ✔. Doba 1 min 5 s. |

Omezení: malý lokální model (4B) je pomalý a u složitějších dotazů může psát chybné SQL. Pro rychlejší a spolehlivější běh stačí v uzlu modelu přepnout na OpenAI nebo Anthropic chat model, zbytek workflow zůstává stejný.
