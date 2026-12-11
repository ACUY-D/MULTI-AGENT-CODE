#!/usr/bin/env bash
# Gancho PreToolUse de Agent: frena el agente lanzado sin `model`, que heredaría el modelo
# del hilo principal (el más caro). Método del propietario, 11/12/2026: ver
# .claude/rules/metodo-agentes.md. En la máquina del propietario ya corre la versión global,
# así que ésta se hace a un lado para no repetir el aviso.
[ -f "$HOME/.claude/herramientas/agente-con-modelo.sh" ] && exit 0
entrada=$(cat)
leer() {
  if command -v jq > /dev/null 2>&1; then
    printf '%s' "$entrada" | jq -r ".tool_input.$1 // \"\""
  elif command -v python3 > /dev/null 2>&1; then
    printf '%s' "$entrada" | python3 -c "import json,sys; print((json.load(sys.stdin).get('tool_input') or {}).get('$1') or '')"
  else
    echo '?'
  fi
}
[ -n "$(leer model)" ] && exit 0
case "$(leer subagent_type)" in fork | Explore | claude-code-guide | statusline-setup | web-fetch | *:*) exit 0 ;; esac
printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"Falta el modelo del agente. Elegilo por la complejidad (.claude/rules/metodo-agentes.md): sonnet si el encargo ya dice archivos, decisión y prueba que tiene que dar rojo; opus si hay que diseñar, buscar una causa desconocida, cruzar muchas piezas o tocar seguridad; ante la duda, opus. Volvé a lanzarlo con el campo model."}}'
