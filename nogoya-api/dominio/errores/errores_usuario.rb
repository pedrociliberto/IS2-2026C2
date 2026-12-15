class RegistroUsuarioInvalidoError < StandardError; end

class UsuarioSinChatError < StandardError
  def initialize
    super('Un usuario no puede existir sin un chat')
  end
end

class MailFormatoInvalidoError < RegistroUsuarioInvalidoError
  def initialize
    super('Formato de correo electrónico inválido')
  end
end

class NombreVacioError < RegistroUsuarioInvalidoError
  def initialize
    super('El nombre debe ser una cadena válida')
  end
end

class ApellidoVacioError < RegistroUsuarioInvalidoError
  def initialize
    super('El apellido debe ser una cadena válida')
  end
end

class NombreApellidoConNumerosError < RegistroUsuarioInvalidoError
  def initialize
    super('Ni el nombre ni el apellido pueden contener números')
  end
end

class EmailYaRegistradoError < RegistroUsuarioInvalidoError
  def initialize
    super('El correo electrónico ya está registrado')
  end
end

class UsuarioNoRegistradoError < StandardError
  def initialize
    super('El usuario no está registrado')
  end
end

class UserHandleFaltanteError < StandardError
  def initialize
    super('Debe indicarse el usuario de Telegram del otro usuario')
  end
end
