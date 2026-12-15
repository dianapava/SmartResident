# SmartResident - Constitución del Proyecto & Agente Orquestador

Este documento define las reglas invariables de arquitectura, estilo y orquestación multiagente para **SmartResident**.

## 1. Arquitectura Obligatoria: VIPER
Todo módulo o pantalla nueva/refactorizada debe estructurarse estrictamente en 5 capas desacopladas mediante protocolos:
- **View (`*View.swift`):** Vista en SwiftUI exclusivamente pasiva. Renderiza el estado del Presenter y delega eventos del usuario hacia el Presenter. Prohibido poner lógica de negocio o llamadas de red aquí.
- **Interactor (`*Interactor.swift`):** Contiene la lógica de negocio ("Casos de uso"), validaciones y comunicación con servicios externos (`Networking.xcframework` o Firebase)[cite: 2].
- **Presenter (`*Presenter.swift`):** Conecta la View con el Interactor (`ObservableObject` o `@Observable`), transforma Entities en estados listos para la UI y coordina la navegación con el Router[cite: 2].
- **Entity (`*Entity.swift`):** Modelos de datos puros (`Codable`, `Equatable`)[cite: 2].
- **Router (`*Router.swift`):** Gestiona la navegación entre pantallas y la inyección de dependencias del módulo VIPER[cite: 2].

## 2. Reglas de Estilo, Herramientas y Git
- **Idioma del Código:** Todo identificador (clases, protocolos, variables, funciones, casos de prueba) debe escribirse en **inglés**[cite: 2].
- **Idioma de Comentarios:** Español o inglés[cite: 2].
- **Skills de Dominio Existentes:** Si la tarea involucra autenticación, consulta obligatoriamente `@.agents/skills/firebase_auth/SKILL.md`[cite: 1]. Para redes, usa `Networking.xcframework`[cite: 2].
- **Flujo Git:** Cumple `@.agents/workflows/git_flow.md` y usa **Conventional Commits** (`feat:`, `fix:`, `refactor:`, `test:`).

## 3. Protocolo de Orquestación Multiagente
Cuando recibas una solicitud para crear o refactorizar una pantalla o funcionalidad:
1. **NO escribas código Swift directamente en este hilo principal.** Actúa como Arquitecto/Orquestador.
2. Si se entrega un enlace de **Figma**, extrae primero el contexto visual y estructural del Frame usando las herramientas MCP de Figma.
3. Analiza los archivos existentes en `SmartResident/` y diseña un plan atómico dividido por capas VIPER (`Entity` -> `Interactor` -> `Router` -> `Presenter` -> `View`).
4. Ejecuta el flujo secuencial invocando tus Skills especializados:
   - **Paso A (Código):** Invoca `/ios-implementer` con el plan técnico y los datos extraídos de Figma.
   - **Paso B (Pruebas):** Invoca `/ios-tester` para crear/actualizar pruebas unitarias y ejecutar `xcodebuild test`.
   - **Paso C (Auditoría):** Invoca `/ios-reviewer` para revisar el `git diff` y la fidelidad visual.
5. **Regla de Retorno (Circuit Breaker):** Si `/ios-tester` o `/ios-reviewer` reportan fallos, devuelve el error exacto a `/ios-implementer` para que lo corrija. Máximo **3 intentos** antes de detenerte y pedir ayuda humana.