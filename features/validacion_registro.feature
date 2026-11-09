# language: es

Característica: Validación de datos en el registro
  Como plataforma de Netflix
  Quiero que el sistema impida el registro de cuentas con datos que no respeten los formatos válidos o con direcciones de correo electrónico duplicadas
  Para garantizar la integridad de los datos y asegurar que los perfiles creados puedan vincularse con los eventos de visualización

  Antecedentes:
    Dado que no soy un usuario registrado

  Regla: El correo electrónico debe poseer un formato válido
    @wip
    Escenario: VR1 - Rechazo de registro con correo electrónico sin arroba
      Cuando intento registrarme con el correo "juan.perezgmail.com"
      Entonces veo un mensaje de error indicando que el formato del correo electrónico es inválido
      Y se me solicita ingresar los datos nuevamente
    @wip
    Escenario: VR2 - Rechazo de registro con correo electrónico sin dominio
      Cuando intento registrarme con el correo "juan.perez@"
      Entonces veo un mensaje de error indicando que el formato del correo electrónico es inválido
      Y se me solicita ingresar los datos nuevamente
    @wip
    Escenario: VR3 - Rechazo de registro con correo electrónico sin nombre de usuario
      Cuando intento registrarme con el correo "@gmail.com"
      Entonces veo un mensaje de error indicando que el formato del correo electrónico es inválido
      Y se me solicita ingresar los datos nuevamente

  Regla: Tanto el nombre como el apellido deben ser cadenas
    @wip
    Escenario: VR4 - Rechazo de registro cuando el nombre está vacío
      Cuando intento registrarme con el nombre ""
      Entonces veo un mensaje de error indicando que el nombre debe ser una cadena válida
      Y se me solicita ingresar los datos nuevamente
    @wip
    Escenario: VR5 - Rechazo de registro cuando el apellido está vacío
      Cuando intento registrarme con el apellido ""
      Entonces veo un mensaje de error indicando que el apellido debe ser una cadena válida
      Y se me solicita ingresar los datos nuevamente
    @wip
    Escenario: VR6 - Rechazo de registro cuando el nombre contiene únicamente espacios en blanco
      Cuando intento registrarme con el nombre "   "
      Entonces veo un mensaje de error indicando que el nombre debe ser una cadena válida
      Y se me solicita ingresar los datos nuevamente

  Regla: Ni el nombre ni el apellido pueden contener números
    @wip
    Escenario: VR7 - Rechazo de registro cuando el nombre contiene números
      Cuando intento registrarme con el nombre "Juan123"
      Entonces veo un mensaje de error indicando que ni el nombre ni el apellido pueden contener números
      Y se me solicita ingresar los datos nuevamente
    @wip
    Escenario: VR8 - Rechazo de registro cuando el apellido contiene números
      Cuando intento registrarme con el apellido "Perez2"
      Entonces veo un mensaje de error indicando que ni el nombre ni el apellido pueden contener números
      Y se me solicita ingresar los datos nuevamente

  Regla: Se debe insistir con el registro hasta que se ingresen los datos correctamente
    @wip
    Escenario: VR9 - Se insiste con el registro ante intentos fallidos hasta completarlo correctamente
      Cuando intento registrarme con nombre "Juan1", apellido "Perez" y correo "juan.perez@gmail.com"
      Entonces veo un mensaje de error solicitando ingresar los datos nuevamente
      Cuando reintento registrarme con nombre "Juan", apellido "Perez" y correo "correo_invalido"
      Entonces veo un mensaje de error solicitando ingresar los datos nuevamente
      Cuando finalmente ingreso nombre "Juan", apellido "Perez" y correo "juan.perez@gmail.com" válidos
      Entonces veo una confirmación de registro exitoso

  Regla: Si el correo electrónico ya está registrado se debe rechazar el registro
    @wip
    Escenario: VR10 - Rechazo de registro cuando el correo electrónico ya existe
      Dado que existe una cuenta registrada con el correo "juan.perez@gmail.com"
      Cuando intento registrarme con el correo "juan.perez@gmail.com"
      Entonces veo un mensaje de error indicando que el correo electrónico ya se encuentra registrado
      Y se me solicita ingresar los datos nuevamente

    @wip
    Escenario: VR11 - Rechazo de registro con correo electrónico ya registrado en diferente combinación de mayúsculas y minúsculas
      Dado que existe una cuenta registrada con el correo "juan.perez@gmail.com"
      Cuando intento registrarme con el correo "JUAN.PEREZ@GMAIL.COM"
      Entonces veo un mensaje de error indicando que el correo electrónico ya se encuentra registrado
      Y se me solicita ingresar los datos nuevamente