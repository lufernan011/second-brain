#!/usr/bin/env bash
# Lê, só para leitura, conversas do WhatsApp Desktop no macOS, para o Second Brain.
#
# Uso:
#   whatsapp-mac.sh checar
#   whatsapp-mac.sh listar [dias]                       # padrão: 30
#   whatsapp-mac.sh exportar <id> <desde> [ate]         # datas AAAA-MM-DD, inclusive; ate padrão: ontem
#
# Nunca escreve no banco do WhatsApp: copia o banco (com o -wal e o -shm) para uma pasta
# temporária, lê a cópia e apaga a cópia ao sair. `listar` mostra só nome, tipo e data, nunca
# conteúdo. `exportar` devolve JSON: [{data, hora, autor, texto}, ...].
#
# O formato do banco não é documentado pelo WhatsApp. O script confere as tabelas e colunas
# que usa e para com erro claro se não encontrar, em vez de adivinhar.
#
# WHATSAPP_DB permite apontar para outro arquivo (usado nos testes).

set -euo pipefail

DB_PADRAO="$HOME/Library/Group Containers/group.net.whatsapp.WhatsApp.shared/ChatStorage.sqlite"
DB="${WHATSAPP_DB:-$DB_PADRAO}"
EPOCH_APPLE=978307200   # segundos entre 1970-01-01 e 2001-01-01, base das datas do app

erro() { echo "erro: $*" >&2; exit 1; }

command -v sqlite3 >/dev/null 2>&1 || erro "sqlite3 não encontrado (vem com o macOS; no Linux, instale o pacote sqlite3)."

TMP=""
limpar() { [ -n "$TMP" ] && rm -rf "$TMP"; }
trap limpar EXIT

copiar_banco() {
  [ -e "$DB" ] || erro "banco do WhatsApp não encontrado em: $DB
O WhatsApp Desktop está instalado e já abriu neste Mac? Sem ele, use o modo exportacao."
  TMP="$(mktemp -d)"
  local f
  for f in "$DB" "$DB-wal" "$DB-shm"; do
    [ -e "$f" ] || continue
    if ! cp "$f" "$TMP/" 2>/dev/null; then
      erro "o macOS negou a leitura de $(dirname "$DB").
Ligue o app que roda o Claude Code (Claude ou Terminal) em Ajustes do Sistema > Privacidade e Segurança > Acesso Total ao Disco, feche e abra o app de novo."
    fi
  done
  COPIA="$TMP/$(basename "$DB")"
}

q() { sqlite3 -readonly "$COPIA" "$@"; }

tem_tabela() { [ "$(q "SELECT count(*) FROM sqlite_master WHERE type='table' AND name='$1';")" = "1" ]; }
tem_coluna() { [ "$(q "SELECT count(*) FROM pragma_table_info('$1') WHERE name='$2';")" = "1" ]; }

exigir() {
  local t="$1"; shift
  tem_tabela "$t" || erro "formato do banco diferente do esperado: falta a tabela $t. Use o modo exportacao e avise quem mantém a skill."
  local c
  for c in "$@"; do
    tem_coluna "$t" "$c" || erro "formato do banco diferente do esperado: falta a coluna $t.$c. Use o modo exportacao e avise quem mantém a skill."
  done
}

checar_formato() {
  exigir ZWACHATSESSION Z_PK ZCONTACTJID ZPARTNERNAME ZLASTMESSAGEDATE
  exigir ZWAMESSAGE Z_PK ZCHATSESSION ZISFROMME ZMESSAGEDATE ZTEXT
}

data_valida() {
  [[ "$1" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || erro "data inválida: '$1' (use AAAA-MM-DD)"
  date -j -f "%Y-%m-%d" "$1" "+%Y-%m-%d" >/dev/null 2>&1 \
    || date -d "$1" "+%Y-%m-%d" >/dev/null 2>&1 \
    || erro "data inválida: '$1'"
}

ontem() { date -v-1d "+%Y-%m-%d" 2>/dev/null || date -d "yesterday" "+%Y-%m-%d"; }

# Classificação pelo identificador da conversa, que é estável entre versões do app.
TIPO_SQL="CASE WHEN ZCONTACTJID LIKE '%@g.us' THEN 'grupo'
               WHEN ZCONTACTJID LIKE '%@newsletter' THEN 'canal'
               ELSE 'individual' END"

cmd_checar() {
  copiar_banco
  checar_formato
  local n
  n="$(q "SELECT count(*) FROM ZWACHATSESSION WHERE ZCONTACTJID NOT LIKE '%@broadcast';")"
  echo "ok: banco lido e formato reconhecido ($n conversas)."
}

cmd_listar() {
  local dias="${1:-30}"
  [[ "$dias" =~ ^[0-9]+$ ]] || erro "dias deve ser um número inteiro"
  copiar_banco
  checar_formato
  local corte
  corte=$(( $(date +%s) - dias * 86400 - EPOCH_APPLE ))
  q -separator $'\t' -header "
    SELECT Z_PK AS id,
           COALESCE(NULLIF(TRIM(ZPARTNERNAME), ''), '(sem nome)') AS conversa,
           $TIPO_SQL AS tipo,
           strftime('%Y-%m-%d %H:%M', ZLASTMESSAGEDATE + $EPOCH_APPLE, 'unixepoch', 'localtime') AS ultima_mensagem
      FROM ZWACHATSESSION
     WHERE ZLASTMESSAGEDATE >= $corte
       AND ZCONTACTJID NOT LIKE '%@broadcast'
     ORDER BY ZLASTMESSAGEDATE DESC;"
}

cmd_exportar() {
  local id="${1:-}" desde="${2:-}" ate="${3:-}"
  [[ "$id" =~ ^[0-9]+$ ]] || erro "uso: exportar <id> <desde AAAA-MM-DD> [ate AAAA-MM-DD]  (id é o número que o listar mostra)"
  data_valida "$desde"
  [ -n "$ate" ] || ate="$(ontem)"
  data_valida "$ate"
  [[ "$desde" < "$ate" || "$desde" == "$ate" ]] || erro "a data inicial ($desde) é depois da final ($ate)"

  copiar_banco
  checar_formato
  [ "$(q "SELECT count(*) FROM ZWACHATSESSION WHERE Z_PK = $id;")" = "1" ] \
    || erro "conversa $id não encontrada. Rode 'listar' de novo: os ids mudam se o WhatsApp Desktop for reinstalado."

  # Nome de quem mandou, em grupo: usa o que existir neste banco, nunca o telefone.
  local join_membro="" join_push="" nome_grupo="'participante'"
  if tem_coluna ZWAMESSAGE ZGROUPMEMBER && tem_tabela ZWAGROUPMEMBER; then
    join_membro="LEFT JOIN ZWAGROUPMEMBER gm ON gm.Z_PK = m.ZGROUPMEMBER"
    local partes=()
    tem_coluna ZWAGROUPMEMBER ZCONTACTNAME && partes+=("NULLIF(TRIM(gm.ZCONTACTNAME), '')")
    tem_coluna ZWAGROUPMEMBER ZFIRSTNAME && partes+=("NULLIF(TRIM(gm.ZFIRSTNAME), '')")
    if tem_coluna ZWAGROUPMEMBER ZMEMBERJID && tem_tabela ZWAPROFILEPUSHNAME \
       && tem_coluna ZWAPROFILEPUSHNAME ZJID && tem_coluna ZWAPROFILEPUSHNAME ZPUSHNAME; then
      join_push="LEFT JOIN ZWAPROFILEPUSHNAME pn ON pn.ZJID = gm.ZMEMBERJID"
      partes+=("NULLIF(TRIM(pn.ZPUSHNAME), '')")
    fi
    if [ "${#partes[@]}" -gt 0 ]; then
      local IFS=,
      nome_grupo="COALESCE(${partes[*]}, 'participante')"
    fi
  fi

  # Legenda de foto ou vídeo, quando o banco guarda.
  local join_midia="" legenda="NULL"
  if tem_coluna ZWAMESSAGE ZMEDIAITEM && tem_tabela ZWAMEDIAITEM && tem_coluna ZWAMEDIAITEM ZTITLE; then
    join_midia="LEFT JOIN ZWAMEDIAITEM mi ON mi.Z_PK = m.ZMEDIAITEM"
    legenda="NULLIF(TRIM(mi.ZTITLE), '')"
  fi

  local ini fim
  ini="(CAST(strftime('%s', '$desde 00:00:00', 'utc') AS INTEGER) - $EPOCH_APPLE)"
  fim="(CAST(strftime('%s', date('$ate', '+1 day') || ' 00:00:00', 'utc') AS INTEGER) - $EPOCH_APPLE)"

  local saida
  saida="$(q -json "
    SELECT strftime('%Y-%m-%d', m.ZMESSAGEDATE + $EPOCH_APPLE, 'unixepoch', 'localtime') AS data,
           strftime('%H:%M',    m.ZMESSAGEDATE + $EPOCH_APPLE, 'unixepoch', 'localtime') AS hora,
           CASE WHEN m.ZISFROMME = 1 THEN 'eu'
                WHEN c.ZCONTACTJID LIKE '%@g.us' THEN $nome_grupo
                ELSE COALESCE(NULLIF(TRIM(c.ZPARTNERNAME), ''), 'contato') END AS autor,
           COALESCE(NULLIF(m.ZTEXT, ''), $legenda, '[mídia ou mensagem sem texto]') AS texto
      FROM ZWAMESSAGE m
      JOIN ZWACHATSESSION c ON c.Z_PK = m.ZCHATSESSION
      $join_membro
      $join_push
      $join_midia
     WHERE m.ZCHATSESSION = $id
       AND m.ZMESSAGEDATE >= $ini
       AND m.ZMESSAGEDATE <  $fim
     ORDER BY m.ZMESSAGEDATE, m.Z_PK;")"
  if [ -z "$saida" ]; then echo "[]"; else echo "$saida"; fi
}

case "${1:-}" in
  checar)   shift; cmd_checar "$@" ;;
  listar)   shift; cmd_listar "$@" ;;
  exportar) shift; cmd_exportar "$@" ;;
  *) sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac
