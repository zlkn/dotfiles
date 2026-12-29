---
name: claude
description: Запуск Claude Code CLI (`claude -p`) как headless-субагента для код-ревью, ревью MR/PR, второго мнения, архитектурного анализа или делегирования задач. Используй, когда пользователь просит передать задачу/MR в Claude, получить второе мнение от Claude или запустить Claude Code.
compatibility: Requires `claude` CLI installed and authenticated in the environment.
---

# Claude Code Subagent (`claude -p`)

Запускай официальный немодифицированный бинарник `claude` в неинтерактивном print-режиме (`-p`).

## Базовые правила безопасности

1. **По умолчанию — read-only (`--permission-mode plan`)** для ревью, анализа и второго мнения. Режим правок (`acceptEdits`) используй только если пользователь явно попросил делегировать редактирование файлов Claude.
2. **Не зависай на запросах разрешений и stdin:** всегда передавай `--permission-prompts none` и `< /dev/null` (если промпт не подаётся через stdin).
3. **Ставь жёсткие предохранители:** внешний `timeout` (например `300s`) и `--max-budget-usd` (по умолчанию `2` для ревью, `5` для глубокого анализа/правок, если пользователь не указал иное).
4. **Рабочая директория:** запускай команду из корня целевого репозитория (`cd <repo> && ...`) или добавляй каталоги через `--add-dir <dir>`.
5. **Не пихай огромные diff'ы в аргументы CLI:** либо дай Claude прочитать файлы/выполнить `git diff` / `glab` самостоятельно, либо передавай промпт через stdin (`<<'EOF'`).

## Типовые сценарии

### 1. Код-ревью / ревью MR (read-only, по умолчанию)

```bash
cd /path/to/repo && timeout 300 claude -p \
  --permission-mode plan \
  --permission-prompts none \
  --max-budget-usd 2 \
  --effort high \
  --no-session-persistence \
  --append-system-prompt "Ты проводишь строгое код-ревью. Указывай конкретные файлы и строки, разделяй критические проблемы, риски и мелкие замечания." \
  "Проведи ревью MR !8540 (или текущих изменений ветки относительно main). Проверь логику, edge-cases, безопасность и потенциальные регрессии." \
  < /dev/null
```

Если для ревью нужны команды вроде `git diff` / `glab`, можно явно разрешить безопасные read-only инструменты:

```bash
cd /path/to/repo && timeout 300 claude -p \
  --permission-mode plan \
  --permission-prompts none \
  --allowed-tools "Read,Grep,Glob,Bash(git diff*),Bash(git log*),Bash(git status*),Bash(glab mr view*),Bash(glab mr diff*),Bash(glab api*)" \
  --max-budget-usd 2 \
  --no-session-persistence \
  "Сделай ревью MR !8540 в текущем репозитории." \
  < /dev/null
```

### 2. Передача длинного контекста или diff через stdin

```bash
timeout 300 claude -p \
  --permission-mode plan \
  --permission-prompts none \
  --max-budget-usd 2 \
  --no-session-persistence <<'EOF'
Сделай второе мнение по следующему плану/diff:
<контекст>
EOF
```

### 3. Многоходовая сессия (JSON + `--resume`)

Если нужно иметь возможность задать Claude уточняющий вопрос в том же контексте, убери `--no-session-persistence` и используй `--output-format json` (в ответе придёт `session_id`):

```bash
# Первый вызов
timeout 300 claude -p \
  --permission-mode plan \
  --permission-prompts none \
  --max-budget-usd 2 \
  --output-format json \
  "Проанализируй архитектуру модуля auth." \
  < /dev/null

# Продолжение по session_id
timeout 300 claude -p \
  --resume "<session_id>" \
  --permission-mode plan \
  --permission-prompts none \
  --max-budget-usd 2 \
  "Подробнее разбери риск #2 и предложи патч." \
  < /dev/null
```

### 4. Делегирование правок (только по явному запросу пользователя)

```bash
cd /path/to/repo && timeout 600 claude -p \
  --permission-mode acceptEdits \
  --permission-prompts none \
  --max-budget-usd 5 \
  --effort high \
  "Реализуй задачу: <описание>. После правок прогони релевантные тесты." \
  < /dev/null
```

## Полезные флаги `claude`

| Флаг | Назначение |
|---|---|
| `-p, --print` | Неинтерактивный режим: вывести ответ и завершиться |
| `--permission-mode <mode>` | `plan` (read-only), `acceptEdits`, `dontAsk`, `auto` |
| `--permission-prompts none` | Автоотказ на любые интерактивные промпты разрешений в `-p` |
| `--model <alias\|id>` | Модель: `opus`, `sonnet` или полное имя модели |
| `--effort <level>` | Глубина рассуждений: `low`, `medium`, `high`, `xhigh`, `max` |
| `--max-budget-usd <N>` | Жёсткий лимит расходов в USD на вызов |
| `--allowed-tools <list>` | Явный белый список инструментов (например `Read,Grep,Glob,Bash(git *)`) |
| `--add-dir <dir...>` | Дополнительные директории с доступом |
| `--output-format <fmt>` | `text` (по умолчанию), `json`, `stream-json` |
| `--json-schema <schema>` | Валидация структурированного JSON-ответа |
| `--no-session-persistence` | Не сохранять разовую сессию на диск |
| `-r, --resume <id>` | Продолжить ранее созданную сессию |
| `--bare` | Минимальный режим (без hooks/LSP/CLAUDE.md; требует `ANTHROPIC_API_KEY` или Bedrock/Vertex) |

## Обработка результата

- Проверяй код возврата команды и stderr. При таймауте (`exit 124`) или исчерпании бюджета сообщи пользователю, что было получено частично, и предложи сузить скоуп или увеличить лимит.
- Перед тем как пересказывать результат пользователю, критически проверь ключевые замечания Claude по реальному коду (не принимай галлюцинации на веру).
