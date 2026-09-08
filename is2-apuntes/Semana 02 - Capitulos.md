### Capítulos 4-5-6 - Growing Object-Oriented Software Guided by Tests

#### Capítulo 4: Kick-Starting the Test-Driven Cycle

El proceso de TDD asume que el sistema crece añadiendo pruebas sobre una infraestructura existente. Sin embargo, al inicio de un proyecto no existe dicha infraestructura. Para que la primera prueba de aceptación se ejecute de extremo a extremo (_end-to-end_), se requiere implementar previamente un ciclo automatizado de construcción, despliegue y pruebas.
##### "Walking Skeleton" (Esqueleto Caminante)

Para resolver la paradoja de la primera funcionalidad, el equipo debe dividir el problema en dos pasos: primero construir un **Walking Skeleton** y luego utilizarlo para implementar la primera característica real.
- **Definición:** Es una implementación minimalista que ejecuta la tajada más delgada posible de funcionalidad real de extremo a extremo (_end-to-end_).
- **Simplicidad funcional:** La funcionalidad de la aplicación debe ser tan obvia y trivial (por ejemplo, mostrar un valor fijo en la UI o realizar un _handshake_ de red) que permita al equipo concentrarse exclusivamente en la infraestructura.
- **Proceso automatizado completo:** La prueba debe iniciar desde cero, compilar el sistema, desplegarlo en un entorno similar a producción y ejecutar las pruebas a través del sistema desplegado.
##### Importancia del despliegue y pruebas _End-to-End_ tempranas

- **Automatización obligatoria:** Forzar el despliegue automático desde el día uno evita errores manuales en etapas tardías.
- **Descubrimiento de riesgos organizacionales:** Permite detectar tempranamente trabas burocráticas o técnicas (como la gestión de bases de datos o la coordinación con administradores de sistemas) cuando aún hay tiempo y presupuesto para remediarlas.
- **Evita arquitecturas difíciles de probar:** Diseñar pensando en pruebas _end-to-end_ desde el inicio previene decisiones arquitectónicas rígidas (por ejemplo, temporizadores internos no configurables desde el exterior).
##### Diseño de pincelada gruesa (_Broad-Brush Design_)

La creación del _Walking Skeleton_ requiere tomar decisiones de diseño sobre la arquitectura de alto nivel.
- No se trata de un _Big Design Up Front_ (BDUF) detallado a nivel de clases o algoritmos.
- La regla general es que la estructura inicial del sistema debe poder dibujarse en unos pocos minutos en una pizarra.
##### Exposición temprana de la incertidumbre

A diferencia del desarrollo tradicional (donde la integración se deja para el final y causa caos previo a la entrega), el desarrollo incremental impulsado por TDD concentra la incertidumbre y el estrés al principio. Una vez superada la fase de automatización e infraestructura inicial, el desarrollo se estabiliza en una rutina fluida y predecible.

##### Desarrollo en entornos existentes (_Brownfield_)

En sistemas heredados donde no se puede crear un _Walking Skeleton_ desde cero, se debe automatizar el proceso de _build_ y despliegue, añadiendo pruebas _end-to-end_ sobre el camino más simple posible del código existente antes de comenzar a refactorizar.

#### Capítulo 5: Maintaining the Test-Driven Cycle

Una vez puesto en marcha el ciclo con el _Walking Skeleton_, se debe mantener el flujo continuo de desarrollo.

##### Iniciar cada funcionalidad con una prueba de aceptación

- Se escribe una prueba de aceptación que falle para demostrar que la funcionalidad aún no existe y marcar la meta a alcanzar.
- **Lenguaje del dominio:** La prueba debe expresarse exclusivamente en términos del dominio de la aplicación, sin mencionar tecnologías subyacentes (bases de datos, servidores web, etc.). Esto clarifica los requerimientos y aísla la prueba ante cambios en la infraestructura técnica.

##### Separación de pruebas de progreso y de regresión

- **Pruebas de progreso:** Son las pruebas de aceptación recién escritas que representan trabajo en curso y se espera que fallen hasta terminar la funcionalidad.
- **Suite de regresión:** Incluye pruebas unitarias, de integración y de aceptación completadas. Deben ejecutarse rápidamente y pasar al 100% de forma permanente.
##### Probar el caso de éxito más simple primero

En lugar de comenzar por los casos degenerados o de manejo de errores, se recomienda implementar primero el caso de éxito más simple. Esto otorga una visión clara de la estructura real de la solución. Para no perder de vista los casos de borde, los desarrolladores deben anotar las excepciones y refactorizaciones pendientes en una lista o tarjeta.
##### Elementos clave para pulir el ciclo

1. **Escribir la prueba que desearías leer:** Diseñar el texto de la prueba priorizando su claridad y expresividad, actuando como si el código de soporte ya existiera.
2. **Observar cómo falla la prueba y revisar diagnósticos:** Comprobar que el test falle por la razón esperada. Si el mensaje de error es ambiguo, se debe ajustar el código de la prueba para generar diagnósticos claros e informativos.
3. **Desarrollar desde las entradas hacia las salidas:** Iniciar por los objetos que reciben eventos externos, avanzar hacia las capas intermedias y el modelo de dominio, y culminar en las salidas observables.
4. **Probar comportamiento, no métodos:** Probar qué responsabilidades ofrece el objeto en un escenario concreto y cómo colabora con otros, en lugar de intentar cubrir individualmente cada método de la API.
5. **Escuchar a las pruebas:** Las dificultades al escribir una prueba unitaria son avisos tempranos de que el diseño del código de producción es rígido o deficiente y requiere refactorización.

#### Capítulo 6: Object-Oriented Style

Este capítulo expone la visión del diseño orientado a objetos que promueven los autores para crear código flexible, mantenible y probado por mocks.
##### Diseñar para la mantenibilidad

El código debe estructurarse guiándose por dos fuerzas principales:

1. **Separación de preocupaciones (_Separation of Concerns_):** Agrupar el código que cambia por las mismas razones. El modelo de negocio debe aislarse de la infraestructura técnica utilizando una arquitectura de "Puertos y Adaptadores" (o Capa de Anticorrupción).
2. **Altos niveles de abstracción:** Construir funcionalidades combinando componentes de alto nivel en lugar de manipular variables y flujo de control directamente.
##### Encapsulamiento vs. Ocultamiento de información

- **Encapsulamiento:** Asegura que el comportamiento de un objeto solo sea alterable mediante su API explícita, previniendo efectos secundarios o acoplamientos por referencias mutables compartidas (_aliasing_).
- **Ocultamiento de información:** Concatena los detalles de implementación detrás de la abstracción de la API, permitiendo trabajar ignorando la complejidad interna.
##### Principios de diseño entre objetos

- **Sin 'Y', 'O' o 'Pero' (Responsabilidad Única):** La responsabilidad de un objeto debe poder describirse sin usar conjunciones. Si requiere conectores, significa que debe dividirse en objetos colaboradores.
- **Estereotipos de relaciones entre pares (_Peers_):**
    - **Dependencias:** Servicios obligatorios requeridos para que el objeto funcione; deben pasarse a través del constructor.
    - **Notificaciones:** Mensajes unidireccionales (_fire-and-forget_) enviados a observadores interesados para desacoplar componentes.
    - **Ajustes:** Objetos de política que modifican o personalizan la estrategia de comportamiento del objeto.
- **El compuesto es más simple que la suma de sus partes:** La API de un objeto compuesto debe ofrecer una abstracción más sencilla y directa que la interacción de todos sus componentes internos combinados (aplicando la regla de "Tell, Don't Ask").
- **Independencia de contexto:** Un objeto no debe tener conocimiento implícito del entorno global en el que se ejecuta. Toda la información del entorno debe ser inyectada, lo que permite reutilizar y reconfigurar los componentes libremente.