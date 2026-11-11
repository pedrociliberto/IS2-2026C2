require_relative '../../dominio/visualizacion'
require_relative '../../dominio/usuario'
require_relative '../../dominio/chat'
require_relative '../../dominio/contenido/pelicula'
require_relative '../../dominio/contenido/contenido_episodico/serie'
require_relative '../../dominio/contenido/contenido_episodico/episodio'
require_relative '../doubles/repositorio_chats_mock'
require_relative '../doubles/repositorio_usuarios_mock'
require_relative '../doubles/repositorio_contenidos_mock'

describe 'Visualizacion' do
  let(:usuario) { Usuario.new('juan@mail.com', Chat.new(123), 'Juan', 'Perez') }
  let(:pelicula) { Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010) }
  let(:repositorio_usuarios) { RepositorioUsuariosMock.new(RepositorioChatsMock.new) }
  let(:repositorio_contenidos) { RepositorioContenidosMock.new }

  it 'deberia crearse con el usuario y el contenido que vio' do
    visualizacion = Visualizacion.new(usuario, pelicula)

    expect(visualizacion).to have_attributes(usuario:, contenido: pelicula)
  end

  it 'deberia crearse para el mail de un usuario y el identificador de un contenido' do
    repositorio_usuarios.save(usuario)
    repositorio_contenidos.save(pelicula)

    visualizacion = Visualizacion.crear_para('juan@mail.com', 'PELI001',
                                             repositorio_usuarios, repositorio_contenidos)

    expect(visualizacion).to have_attributes(usuario:, contenido: pelicula)
  end

  it 'deberia crearse para el identificador de un capítulo' do
    episodio = Episodio.new('EP003', 3, 'Red Tide', 1)
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    serie.agregar_episodio(episodio)
    repositorio_usuarios.save(usuario)
    repositorio_contenidos.save(serie)

    visualizacion = Visualizacion.crear_para('juan@mail.com', 'EP003',
                                             repositorio_usuarios, repositorio_contenidos)

    expect(visualizacion.contenido).to eq(episodio)
  end

  it 'deberia rechazar crearse para un mail que no es de un usuario registrado' do
    repositorio_contenidos.save(pelicula)

    expect do
      Visualizacion.crear_para('nuevo@mail.com', 'PELI001',
                               repositorio_usuarios, repositorio_contenidos)
    end.to raise_error(UsuarioNoRegistradoError, 'El usuario no está registrado')
  end

  it 'deberia rechazar crearse para un identificador de contenido que no existe' do
    usuario = Usuario.new('juan@mail.com', Chat.new(123), 'Juan', 'Perez')
    expect do
      Visualizacion.new(usuario, nil)
    end.to raise_error(ContenidoNoExisteError, 'El contenido no existe')
  end

  it 'deberia rechazar crearse con series/miniseries' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    expect do
      Visualizacion.new(usuario, serie)
    end.to raise_error(DebeSerEpisodioError,
                       'Se debe notificar un capítulo, no una serie o miniserie completa')
  end

  it 'deberia rechazar crearse con mail vacio' do
    repositorio_usuarios.save(usuario)
    repositorio_contenidos.save(pelicula)

    expect do
      Visualizacion.crear_para('', 'PELI001',
                               repositorio_usuarios, repositorio_contenidos)
    end.to raise_error(MailObligatorioError, 'El mail es obligatorio')
  end

  it 'deberia rechazar crearse con identificador de contenido vacio' do
    repositorio_usuarios.save(usuario)
    repositorio_contenidos.save(pelicula)

    expect do
      Visualizacion.crear_para('juan@mail.com', '',
                               repositorio_usuarios, repositorio_contenidos)
    end.to raise_error(ContenidoObligatorioError, 'El identificador de contenido es obligatorio')
  end
end
