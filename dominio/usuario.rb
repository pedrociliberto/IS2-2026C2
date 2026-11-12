require_relative 'errores/errores_usuario'

class Usuario
  attr_reader :email, :chat, :nombre, :apellido, :updated_on, :created_on
  attr_accessor :id

  EMAIL_VALIDO_REGEX = /\A[\w+\-.]+@[a-z\d-]+(\.[a-z]+)*\.[a-z]+\z/i
  NOMBRE_APELLIDO_VALIDO_REGEX = /\A[a-zA-Z]+\z/

  def initialize(email, chat, nombre, apellido)
    raise UsuarioSinChatError if chat.nil?

    validar_campos(email, nombre, apellido)

    @email = email
    @chat = chat
    @nombre = nombre
    @apellido = apellido
  end

  def actualizar_estado(nuevo_estado)
    @chat.actualizar_estado(nuevo_estado)
  end

  def estado
    @chat.estado
  end

  class << self
    def crear_para(email, chat, nombre, apellido, repositorio_usuarios)
      validar_unicidad_email(email, repositorio_usuarios)
      new(email, chat, nombre, apellido)
    end

    private

    def validar_unicidad_email(email, repositorio_usuarios)
      return if email.nil?

      email = email.downcase
      raise EmailYaRegistradoError if repositorio_usuarios.buscar_por_email(email)
    end
  end

  private

  def validar_campos(email, nombre, apellido)
    validar_email(email)
    validar_nombre(nombre)
    validar_apellido(apellido)
  end

  def validar_email(email)
    raise MailFormatoInvalidoError unless email && email =~ EMAIL_VALIDO_REGEX
  end

  def validar_nombre(nombre)
    raise NombreVacioError if nombre.nil? || nombre.strip.empty?
    raise NombreApellidoConNumerosError unless nombre =~ NOMBRE_APELLIDO_VALIDO_REGEX
  end

  def validar_apellido(apellido)
    raise ApellidoVacioError if apellido.nil? || apellido.strip.empty?
    raise NombreApellidoConNumerosError unless apellido =~ NOMBRE_APELLIDO_VALIDO_REGEX
  end
end
