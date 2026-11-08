# language: es


Característica: Creación y vinculación de cuenta mediante email
  Como usuario de Telegram
  Quiero indicar mi dirección de mail, nombre y apellido al iniciar la conversación con el bot
  Para crear mi cuenta en el sistema, vincularla con mi perfil de Netflix y recibir mensajes personalizados

  Regla: Registro exitoso
    @wip
    Escenario: RE1 - Registro exitoso con correo electrónico y datos válidos
      Dado que no soy un usuario registrado
      Cuando intento registrar una cuenta con nombre "Juan" apellido "Perez" y mail "juanperez@gmail.com"
      Entonces la cuenta se crea exitosamente
    @wip
    Escenario: RE2 - Usuario se registra una única vez
      Dado que ya estoy registrado con nombre "Juan"
      Cuando envío un mensaje saludando
      Entonces no se me solicita un nuevo registro