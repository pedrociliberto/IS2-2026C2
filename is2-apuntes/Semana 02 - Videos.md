## Semana 02 - Videos y Apuntes

### Estrategias para Organización de Lógica de Negocio

- **Transaction Script**: usualmente se mezclan validaciones de la **lógica de negocio** (chequeos e incrementos de saldo en cuenta), con cuestiones de **implementación** (consultas a la base de datos).
- **Table Objects**: aparecen objetos en la solución, y no se encuentra tanta mezcla de lógica de negocio con implementación. Eleva el nivel de abstracción, pero **sigue habiendo validaciones mezcladas**. Los objetos se comportan como tablas de memoria.
- **Domain Model**: los objetos realizan sus propias validaciones al llamar a sus métodos. Existen **objetos *repositorio***, que tienen lógica de negocio, además de ser contenedores de datos.

### Modelo conceptual, de objetos y relacional

 Aplicaciones de sistemas de información con **DDD** (Domain Driven Design):
- **Modelo Conceptual**: surge del dominio trabajado, diálogo entre usuarios y técnicos. Aquí se define la cardinalidad de las entidades.
- **Modelo de Objetos**: traducido a un lenguaje de programación. Aquí ya se define la navegabilidad de los objetos.
- **Modelo Relacional**: se utilizan bases de datos para la persistencia (aquí es solo un detalle de infraestructura, depende del modelo de objetos).

### Arquitectura Hexagonal

- También conocida como "Ports & Adapters".
- Problema: ¿Cómo desacoplar la **lógica de negocio** de los **componentes/tecnológicos**?
- **Beneficios**: 
	- Poder cambiar los componentes I/O de forma transparente sin cambiar la lógica de negocio
	- Poder probar ejecutar la lógica de negocio independientemente de los componentes de I/O

En el hexágono:
- **Aplicación** / hexágono / lógica de negocio / complejidad esencial
- **Driver Port** (Actor Primario): el que usa la aplicación.
	- **Provided Interface**: interfaz intermedia entre el actor primario y la aplicación.
- **Driven Port** (Actor Secundario): componentes que la aplicación maneja (ej. Api REST, Base de datos).
	- **Required Interface**: interfaz necesaria para conectar la aplicación con los componentes secundarios.
	- Al establecer esta dependencia fuerte, se utiliza el principio de **inversión de dependencias**. El modelo define una interfaz abstracta, y el adaptador secundario implementa la interfaz (que solo conoce el modelo).

### Patrón Repositorio

- **Problema**: ¿cómo manejar el **acceso al almacenamiento** al trabajar con objetos de negocio?
- **Repositorio**: crear un objeto *repositorio* que media entre los **objetos de negocio** y los **objetos de acceso al almacenamiento**, proveyendo una semántica de colección.
	- Actúa sobre entidades de forma **atómica**.
	- Tiene **semántica de colección y de negocio**. Sus métodos no devuelven recordsets/hashes/diccionarios, sino que reciben y devuelven objetos de negocio.
	- No tiene lógica de negocio. Solo "llevar y traer" cosas del almacenamiento.

### Evolución de base de datos

- Se utiliza la herramienta **Flyway**: implementa *migrations*.
- Se cuenta con scripts incrementales para las modificaciones sobre bases de datos.
- Se conecta a la base, verifica las migraciones pendientes y crea una tabla `schema_version` para **llevar registro** de los scripts que ejecuta. 
