# 🦞 BR-Claw — Claw Code com Suporte a Modelos Locais (Ollama)

Fork brasileiro do **Claw Code** (CLI de coding assistente) com suporte nativo a **modelos locais via Ollama**, permitindo rodar inferência 100% local sem depender de APIs externas como Anthropic ou OpenAI.

---

## ✨ O que foi modificado

Este fork adiciona as seguintes funcionalidades ao projeto original:

### 1. Suporte Multi-Provider no CLI
O CLI original (`rusty-claude-cli`) era fortemente acoplado à API da Anthropic. Refatoramos o `AnthropicRuntimeClient` para usar o `ProviderClient` genérico, permitindo alternar entre provedores sem alterar o código do runtime.

**Arquivo:** `crates/rusty-claude-cli/src/main.rs`
- `AnthropicRuntimeClient.client` agora é `api::ProviderClient` (antes era `AnthropicClient`)
- A resolução de autenticação Anthropic só ocorre quando o provider selecionado **é** Anthropic
- Detecção automática do provider baseada em variáveis de ambiente

### 2. Suporte a Ollama (OpenAI-Compatible)
O Ollama expõe uma API compatível com OpenAI no endpoint `/v1/chat/completions`. Configuramos o CLI para rotear requisições para o Ollama quando as variáveis `OPENAI_API_KEY` e `OPENAI_BASE_URL` estão definidas.

**Arquivo:** `crates/api/src/providers/mod.rs`
- Reordenação da prioridade de detecção: `OPENAI_API_KEY` → `XAI_API_KEY` → Anthropic (para que modelos desconhecidos sejam roteados para o Ollama quando configurado)

### 3. Otimizações para Modelos Locais
Modelos locais (7B-70B) não conseguem processar o system prompt gigantesco nem as dezenas de tool definitions do Claw original. Implementamos otimizações automáticas:

**Arquivo:** `crates/rusty-claude-cli/src/main.rs`
- **Tools desabilitadas** para providers locais (OpenAI-compat) — modelos pequenos não suportam function calling robusto
- **System prompt resumido** — substituído por um prompt curto e eficiente ("You are a helpful coding assistant...")
- **max_tokens reduzido para 4096** — evita timeouts e problemas de contexto em modelos locais

### 4. Fix do Spinner sobrescrevendo output
O spinner do terminal (`✨ Done`) usava `Clear(CurrentLine)` que apagava a última linha da resposta do modelo. Corrigido adicionando uma quebra de linha antes do `spinner.finish()`.

### 5. Compatibilidade Windows
Adicionados scripts `.bat` para rodar no Windows sem problemas com a variável `HOME`.

---

## 🚀 Como Usar

### Pré-requisitos

- **Rust** (toolchain estável) — [rustup.rs](https://rustup.rs)
- **Ollama** instalado e rodando — [ollama.ai](https://ollama.ai)
- Um modelo baixado no Ollama (ex: `ollama pull gpt-oss:20b`)

### Compilar

```bash
cargo build --release
```

O binário será gerado em `target/release/claw.exe` (Windows) ou `target/release/claw` (Linux/Mac).

### Rodar com Ollama (Modelo Local)

#### Windows (recomendado)
Use o script `run_claw_local.bat`:

```cmd
.\run_claw_local.bat gpt-oss:20b
```

#### Manual (qualquer OS)

```bash
export HOME=$HOME  # Linux/Mac (geralmente já definido)
export OPENAI_API_KEY=ollama
export OPENAI_BASE_URL=http://localhost:11434/v1

./target/release/claw --model gpt-oss:20b
```

### Rodar com Anthropic (API Cloud)

```cmd
.\run_claw.bat
```

Ou diretamente:

```bash
export ANTHROPIC_API_KEY=sk-ant-...
./target/release/claw
```

---

## 📁 Estrutura do Projeto

```
rust/
├── crates/
│   ├── api/                    # Camada de comunicação com provedores
│   │   └── src/
│   │       ├── client.rs       # ProviderClient (Anthropic, OpenAI, xAI)
│   │       └── providers/
│   │           ├── mod.rs      # Detecção de provider + registry de modelos
│   │           ├── anthropic.rs
│   │           └── openai_compat.rs  # Client compatível OpenAI (usado pelo Ollama)
│   ├── rusty-claude-cli/       # CLI principal
│   │   └── src/
│   │       └── main.rs         # Entry point, REPL, streaming
│   ├── runtime/                # Lógica de execução de conversas
│   ├── tools/                  # Definições de ferramentas (tools)
│   └── plugins/                # Sistema de plugins
├── run_claw.bat                # Script Windows para Anthropic
├── run_claw_local.bat          # Script Windows para Ollama
└── README.md                   # Esta documentação
```

---

## 🔧 Arquitetura das Mudanças

```
┌─────────────────┐
│   CLI (main.rs)  │
│                  │
│ AnthropicRuntime │──▶ ProviderClient (enum)
│    Client        │         │
└──────────────────┘         ├──▶ Anthropic  (API cloud)
                             ├──▶ OpenAI     (API cloud ou Ollama local)
                             └──▶ xAI        (API cloud)
```

**Fluxo de detecção do provider:**
1. Modelo está no `MODEL_REGISTRY`? → usa o provider mapeado
2. `OPENAI_API_KEY` definida? → usa OpenAI-compat (Ollama)
3. `XAI_API_KEY` definida? → usa xAI
4. Auth Anthropic salva? → usa Anthropic
5. Fallback → Anthropic

---

## 📝 Arquivos Modificados (vs. Original)

| Arquivo | Mudança |
|---------|---------|
| `crates/rusty-claude-cli/src/main.rs` | `client` refatorado para `ProviderClient`; auth lazy; tools/prompt otimizados para local; fix spinner |
| `crates/api/src/providers/mod.rs` | Reordenação de prioridade na detecção de provider |
| `run_claw.bat` | **[NOVO]** Script Windows para rodar com Anthropic |
| `run_claw_local.bat` | **[NOVO]** Script Windows para rodar com Ollama |

---

## 🤝 Créditos

- Projeto original: [Claw Code](https://github.com/anthropics/claude-code) by Anthropic
- Fork e adaptações: [@vocenaotemdesculpa-rf](https://github.com/vocenaotemdesculpa-rf)

---

## 📄 Licença

Este projeto mantém a mesma licença do projeto original. Consulte o arquivo `LICENSE` para detalhes.
