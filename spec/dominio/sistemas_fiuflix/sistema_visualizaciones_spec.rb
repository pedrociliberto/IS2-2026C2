Dir[File.join(__dir__, '../../../conectores/**/*.rb')].each { |file| require file }
Dir[File.join(__dir__, '../../../dominio/**/*.rb')].each { |file| require file }
Dir[File.join(__dir__, '../../doubles/**/*.rb')].each { |file| require file }

describe 'SistemaVisualizaciones' do
  let(:repositorio_chats) { RepositorioChatsMock.new }
  let(:repositorio_usuarios) { RepositorioUsuariosMock.new(repositorio_chats) }
  let(:repositorio_contenidos) { RepositorioContenidosMock.new }
  let(:conector_catalogo) { ConectorCatalogoMock.new }
  let(:repositorio_visualizaciones) { RepositorioVisualizacionesMock.new }
  let(:datos_serie) { DatosContenido.new('SER001', 'El Mentalista', 'Policial', 2008) }
  let(:conector_telegram) { ConectorTelegramMock.new }
  let(:proveedor_fecha) { ProveedorFechaMock.new(Date.new(2026, 11, 10)) }
  let(:repositorio_solicitudes_calificacion) { RepositorioSolicitudesCalificacionMock.new }
  let(:repositorio_mi_lista) { RepositorioMiListaMock.new }
  let(:sistema_usuarios) do
    SistemaUsuarios.new(repositorio_usuarios, repositorio_chats, repositorio_mi_lista,
                        repositorio_contenidos, conector_telegram)
  end
  let(:sistema_catalogo) do
    SistemaCatalogo.new(repositorio_contenidos, conector_catalogo, proveedor_fecha)
  end
  let(:sistema) do
    SistemaVisualizaciones.new(repositorio_usuarios, repositorio_contenidos,
                               repositorio_visualizaciones, repositorio_solicitudes_calificacion,
                               conector_telegram)
  end

  it 'deberia registrar la visualización de una película' do
    usuario = sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')

    vistos = repositorio_visualizaciones.buscar_por_usuario(usuario)
    expect(vistos.map { |visualizacion| visualizacion.contenido.identificador }).to eq(['PELI001'])
  end

  it 'deberia devolver las visualizaciones de un usuario por su mail' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')

    vistos = sistema.visualizaciones_de('juan@mail.com')

    expect(vistos.map { |visualizacion| visualizacion.contenido.identificador }).to eq(['PELI001'])
  end

  it 'deberia devolver las visualizaciones de todos los usuarios' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_usuarios.crear_usuario('ana@mail.com', 456, 'Ana', 'Gomez')
    sistema_catalogo.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.registrar_visualizacion('ana@mail.com', 'PELI001')

    vistos = sistema.visualizaciones

    expect(vistos.map { |visualizacion| visualizacion.usuario.email })
      .to eq(['juan@mail.com', 'ana@mail.com'])
  end

  it 'deberia rechazar el registro de visualización si el contenido no existe' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    expect do
      sistema.registrar_visualizacion('juan@mail.com', 'PELI999')
    end.to raise_error(ContenidoNoExisteError)
  end

  it 'deberia rechazar el registro de visualizacion si es una serie/miniserie completa' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_episodio_de_serie(datos_serie,
                                              DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    expect do
      sistema.registrar_visualizacion('juan@mail.com', 'SER001')
    end.to raise_error(DebeSerEpisodioError,
                       'Se debe notificar un capítulo, no una serie o miniserie completa')
  end

  it 'deberia rechazar el registro de visualizacion si el mail esta vacio' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    expect do
      sistema.registrar_visualizacion('', 'PELI001')
    end.to raise_error(UsuarioNoRegistradoError, 'El usuario no está registrado')
  end

  it 'deberia rechazar el registro de visualizacion si el identificador de contenido esta vacio' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    expect do
      sistema.registrar_visualizacion('juan@mail.com', '')
    end.to raise_error(ContenidoNoExisteError, 'El contenido no existe')
  end

  it 'deberia rechazar el registro de visualizacion si el usuario no esta registrado' do
    expect do
      sistema.registrar_visualizacion('juan@mail.com', 'PELI001')
    end.to raise_error(UsuarioNoRegistradoError, 'El usuario no está registrado')
  end

  it 'deberia actualizar el estado del usuario a calificando al enviarle una solicitud' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')

    expect(repositorio_chats.buscar_por_chat_id(123).estado).to eq(:calificando)
  end

  it 'no deberia reenviar solicitudes de calificacion al buscar un chat' do
    usuario = sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')

    sistema_usuarios.buscar_chat(123)

    expect(conector_telegram.solicitudes[usuario.email]['PELI001']).to eq(1)
  end
end
