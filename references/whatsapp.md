# WhatsApp como fonte de contexto

Muito do que a pessoa combina, decide e promete acontece no WhatsApp e some no meio das mensagens. Esta referência diz como o agente traz essas conversas para o vault sem virar um espelho do celular dela.

## Regras que não mudam

1. **Só conversa autorizada.** A lista mora em `00-Sistema/WhatsApp.md` e é ela quem decide. Conversa fora da lista não é lida, nem para "dar uma olhada". Para pôr ou tirar uma conversa, ela pede ao agente ou edita a lista.
2. **Só leitura.** O agente nunca manda, responde, apaga ou marca mensagem como lida.
3. **Só caminho oficial e local.** Exportação de conversa pelo próprio WhatsApp, ou leitura do banco do WhatsApp Desktop que já está no computador dela. **Nunca** biblioteca ou servidor que se conecta ao WhatsApp Web como se fosse um aparelho (whatsmeow, Baileys, whatsapp-web.js, os "WhatsApp MCP" que usam essas bibliotecas): viola os termos do WhatsApp, pode bloquear o número e entrega todas as mensagens a código de terceiro.
4. **Mensagem é a palavra de quem mandou.** Atribuir sempre ao autor. O que outra pessoa escreveu não é fato nem decisão da dona; vira afirmação atribuída ("segundo a Ana, ..."), e o que pede confirmação dela entra como proposta.
5. **Dado que não entra.** Antes de gravar, trocar por `[removido]`: código de verificação, senha, número de documento e de cartão, dado bancário e telefone. O que mais ela tiver marcado como fora no `CLAUDE.md` também.
6. **Contato não vira nota sozinho.** Quem aparece numa conversa só ganha nota em `30-Pessoas/` se já estiver na lista da entrevista ou se aparecer de novo com contexto. Telefone de ninguém vai para nota de pessoa.

## Consentimento, antes de tudo

Na montagem, antes da primeira leitura, dizer à pessoa em uma frase o que vai acontecer: o agente vai ler as conversas que ela escolher, que contêm mensagens de outras pessoas, e o que ele ler passa pelo Claude para ser organizado. Seguir só com o "pode" dela. Sugerir começar com três a dez conversas, as que mais carregam combinado e decisão (a conversa com ela mesma, trabalho, família próxima, escola, prestadores), e deixar fora grupo grande, conversa íntima e conversa com dado de saúde de terceiros, a não ser que ela insista.

## Os dois modos

| | Modo `mac` | Modo `exportacao` |
|---|---|---|
| Onde funciona | Mac com o WhatsApp Desktop instalado e sincronizado | Qualquer sistema (Windows, Mac, só celular) |
| Como lê | Script local, só leitura, sobre uma cópia temporária do banco do app | Arquivo `.txt` que ela exporta pelo celular |
| Rotina diária | Automática: o `/bom-dia` traz as mensagens novas das conversas autorizadas | Manual: ela exporta quando quiser atualizar uma conversa |
| Esforço dela | Zero depois da montagem | Exportar e jogar o arquivo na pasta |

No Windows, o banco do WhatsApp Desktop é cifrado, então lá só existe o modo `exportacao`.

## Modo `mac`

### Preparar

1. O WhatsApp Desktop precisa estar instalado (App Store ou whatsapp.com/download), conectado ao celular e com o histórico sincronizado. Conversa antiga que o app do Mac não baixou também não aparece para o script.
2. O banco fica em `~/Library/Group Containers/group.net.whatsapp.WhatsApp.shared/ChatStorage.sqlite`. O macOS protege essa pasta: na primeira leitura ele pede permissão ("quer acessar dados de outros apps"), e a pessoa aceita. Se o script disser que a leitura foi negada, ela liga o app que roda o Claude Code (o app Claude, ou o Terminal) em **Ajustes do Sistema → Privacidade e Segurança → Acesso Total ao Disco**, fecha e abre o app de novo.
3. O script não altera nada: copia o banco para uma pasta temporária, lê a cópia e apaga a cópia ao terminar.

### Comandos

```bash
S=~/.claude/skills/second-brain/assets/scripts/whatsapp-mac.sh

bash $S checar                               # confere acesso e formato do banco
bash $S listar 30                            # conversas com mensagem nos últimos 30 dias: id, nome, tipo, última mensagem
bash $S exportar 123 2026-12-01 2026-12-08   # mensagens da conversa 123 entre as duas datas (inclusive), em JSON
```

`listar` mostra só nome, tipo e data, nunca conteúdo: é com ela que a pessoa escolhe as conversas. O `id` é o número interno da conversa no app do Mac e vai para a lista de autorizadas junto com o nome. Se ela reinstalar o WhatsApp Desktop, os ids mudam: rodar `listar` de novo e atualizar a lista pelo nome.

`exportar` devolve uma lista JSON, uma mensagem por item, em ordem: `data` (AAAA-MM-DD), `hora` (HH:MM, fuso do Mac), `autor` (`eu`, o nome do contato ou do participante do grupo, ou `participante` quando o app não guarda o nome) e `texto`. Mensagem sem texto (foto, áudio, figurinha, aviso do grupo) vem como `[mídia ou mensagem sem texto]`; a legenda de foto, quando existe, vem no texto.

O formato do banco não é documentado pelo WhatsApp e pode mudar numa atualização do app. Se `checar` reclamar do formato, não adivinhar: avisar a pessoa e cair no modo `exportacao` até a skill ser corrigida.

## Modo `exportacao`

1. No celular, abrir a conversa, tocar no nome dela (ou nos três pontinhos, no Android), **Mais → Exportar conversa → Sem mídia**.
2. Salvar o arquivo no computador, numa pasta fora do vault (Downloads serve), e dizer ao agente onde está. Se vier `.zip`, o agente extrai o `.txt`.
3. O agente lê o `.txt`, pega só o período combinado e grava as notas do dia como no modo `mac`. O arquivo exportado inteiro não entra no vault: o registro são as notas do dia.

Formatos que aparecem no `.txt`:

- iPhone: `[09/12/2026, 14:03:22] Ana: texto`
- Android: `09/12/2026 14:03 - Ana: texto`

Linha que não começa com data é continuação da mensagem anterior. Mensagem de sistema (criptografia, "fulano entrou") é ignorada. `<Mídia oculta>` e `<arquivo de mídia oculto>` viram `[mídia ou mensagem sem texto]`. O nome do autor é o que estava salvo no celular dela; `eu` é ela, identificada pelo nome que aparece nas mensagens que ela mandou (perguntar se não for óbvio).

## A nota do dia

Uma nota por conversa por dia com mensagem, em `00-Diario/WhatsApp/AAAA-MM-DD <Nome da conversa>.md`. É registro de máquina: criada uma vez, sem resumo, e depois só ganha `processado:`.

```yaml
---
tipo: whatsapp
origem: mac              # mac | exportacao
conversa: "<nome da conversa>"
conversa_id: 123         # só no modo mac
data: AAAA-MM-DD
participantes:
  - "[[Nome como está em 30-Pessoas]]"
fonte: "WhatsApp, conversa <nome>, AAAA-MM-DD"
processado:
---
```

Corpo: uma linha por mensagem, na ordem, com a palavra de quem mandou intacta (fora o que a regra 5 manda remover):

```
**14:03 · Ana:** chego às 18h, pode ser?
**14:05 · eu:** pode, deixo a chave na portaria
**14:20 · Ana:** [mídia ou mensagem sem texto]
```

Mensagem com várias linhas mantém as quebras, com as linhas seguintes recuadas por dois espaços. Várias `[mídia ou mensagem sem texto]` seguidas do mesmo autor viram uma linha com a contagem (`[3 mídias ou mensagens sem texto]`).

## Como a rotina busca

A cada `/bom-dia`, para cada conversa autorizada:

1. Achar a data da última nota daquela conversa em `00-Diario/WhatsApp/`. Sem nota ainda, começar pela data de autorização registrada em `00-Sistema/WhatsApp.md`, no máximo duas semanas para trás.
2. Trazer do dia seguinte a essa data **até ontem**. O dia de hoje fica para amanhã, porque nota de dia é fechada e não volta a ser editada. Se a pessoa pedir "o que chegou hoje no WhatsApp", ler na hora, responder, e gravar só o que ela quiser guardar como captura na `00-Inbox/`.
3. Gravar uma nota por dia com mensagem. Dia sem mensagem não gera nota. Nota que já existe (mesma conversa, mesma data) é pulada.
4. Processar como qualquer captura, pelo `Protocolo-de-Notas.md`. Em conversa movimentada, ler buscando o que importa à dona: combinado, data, pedido para ela, decisão, promessa dela, dúvida em aberto. O resto fica só no registro do dia, sem virar nota.

No modo `exportacao`, a rotina não busca nada: só avisa no resumo quais conversas autorizadas estão sem atualização há mais de sete dias, para ela exportar quando quiser.
