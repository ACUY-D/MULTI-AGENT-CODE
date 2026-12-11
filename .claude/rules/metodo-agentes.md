# Método de trabajo con agentes (pedido del propietario, 11/12/2026)

Rige en toda sesión de Claude Code sobre este repositorio, local o en la nube. Baja el desperdicio, no la calidad: si hay que elegir entre gastar y bajar la calidad, se gasta.

## Modelos

- **El hilo principal** decide, orquesta, escribe los encargos, revisa e integra. No escribe el código ni hace corridas largas.
- **Cada agente lleva siempre `model`**, elegido por la complejidad. Si no lo lleva, hereda el modelo del hilo, que es el más caro. Un gancho en `.claude/settings.json` lo frena.
  - **`sonnet`** cuando el encargo ya dice qué hacer: los archivos, la decisión tomada y la prueba que tiene que dar rojo. También para pruebas, correcciones puntuales, uniones de ramas con pocos choques y recorridos con guion.
  - **`opus`** cuando hay que pensar: diseñar, buscar un defecto de causa desconocida, un cambio que cruza muchas piezas, o seguridad. Ante la duda, `opus`.
- **Lo caro** es la cantidad de pasos por el tamaño de lo que se relee en cada uno, no la cantidad de tareas. Postergar trabajo no ahorra.

## Reglas

- **La memoria se resume al llegar a 200 mil** (`autoCompactWindow`). Por eso, lo importante vive en archivos y no en la memoria del agente:
  - el encargo;
  - el informe, con todos los hallazgos y sin tope de largo;
  - el estado del trabajo.
- **Los controles no cambian con el modelo:** revisión de tipos, pruebas, armado y revisión del cambio antes de integrarlo. Lo que no pasa, no entra.
- **Corridas largas** (suites, armados):
  - van en segundo plano, con la salida a un archivo;
  - se esperan con UN comando bloqueante (`timeout 590 tail --pid=<PID> -f /dev/null`, repetido), nunca mirando cada pocos minutos;
  - del resultado entra sólo el resumen (por ejemplo `grep -aE 'Test Files|Tests  | FAIL |✗' <archivo> | tail -25`), y siempre con el código de salida. Sin salida 0 no hay verde: un resumen recortado se ve igual que uno en verde.
- **Archivos grandes** (más de ~400 renglones): se buscan con `grep -n` y se lee sólo el tramo.
- **Listas largas** van a un archivo; a la conversación entra `wc -l` y las primeras 10.
- **Un commit por encargo** y una sola captura, la que prueba el punto.
- **La respuesta final de un agente**, 40 renglones como máximo.
- **El hilo principal** no lee enteras las salidas de los agentes y espera el aviso de que el agente terminó.
- **Medir** el consumo junto con los rojos al integrar y las vueltas por encargo. Si Sonnet rinde peor en una clase de trabajo, esa clase pasa a Opus.
