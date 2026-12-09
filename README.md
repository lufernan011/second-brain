# Second Brain

Skill do Claude Code que instala um Second Brain: memória pessoal em Obsidian operada pelo Claude, para o trabalho e para a vida. Ele guarda reuniões, conversas do WhatsApp autorizadas, anotações, decisões e pessoas, lê tudo isso antes de responder e organiza o que chega todo dia pelo `/bom-dia`.

## Instalar

Cole o link deste repositório no Claude Code e peça: "instala essa skill".

Instruções para o Claude:

1. Clonar este repositório em `~/.claude/skills/second-brain` (no Windows, `$env:USERPROFILE\.claude\skills\second-brain`). Se a pasta já existir, rodar `git pull` dentro dela em vez de clonar.
2. Sem git na máquina: baixar o zip do repositório (botão **Code → Download ZIP** no GitHub) e extrair o conteúdo da pasta `second-brain-main/` em `~/.claude/skills/second-brain/`.
3. Conferir que existe `~/.claude/skills/second-brain/SKILL.md`.
4. Avisar a pessoa para reiniciar o Claude Code, abrir numa pasta nova e vazia (por exemplo `~/SecondBrain`) e digitar `/second-brain`.

As skills `/bom-dia` (rotina diária) e `humanizer` (filtro de escrita) são instaladas pela própria skill, no passo 7.

## WhatsApp

O WhatsApp entra só pelas conversas que a pessoa autorizar, só para leitura e só por caminho oficial e local:

- **Mac:** leitura do banco do WhatsApp Desktop que já está no computador, por `assets/scripts/whatsapp-mac.sh`, sobre uma cópia temporária. A rotina diária traz as mensagens novas sozinha.
- **Qualquer sistema:** exportação de conversa pelo celular (Exportar conversa → Sem mídia).

Nada de biblioteca não oficial de WhatsApp Web, que pode bloquear o número. Detalhes em `references/whatsapp.md`.

## Atualizar

`git pull` dentro de `~/.claude/skills/second-brain`, ou baixar o zip de novo. Para atualizar a rotina diária, copiar de novo `assets/skills/bom-dia` para `~/.claude/skills/bom-dia`.

## Origem

Adaptada da skill `brain-livup`, de Leonardo Augusto, que por sua vez deriva de `criar-second-brain`.
