class UsuarioSinChatError < StandardError
  def initialize
    super('Un usuario no puede existir sin un chat')
  end
end

class MailFormatoInvalidoError < StandardError
  def initialize
    super('Formato de correo electrónico inválido')
  end
end

class NombreVacioError < StandardError
  def initialize
    super('El nombre debe ser una cadena válida')
  end
end

class ApellidoVacioError < StandardError
  def initialize
    super('El apellido debe ser una cadena válida')
  end
end

class NombreApellidoConNumerosError < StandardError
  def initialize
    super('Ni el nombre ni el apellido pueden contener números')
  end
end

class EmailYaRegistradoError < StandardError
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
