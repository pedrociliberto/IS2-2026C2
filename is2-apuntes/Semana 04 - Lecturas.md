# Semana 04 - Lecturas

## Martin Fowler - Pair Programming

El *Pair Programming* (programación en pareja) consiste en que dos desarrolladores trabajen juntos en un único equipo de cómputo para diseñar, codificar y probar software. Aunque sus beneficios principales se observan a mediano y largo plazo, es una práctica clave para la colaboración, la transferencia de conocimiento y la calidad del código.
### 1. Estilos y Formas de Trabajar (How to Pair)

No existe una única manera de programar en pareja, pero los estilos más conocidos son:

*   **Driver & Navigator (Conductor y Navegante):**
    * **Driver:** Maneja el teclado y se enfoca en resolver el objetivo inmediato (táctico). Explica en voz alta lo que va haciendo.
    * **Navigator:** Observa, revisa el código en tiempo real, guía la dirección general y piensa en el diseño a largo plazo (estratégico). Anota tareas pendientes para no interrumpir el flujo del *Driver*.
    * *Clave:* Alternar roles y el teclado con frecuencia para mantener la energía.
*   **Ping-Pong (TDD):**
    * Basado en desarrollo guiado por pruebas (*Test-Driven Development*).
    * **Persona A:** Escribe una prueba que falla (*Ping*).
    * **Persona B:** Escribe el código mínimo para que la prueba pase (*Pong*), refactoriza y luego escribe la siguiente prueba que falla.
*   **Strong-Style Pairing:**
    * Regla de oro: *"Para que una idea pase de tu cabeza a la computadora, DEBE pasar por las manos de la otra persona"*.
    * El miembro experimentado actúa como *Navigator* guiando paso a paso al principiante (*Driver*). Es excelente para la incorporación (*onboarding*) y la transferencia rápida de conocimientos.
*   **Pair Development (Mentalidad amplia):**
    * Entiende que programar en pareja va más allá del código. Incluye planificar juntos el enfoque de las tareas, dividir tareas de investigación/exploración para luego comparar hallazgos y redactar la documentación del proyecto de forma conjunta.
### 2. Beneficios (Benefits)

* **Compartir conocimiento:** Disemina el conocimiento técnico, el contexto del negocio y los estándares del equipo de forma natural.
* **Revisión de código continua (*On-the-go*):** Los errores de sintaxis, diseño o lógica se detectan inmediatamente, evitando revisiones pesadas de *Pull Requests* al final.
* **Mayor enfoque:** Reduce drásticamente las distracciones externas (redes sociales, notificaciones) al mantenerse mutuamente enfocados en el objetivo.
* **Propiedad colectiva del código:** Evita los "silos de información" donde solo una persona conoce una parte crítica del sistema.
* **Reducción del trabajo en progreso (WIP):** Al trabajar de a dos en una sola tarea, el equipo completa las funcionalidades más rápido antes de iniciar otras.
* **Integración rápida (*Onboarding*):** Los nuevos desarrolladores aprenden el flujo de trabajo y la arquitectura del sistema mucho más rápido trabajando a la par con alguien con experiencia.
### 3. Desafíos y Dificultades (Challenges)

*  **Agotamiento mental:** Mantener una comunicación e interacción constante consume mucha energía. Es indispensable usar técnicas de tiempo (como *Pomodoro*) y tomar descansos.
*  **Dinámicas de poder y niveles de experiencia:** Si hay mucha brecha técnica, el desarrollador senior puede caer en el micro-management o el junior sentirse intimidado. Se requiere empatía, paciencia y vulnerabilidad.
*  **Pérdida del "tiempo a solas":** Trabajar siempre acompañado puede ser abrumador para algunas personas, especialmente para perfiles introvertidos.
*  **Interrupciones externas:** Las reuniones frecuentes rompen el flujo de trabajo en pareja.
### 4. ¿Cuándo hacer (o no) Pair Programming?

*  **Cuándo NO es necesario:**
    * En tareas mecánicas o altamente repetitivas ("aburridas").
    * En investigaciones iniciales donde cada quien necesita tiempo individual para leer o experimentar.
*  **Cuándo SÍ es crítico:**
    * En tareas complejas, con alto nivel de incertidumbre o de diseño arquitectónico.
    * Al integrar a un nuevo miembro al equipo.
    * En áreas de la aplicación que sean críticas o difíciles de mantener.

## Matt Wynne - Example Mapping (Traducción Nicolas Páez)

El *Example Mapping* (Mapeo de Ejemplos) es una técnica estructurada y de baja tecnología diseñada para hacer productivas, cortas y enfocadas las conversaciones sobre los criterios de aceptación de una Historia de Usuario (*User Story*) antes de llevarla a desarrollo.
### 1. Dinámica y Mecánica del Mapeo

Se utiliza una mesa y tarjetas/fichas bibliográficas de **4 colores** para representar la información que surge en la conversación:

* **Amarillo (Historia):** Se escribe la Historia de Usuario a discutir y se coloca en la parte superior.
* **Azul (Reglas):** Criterios de aceptación o reglas de negocio conocidas, ubicadas debajo de la tarjeta amarilla.
* **Verde (Ejemplos):** Ejemplos concretos que ilustran cada regla, ubicados debajo de su regla correspondiente. Para nombrarlos, se sugiere la convención de episodios de *Friends* (ej. *"Aquel en el que la tarjeta está bloqueada"*).
* **Rojo (Preguntas):** Dudas, supuestos o escenarios donde se desconoce la respuesta. Ayudan a convertir "incógnitas desconocidas" en "incógnitas conocidas" para investigar después.
### 2. Feedback Visual e Indicadores de Estado

La disposición visual de las tarjetas en la mesa entrega retroalimentación inmediata sobre la historia:

* **Muchas tarjetas rojas:** Demasiada incertidumbre; falta información o realizar investigación/spikes.
* **Muchas tarjetas azules:** La historia es muy grande o compleja; debe dividir/particionar (*slicing*) en historias más pequeñas.
* **Una regla con demasiados verdes:** Puede ocultar múltiples reglas subyacentes que justifican separar la historia.
* **Reglas sin ejemplos:** Si la regla es tan obvia que todos la entienden, no es obligatorio crear tarjetas verdes.
### 3. Organización y Roles

* **Participantes:** Como mínimo debe estar el trío de "Los Tres Amigos" (Desarrollador, Tester y Product Owner/Persona de Producto). Se puede sumar a UX u Operaciones según la necesidad.
* **Time-box sugerido:** 25 minutos por historia. Al terminar se realiza una votación rápida para decidir si la historia está lista para desarrollo.
* **Frecuencia:** Se recomienda hacer sesiones breves y frecuentes (ej. cada dos días sobre una sola historia) en lugar de sesiones largas e intensas en lote.
* **Redacción de sintaxis BDD (Gherkin):** No se debe perder tiempo escribiendo código Gherkin durante la sesión. La redacción formal la realizan el dev y el tester *después* de la reunión, para que luego el PO la valide.
### 4. Recomendaciones Prácticas de Experiencia (Nico Páez)

* **Evitar escenarios encubiertos con "O":** Si al formular un escenario aparece la disyunción "o" (ej. *"aquel donde la tarjeta está bloqueada o sin saldo"*), se deben separar en dos ejemplos individuales distintos para mayor claridad.
* **Manejo de escenarios multi-regla:**
    * En sistemas complejos, algunas situaciones requieren validar combinaciones de varias reglas en simultáneo.
    * *Estrategia:* Crear primero los ejemplos enfocados en **una sola regla** y, únicamente en una segunda instancia, mapear los **escenarios de combinación multi-regla**.
* **Alternativas de soporte y formato:**
    * **En remoto:** Usar plantillas colaborativas digitales (como hojas de cálculo en Google Docs, mapas mentales o tableros visuales).
    * **En presencial:** Si no hay tarjetas bibliográficas de colores, es preferible usar **bloques de papel de colores sin pegamento** antes que *Post-its* convencionales, ya que permiten reacomodar los elementos libremente por la mesa sin la incomodidad del adhesivo.