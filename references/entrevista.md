# Entrevista de bootstrap

A entrevista tem três perguntas. O resto do que o agente precisa saber sobre a pessoa vem de fontes que já existem e não dependem da memória dela: as reuniões gravadas (passo 3), as conversas de WhatsApp que ela autorizar (passo 4) e o material que ela já escreveu, que a pergunta 3 localiza e o passo 8 importa.

## Como conduzir

Conversa, não formulário. Uma pergunta por vez.

**Não completar.** O que a pessoa não disse e nenhuma fonte trouxe fica em branco, ou vira `⚠️ a confirmar` no `CLAUDE.md`. Lacuna marcada é informação; lacuna preenchida por dedução é erro que vira verdade no mês seguinte.

**Anotar a palavra dela.** Frase boa sobre o próprio trabalho ou a própria rotina entra no `CLAUDE.md` em blockquote, com atribuição.

---

## Pergunta 1

> Qual é o seu nome e como você gosta de ser chamada? E, em uma frase, o que você faz hoje?

O apelido vai para o `CLAUDE.md` e para os `aliases`. A frase sobre o que ela faz entra como ela disse. Se ela comentar que a transcrição de reunião erra o nome dela, registrar junto.

## Pergunta 2

> Quem são as pessoas mais presentes no seu dia, no trabalho e fora dele? Nome, como você chama e quem é para você (chefe, colega, cliente, família, amiga).

Esta pergunta existe porque nome errado é o erro mais caro do sistema: é com esta lista que o agente reconhece quem aparece nas reuniões e no WhatsApp. Pedir de cinco a vinte pessoas; não precisa ser completa, o resto entra quando aparecer numa captura.

Para cada pessoa, uma nota em `30-Pessoas/`, só com o que ela disse:

```yaml
---
tipo: pessoa
aliases: ["<nome completo, se ela disser>", "<apelido>"]
relacao: "<o que ela disse: chefe, colega, cliente, mãe, amiga...>"
contexto: trabalho        # trabalho | pessoal | os dois
fonte: "entrevista de montagem, AAAA-MM-DD"
atualizado: AAAA-MM-DD
---
```

Corpo da nota: vazio, ou uma linha com o que ela disser na hora. Sem telefone, sem endereço, sem documento. Nome do arquivo: o nome como ela chama a pessoa no dia a dia. Dois nomes iguais: o arquivo leva o sobrenome ou a relação ("Ana (prima)") e a dúvida vira pergunta, nunca dedução.

Mostrar a lista antes de criar e corrigir o que ela apontar.

## Pergunta 3

> Onde está hoje o que você já anota e registra? Pode ser Notion, Google Docs, bloco de notas do celular, WhatsApp para você mesma, caderno, qualquer lugar.

Essa é a pergunta que dá contexto ao primeiro dia, em vez de o vault nascer vazio. Para cada lugar citado, anotar o que dá para importar e como:

| Onde | Como entra no vault |
|---|---|
| Notion | Pelo conector do Notion, se estiver ligado no Claude dela: buscar as páginas que ela indicar |
| Google Docs ou Drive | Pelo conector do Google Drive: buscar os documentos ou a pasta que ela indicar |
| WhatsApp para ela mesma ("conversa comigo") | Vira uma conversa autorizada no passo 4, como qualquer outra |
| Bloco de notas, e-mail para si mesma | Ela copia e cola na conversa, ou exporta e joga na `00-Inbox/` |
| Caderno ou papel | Foto na `00-Inbox/`, quando ela quiser; não bloqueia a montagem |
| Memória do Claude no claude.ai | Tutorial no passo 8: ela pede ao Claude do claude.ai o que ele lembra dela e ela mesma cria uma nota na inbox com o resultado. Vale para todo mundo que já usa o claude.ai, mesmo que não cite |
| Nada | O vault começa pelas reuniões e conversas dos passos 3 e 4 e cresce pela captura diária |

Se ela contar o que já tentou de organização e largou, anotar no log: diz qual atrito derruba o sistema para ela.

A importação acontece no passo 8, depois de o vault existir. Aqui só se levanta a lista.

---

## Teste de suficiência, antes de encerrar

Olhando só para o `CLAUDE.md`, o `Estado.md` e o `00-Sistema/WhatsApp.md` escritos, responder: como a pessoa gosta de ser chamada, quem são as pessoas mais próximas dela, qual ferramenta grava as reuniões dela, quais conversas do WhatsApp entram, e de onde vem o contexto do primeiro dia. Falhou alguma, voltar à fonte correspondente em vez de deduzir.
