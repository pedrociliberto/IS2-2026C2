Dir[File.join(__dir__, '../../../conectores/**/*.rb')].each { |file| require file }
Dir[File.join(__dir__, '../../../dominio/**/*.rb')].each { |file| require file }
Dir[File.join(__dir__, '../../doubles/**/*.rb')].each { |file| require file }

describe 'SistemaCalificaciones' do
  let(:repositorio_chats) { RepositorioChatsMock.new }
  let(:repositorio_usuarios) { RepositorioUsuariosMock.new(repositorio_chats) }
  let(:repositorio_contenidos) { RepositorioContenidosMock.new }
  let(:conector_catalogo) { ConectorCatalogoMock.new }
  let(:repositorio_visualizaciones) { RepositorioVisualizacionesMock.new }
  let(:conector_telegram) { ConectorTelegramMock.new }
  let(:proveedor_fecha) { ProveedorFechaMock.new(Date.new(2026, 11, 10)) }
  let(:repositorio_calificaciones) { RepositorioCalificacionesMock.new }
  let(:repositorio_solicitudes_calificacion) { RepositorioSolicitudesCalificacionMock.new }
  let(:repositorio_mi_lista) { RepositorioMiListaMock.new }
  let(:sistema_usuarios) do
    SistemaUsuarios.new(repositorio_usuarios, repositorio_chats, repositorio_mi_lista,
                        repositorio_contenidos, conector_telegram)
  end
  let(:sistema_catalogo) do
    SistemaCatalogo.new(repositorio_contenidos, conector_catalogo, proveedor_fecha)
  end
  let(:sistema_visualizaciones) do
    SistemaVisualizaciones.new(repositorio_usuarios, repositorio_contenidos,
                               repositorio_visualizaciones, repositorio_solicitudes_calificacion,
                               conector_telegram)
  end
  let(:sistema) do
    SistemaCalificaciones.new(repositorio_usuarios, repositorio_contenidos,
                              repositorio_solicitudes_calificacion, repositorio_calificaciones,
                              conector_telegram)
  end

  it 'deberia reenviar la solicitud de calificacion pendiente del usuario con el chat_id' do
    usuario = sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')

    sistema.reenviar_solicitud_de_calificacion_pendiente(123)

    expect(conector_telegram.solicitudes[usuario.email]['PELI001']).to eq(2)
  end

  it 'deberia rechazar reenviar la solicitud de calificacion si el usuario no esta registrado' do
    expect do
      sistema.reenviar_solicitud_de_calificacion_pendiente(123)
    end.to raise_error(UsuarioNoRegistradoError, 'El usuario no está registrado')
  end

  it 'deberia rechazar reenviar la solicitud de calificacion si no hay solicitudes pendientes' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')

    expect do
      sistema.reenviar_solicitud_de_calificacion_pendiente(123)
    end.to raise_error(SinSolicitudesCalificacionPendientesError,
                       'El usuario no tiene solicitudes de calificación pendientes')
  end

  it 'deberia registrar la calificacion de un contenido visto por el usuario' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')

    sistema.calificar('juan@mail.com', 'PELI001', 4)

    expect(sistema.calificacion_de('juan@mail.com', 'PELI001').puntaje).to eq(4)
  end

  it 'deberia rechazar la calificacion de un usuario no registrado' do
    sistema_catalogo.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    expect do
      sistema.calificar('franco@gmail.com', 'PELI001', 5)
    end.to raise_error(UsuarioNoRegistradoError, 'El usuario no está registrado')
  end

  it 'deberia rechazar buscar la calificacion de un usuario no registrado' do
    expect do
      sistema.calificacion_de('jesus@mail.com', 'PELI001')
    end.to raise_error(UsuarioNoRegistradoError, 'El usuario no está registrado')
  end

  it 'deberia rechazar la calificacion de un contenido que no existe' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')

    expect do
      sistema.calificar('juan@mail.com', 'CONT999', 5)
    end.to raise_error(ContenidoNoExisteError, 'El contenido no existe')
  end

  it 'deberia rechazar buscar la calificacion de un contenido que no existe' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')

    expect do
      sistema.calificacion_de('juan@mail.com', 'CONT999')
    end.to raise_error(ContenidoNoExisteError, 'El contenido no existe')
  end

  it 'deberia solicitar calificar un contenido ya calificado al volver a verlo' do
    usuario = sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.calificar('juan@mail.com', 'PELI001', 4)

    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')

    expect(conector_telegram.solicitudes[usuario.email]['PELI001']).to eq(2)
  end

  it 'deberia reemplazar la calificacion anterior al volver a calificar un contenido' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.calificar('juan@mail.com', 'PELI001', 4)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.calificar('juan@mail.com', 'PELI001', 2)

    expect(sistema.calificacion_de('juan@mail.com', 'PELI001').puntaje).to eq(2)
  end

  it 'deberia devolver una unica calificacion por contenido al volver a calificarlo' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.calificar('juan@mail.com', 'PELI001', 4)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.calificar('juan@mail.com', 'PELI001', 2)

    calificaciones = sistema.calificaciones_de('juan@mail.com')
    expect(calificaciones.map(&:puntaje)).to eq([2])
  end

  it 'deberia eliminar la solicitud de calificacion al calificar el contenido' do
    usuario = sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')

    sistema.calificar('juan@mail.com', 'PELI001', 4)

    pendientes = repositorio_solicitudes_calificacion
                 .recuperar_por_usuario_en_orden_de_creacion(usuario)
    expect(pendientes).to be_empty
  end

  it 'deberia guardar sin enviar la solicitud de calificacion si hay otra pendiente' do
    usuario = sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema_catalogo.cargar_pelicula('PELI002', 'Interstellar', 'Ciencia ficción', 2014)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')

    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI002')

    expect(conector_telegram.solicitudes[usuario.email]['PELI001']).to eq(1)
    expect(conector_telegram.solicitudes[usuario.email]['PELI002']).to eq(0)
    pendientes = repositorio_solicitudes_calificacion
                 .recuperar_por_usuario_en_orden_de_creacion(usuario)
    expect(pendientes.map { |solicitud| solicitud.contenido.identificador })
      .to eq(%w[PELI001 PELI002])
  end

  it 'deberia enviar la siguiente solicitud de calificacion pendiente al reenviar' do
    usuario = sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema_catalogo.cargar_pelicula('PELI002', 'Interstellar', 'Ciencia ficción', 2014)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI002')

    sistema.calificar('juan@mail.com', 'PELI001', 4)
    sistema.reenviar_solicitud_de_calificacion_pendiente(123)

    expect(conector_telegram.solicitudes[usuario.email]['PELI002']).to eq(1)
  end

  it 'deberia actualizar el estado del usuario a disponible al calificar su ultima solicitud' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')

    sistema.calificar('juan@mail.com', 'PELI001', 4)

    expect(repositorio_chats.buscar_por_chat_id(123).estado).to eq(:disponible)
  end

  it 'deberia mantener al usuario calificando si le quedan solicitudes pendientes' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema_catalogo.cargar_pelicula('PELI002', 'Interstellar', 'Ciencia ficción', 2014)
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema_visualizaciones.registrar_visualizacion('juan@mail.com', 'PELI002')

    sistema.calificar('juan@mail.com', 'PELI001', 4)

    expect(repositorio_chats.buscar_por_chat_id(123).estado).to eq(:calificando)
  end

  it 'deberia rechazar la calificacion de un contenido si no hay una solicitud pendiente' do
    sistema_usuarios.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema_catalogo.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    expect do
      sistema.calificar('juan@mail.com', 'PELI001', 4)
    end.to raise_error(SolicitudCalificacionNoExisteError,
                       'No existe una solicitud de calificación para ese usuario y contenido')
  end
end
