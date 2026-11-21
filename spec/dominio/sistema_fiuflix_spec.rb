Dir[File.join(__dir__, '../../conectores/**/*.rb')].each { |file| require file }
Dir[File.join(__dir__, '../../dominio/**/*.rb')].each { |file| require file }
Dir[File.join(__dir__, '../doubles/**/*.rb')].each { |file| require file }

describe 'SistemaFiuFlix' do
  let(:repositorio_chats) { RepositorioChatsMock.new }
  let(:repositorio_usuarios) { RepositorioUsuariosMock.new(repositorio_chats) }
  let(:repositorio_contenidos) { RepositorioContenidosMock.new }
  let(:conector_catalogo) { ConectorCatalogoMock.new }
  let(:repositorio_visualizaciones) { RepositorioVisualizacionesMock.new }
  let(:datos_serie) { DatosContenido.new('SER001', 'El Mentalista', 'Policial', 2008) }
  let(:conector_telegram) { ConectorTelegramMock.new }
  let(:conector_clima) { ConectorClimaMock.new }
  let(:proveedor_fecha) { ProveedorFechaMock.new(Date.new(2026, 11, 10)) }
  let(:repositorio_calificaciones) { RepositorioCalificacionesMock.new }
  let(:repositorio_solicitudes_calificacion) { RepositorioSolicitudesCalificacionMock.new }
  let(:repositorio_mi_lista) { RepositorioMiListaMock.new }
  let(:sistema) do
    SistemaFiuFlix.new(RepositoriosUsuario.new(repositorio_usuarios, repositorio_chats,
                                               repositorio_mi_lista),
                       RepositoriosContenido.new(repositorio_contenidos,
                                                 repositorio_visualizaciones,
                                                 repositorio_solicitudes_calificacion,
                                                 repositorio_calificaciones),
                       ConectoresFiuflix.new(conector_catalogo, conector_telegram, conector_clima,
                                             proveedor_fecha))
  end

  it 'deberia encontrar a un usuario registrado por su chat_id' do
    usuario = sistema.crear_usuario('juan@test.com', 123, 'Juan', 'Perez')

    expect(sistema.buscar_usuario(123)).to eq(usuario)
  end

  it 'deberia crear al usuario con su chat' do
    usuario = sistema.crear_usuario('juan@test.com', 123, 'Juan', 'Perez')

    expect(usuario.chat).to eq(repositorio_chats.buscar_por_chat_id(123))
  end

  it 'deberia guardar un chat nuevo con su estado' do
    sistema.guardar_chat(123, :registrando)
    expect(repositorio_chats.buscar_por_chat_id(123).estado).to eq(:registrando)
  end

  it 'deberia actualizar el estado de un chat existente' do
    sistema.guardar_chat(123, :registrando)

    sistema.guardar_chat(123, :disponible)

    expect(repositorio_chats.buscar_por_chat_id(123).estado).to eq(:disponible)
  end

  it 'deberia registrar al usuario y actualizar el estado del chat' do
    sistema.guardar_chat(123, :registrando)

    sistema.registrar_usuario(123, 'Tobias', 'Fontana', 'test@test.com', :disponible)

    usuario = repositorio_usuarios.buscar_por_chat_id(123)
    expect(usuario).to have_attributes(nombre: 'Tobias', apellido: 'Fontana',
                                       email: 'test@test.com')
    expect(repositorio_chats.buscar_por_chat_id(123).estado).to eq(:disponible)
  end

  it 'deberia buscar un chat por su chat_id' do
    sistema.guardar_chat(123, :registrando)
    expect(sistema.buscar_chat(123).estado).to eq(:registrando)
  end

  it 'deberia fallar registro cuando el email no tiene arroba' do
    sistema.guardar_chat(123, :registrando)

    expect do
      sistema.registrar_usuario(123, 'Juan', 'Perez', 'juan.perezgmail.com', :disponible)
    end.to raise_error('Formato de correo electrónico inválido')
  end

  it 'deberia fallar registro cuando el email no tiene dominio' do
    sistema.guardar_chat(123, :registrando)

    expect do
      sistema.registrar_usuario(123, 'Juan', 'Perez', 'juan.perez@', :disponible)
    end.to raise_error('Formato de correo electrónico inválido')
  end

  it 'deberia fallar registro cuando el email no tiene nombre de usuario' do
    sistema.guardar_chat(123, :registrando)

    expect do
      sistema.registrar_usuario(123, 'Juan', 'Perez', '@gmail.com', :disponible)
    end.to raise_error('Formato de correo electrónico inválido')
  end

  it 'deberia fallar registro cuando el nombre está vacío' do
    sistema.guardar_chat(123, :registrando)

    expect do
      sistema.registrar_usuario(123, '', 'Perez', 'juan.perez@gmail.com', :disponible)
    end.to raise_error('El nombre debe ser una cadena válida')
  end

  it 'deberia fallar registro cuando el apellido está vacío' do
    sistema.guardar_chat(123, :registrando)

    expect do
      sistema.registrar_usuario(123, 'Juan', '', 'juan.perez@gmail.com', :disponible)
    end.to raise_error('El apellido debe ser una cadena válida')
  end

  it 'deberia fallar registro cuando el nombre contiene únicamente espacios en blanco' do
    sistema.guardar_chat(123, :registrando)

    expect do
      sistema.registrar_usuario(123, '   ', 'Perez', 'juan.perez@gmail.com', :disponible)
    end.to raise_error('El nombre debe ser una cadena válida')
  end

  it 'deberia fallar registro cuando el nombre contiene números' do
    sistema.guardar_chat(123, :registrando)

    expect do
      sistema.registrar_usuario(123, 'Juan123', 'Perez', 'juan.perez@gmail.com', :disponible)
    end.to raise_error('Ni el nombre ni el apellido pueden contener números')
  end

  it 'deberia fallar registro cuando el apellido contiene números' do
    sistema.guardar_chat(123, :registrando)

    expect do
      sistema.registrar_usuario(123, 'Juan', 'Perez2', 'juan.perez@gmail.com', :disponible)
    end.to raise_error('Ni el nombre ni el apellido pueden contener números')
  end

  it 'deberia fallar registro cuando el correo electrónico ya está registrado' do
    sistema.guardar_chat(123, :registrando)
    sistema.registrar_usuario(123, 'Juan', 'Perez', 'juan.perez@gmail.com', :disponible)
    sistema.guardar_chat(456, :registrando)
    expect do
      sistema.registrar_usuario(456, 'Juan', 'Perez', 'juan.perez@gmail.com', :disponible)
    end.to raise_error('El correo electrónico ya está registrado')
  end

  it 'deberia fallar registro cuando el correo electrónico ya está ' \
   'registrado en diferente combinación de mayúsculas y minúsculas' do
    sistema.guardar_chat(123, :registrando)
    sistema.registrar_usuario(123, 'Juan', 'Perez', 'juan.perez@gmail.com', :disponible)
    sistema.guardar_chat(456, :registrando)
    expect do
      sistema.registrar_usuario(456, 'Juan', 'Perez', 'JUAN.PEREZ@GMAIL.COM', :disponible)
    end.to raise_error('El correo electrónico ya está registrado')
  end

  it 'deberia cargar una película' do
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    expect(repositorio_contenidos.buscar_por_identificador('PELI001')).to have_attributes(
      identificador: 'PELI001', titulo: 'Inception', genero: 'Ciencia ficción', anio: 2010
    )
  end

  it 'deberia cargar una película con la fecha de carga del proveedor de fecha' do
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    expect(repositorio_contenidos.buscar_por_identificador('PELI001').fecha_carga)
      .to eq(Date.new(2026, 11, 10))
  end

  it 'deberia cargar una película con el resumen del catálogo' do
    conector_catalogo.agregar_resumen('tt1375666', 'Un ladrón que roba secretos')

    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010, 'tt1375666')

    expect(repositorio_contenidos.buscar_por_identificador('PELI001')).to have_attributes(
      id_externo: 'tt1375666', resumen: 'Un ladrón que roba secretos'
    )
  end

  it 'deberia buscar un contenido por su identificador' do
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    expect(sistema.buscar_contenido('PELI001')).to have_attributes(identificador: 'PELI001')
  end

  it 'deberia cargar un episodio de una serie no registrada' do
    sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP003', 3, 'Red Tide', 1))

    serie_cargada = sistema.buscar_contenido('SER001')
    expect(serie_cargada).to be_a(Serie)
    expect(serie_cargada.episodios.first).to have_attributes(identificador: 'EP003', numero: 3,
                                                             nombre: 'Red Tide', temporada: 1)
  end

  it 'deberia cargar un episodio de una serie con la fecha de carga del proveedor de fecha' do
    sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP003', 3, 'Red Tide', 1))

    expect(sistema.buscar_contenido('SER001').episodios.first.fecha_carga)
      .to eq(Date.new(2026, 11, 10))
  end

  it 'deberia cargar un episodio de una serie nueva con el resumen del catálogo' do
    conector_catalogo.agregar_resumen('tt1196946', 'Un mentalista ayuda a la policía')
    datos = DatosContenido.new('SER001', 'El Mentalista', 'Policial', 2008, 'tt1196946')

    sistema.cargar_episodio_de_serie(datos, DatosEpisodio.new('EP001', 1, 'Pilot', 1))

    expect(repositorio_contenidos.buscar_por_identificador('SER001')).to have_attributes(
      id_externo: 'tt1196946', resumen: 'Un mentalista ayuda a la policía'
    )
  end

  it 'deberia conservar el resumen de una serie registrada al cargarle otro episodio' do
    conector_catalogo.agregar_resumen('tt1196946', 'Un mentalista ayuda a la policía')
    con_id_externo = DatosContenido.new('SER001', 'El Mentalista', 'Policial', 2008, 'tt1196946')
    sistema.cargar_episodio_de_serie(con_id_externo, DatosEpisodio.new('EP001', 1, 'Pilot', 1))

    sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP002', 2, 'Red Hair', 1))

    expect(repositorio_contenidos.buscar_por_identificador('SER001')).to have_attributes(
      id_externo: 'tt1196946', resumen: 'Un mentalista ayuda a la policía'
    )
  end

  it 'deberia cargar un episodio de una miniserie sin temporada' do
    datos_miniserie = DatosContenido.new('MINI001', 'Gambito de Dama', 'Drama', 2020)

    sistema.cargar_episodio_de_miniserie(datos_miniserie,
                                         DatosEpisodio.new('MEP004', 4, 'Medio juego', 2))

    miniserie_cargada = sistema.buscar_contenido('MINI001')
    expect(miniserie_cargada).to be_a(Miniserie)
    expect(miniserie_cargada.episodios.first).to have_attributes(identificador: 'MEP004',
                                                                 temporada: nil)
  end

  it 'deberia cargar un episodio de una miniserie con la fecha de carga del proveedor de fecha' do
    datos_miniserie = DatosContenido.new('MINI001', 'Gambito de Dama', 'Drama', 2020)

    sistema.cargar_episodio_de_miniserie(datos_miniserie,
                                         DatosEpisodio.new('MEP004', 4, 'Medio juego', nil))

    expect(sistema.buscar_contenido('MINI001').episodios.first.fecha_carga)
      .to eq(Date.new(2026, 11, 10))
  end

  it 'deberia agregar un episodio a una serie ya registrada sin duplicarla' do
    sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP001', 1, 'Pilot', 1))

    sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP002', 2, 'Red Hair', 1))

    serie_cargada = sistema.buscar_contenido('SER001')
    expect(serie_cargada.episodios.map(&:identificador)).to eq(%w[EP001 EP002])
  end

  it 'deberia rechazar un episodio cuya serie no coincide con la registrada' do
    sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    serie_distinta = DatosContenido.new('SER001', 'Dark', 'Ciencia ficción', 2008)

    expect do
      sistema.cargar_episodio_de_serie(serie_distinta, DatosEpisodio.new('EP002', 2, 'Otro', 1))
    end.to raise_error(SerieNoCoincideError)
  end

  it 'deberia rechazar una película con un identificador ya registrado' do
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    expect do
      sistema.cargar_pelicula('PELI001', 'Otra película', 'Drama', 2020)
    end.to raise_error(PeliculaYaRegistradaError, 'La película ya está registrada')
  end

  it 'deberia rechazar un episodio cuyo identificador pertenece a otro contenido' do
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    expect do
      sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('PELI001', 1, 'Pilot', 1))
    end.to raise_error(EpisodioYaRegistradoError)
  end

  it 'deberia rechazar un contenido con identificador inválido' do
    expect do
      sistema.cargar_pelicula('PELI-001', 'Inception', 'Ciencia ficción', 2010)
    end.to raise_error(IdentificadorInvalidoError)
  end

  it 'deberia rechazar un episodio con identificador de episodio inválido' do
    expect do
      sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP-001', 1, 'Pilot', 1))
    end.to raise_error(IdentificadorInvalidoError)
  end

  it 'deberia rechazar un episodio con identificador de serie inválido' do
    serie_invalida = DatosContenido.new('SER-001', 'El Mentalista', 'Policial', 2008)

    expect do
      sistema.cargar_episodio_de_serie(serie_invalida, DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    end.to raise_error(IdentificadorInvalidoError)
  end

  it 'deberia rechazar un episodio con identificador de miniserie inválido' do
    miniserie_invalida = DatosContenido.new('MINI-001', 'Gambito de Dama', 'Drama', 2020)

    expect do
      sistema.cargar_episodio_de_miniserie(miniserie_invalida,
                                           DatosEpisodio.new('MEP001', 1, 'Pilot', 1))
    end.to raise_error(IdentificadorInvalidoError)
  end

  it 'deberia rechazar una película con datos obligatorios faltantes' do
    expect do
      sistema.cargar_pelicula('PELI002', '', 'Ciencia ficción', 2010)
    end.to raise_error(DatosObligatoriosFaltantesError)

    expect do
      sistema.cargar_pelicula('PELI003', 'Inception', '', 2010)
    end.to raise_error(DatosObligatoriosFaltantesError)

    expect do
      sistema.cargar_pelicula('PELI004', 'Inception', 'Ciencia ficción', nil)
    end.to raise_error(DatosObligatoriosFaltantesError)
  end

  it 'deberia rechazar un episodio con datos obligatorios faltantes' do
    expect do
      sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP005', nil, 'Pilot', 1))
    end.to raise_error(DatosObligatoriosFaltantesError)

    expect do
      sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP006', 6, '', 1))
    end.to raise_error(DatosObligatoriosFaltantesError)
  end

  it 'deberia rechazar un contenido con año que no es un número' do
    expect do
      sistema.cargar_pelicula('PELI005', 'Inception', 'Ciencia ficción', 'dos mil diez')
    end.to raise_error(AnioInvalidoError)

    expect do
      sistema.cargar_pelicula('PELI006', 'Inception', 'Ciencia ficción', '2010a')
    end.to raise_error(AnioInvalidoError)

    expect do
      sistema.cargar_pelicula('PELI007', 'Inception', 'Ciencia ficción', '20.10')
    end.to raise_error(AnioInvalidoError)
  end

  it 'deberia rechazar un episodio de serie sin temporada' do
    expect do
      sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP007', 7, 'Pilot', nil))
    end.to raise_error(DatosObligatoriosFaltantesError)
  end

  it 'deberia registrar la visualización de una película' do
    usuario = sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')

    vistos = repositorio_visualizaciones.buscar_por_usuario(usuario)
    expect(vistos.map { |visualizacion| visualizacion.contenido.identificador }).to eq(['PELI001'])
  end

  it 'deberia devolver las visualizaciones de un usuario por su mail' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')

    vistos = sistema.visualizaciones_de('juan@mail.com')

    expect(vistos.map { |visualizacion| visualizacion.contenido.identificador }).to eq(['PELI001'])
  end

  it 'deberia devolver las visualizaciones de todos los usuarios' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.crear_usuario('ana@mail.com', 456, 'Ana', 'Gomez')
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.registrar_visualizacion('ana@mail.com', 'PELI001')

    vistos = sistema.visualizaciones

    expect(vistos.map { |visualizacion| visualizacion.usuario.email })
      .to eq(['juan@mail.com', 'ana@mail.com'])
  end

  it 'deberia rechazar el registro de visualización si el contenido no existe' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    expect do
      sistema.registrar_visualizacion('juan@mail.com', 'PELI999')
    end.to raise_error(ContenidoNoExisteError)
  end

  it 'deberia rechazar el registro de visualizacion si es una serie/miniserie completa' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    expect do
      sistema.registrar_visualizacion('juan@mail.com', 'SER001')
    end.to raise_error(DebeSerEpisodioError,
                       'Se debe notificar un capítulo, no una serie o miniserie completa')
  end

  it 'deberia rechazar el registro de visualizacion si el mail esta vacio' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    expect do
      sistema.registrar_visualizacion('', 'PELI001')
    end.to raise_error(UsuarioNoRegistradoError, 'El usuario no está registrado')
  end

  it 'deberia rechazar el registro de visualizacion si el identificador de contenido esta vacio' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    expect do
      sistema.registrar_visualizacion('juan@mail.com', '')
    end.to raise_error(ContenidoNoExisteError, 'El contenido no existe')
  end

  it 'deberia rechazar el registro de visualizacion si el usuario no esta registrado' do
    expect do
      sistema.registrar_visualizacion('juan@mail.com',
                                      'PELI001')
    end.to raise_error(UsuarioNoRegistradoError, 'El usuario no está registrado')
  end

  it 'deberia actualizar el estado del usuario a calificando al enviarle una solicitud' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')

    expect(repositorio_chats.buscar_por_chat_id(123).estado).to eq(:calificando)
  end

  it 'no deberia reenviar solicitudes de calificacion al buscar un chat' do
    usuario = sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')

    sistema.buscar_chat(123)

    expect(conector_telegram.solicitudes[usuario.email]['PELI001']).to eq(1)
  end

  it 'deberia reenviar la solicitud de calificacion pendiente del usuario con el chat_id' do
    usuario = sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')

    sistema.reenviar_solicitud_de_calificacion_pendiente(123)

    expect(conector_telegram.solicitudes[usuario.email]['PELI001']).to eq(2)
  end

  it 'deberia rechazar reenviar la solicitud de calificacion si el usuario no esta registrado' do
    expect do
      sistema.reenviar_solicitud_de_calificacion_pendiente(123)
    end.to raise_error(UsuarioNoRegistradoError, 'El usuario no está registrado')
  end

  it 'deberia rechazar reenviar la solicitud de calificacion si no hay solicitudes pendientes' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')

    expect do
      sistema.reenviar_solicitud_de_calificacion_pendiente(123)
    end.to raise_error(SinSolicitudesCalificacionPendientesError,
                       'El usuario no tiene solicitudes de calificación pendientes')
  end

  it 'deberia registrar la calificacion de un contenido visto por el usuario' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')

    sistema.calificar('juan@mail.com', 'PELI001', 4)

    expect(sistema.calificacion_de('juan@mail.com', 'PELI001').puntaje).to eq(4)
  end

  it 'deberia rechazar la calificacion de un usuario no registrado' do
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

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
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')

    expect do
      sistema.calificar('juan@mail.com', 'CONT999', 5)
    end.to raise_error(ContenidoNoExisteError, 'El contenido no existe')
  end

  it 'deberia rechazar buscar la calificacion de un contenido que no existe' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')

    expect do
      sistema.calificacion_de('juan@mail.com', 'CONT999')
    end.to raise_error(ContenidoNoExisteError, 'El contenido no existe')
  end

  it 'deberia solicitar calificar un contenido ya calificado al volver a verlo' do
    usuario = sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.calificar('juan@mail.com', 'PELI001', 4)

    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')

    expect(conector_telegram.solicitudes[usuario.email]['PELI001']).to eq(2)
  end

  it 'deberia reemplazar la calificacion anterior al volver a calificar un contenido' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.calificar('juan@mail.com', 'PELI001', 4)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.calificar('juan@mail.com', 'PELI001', 2)

    expect(sistema.calificacion_de('juan@mail.com', 'PELI001').puntaje).to eq(2)
  end

  it 'deberia devolver una unica calificacion por contenido al volver a calificarlo' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.calificar('juan@mail.com', 'PELI001', 4)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.calificar('juan@mail.com', 'PELI001', 2)

    calificaciones = sistema.calificaciones_de('juan@mail.com')
    expect(calificaciones.map(&:puntaje)).to eq([2])
  end

  it 'deberia eliminar la solicitud de calificacion al calificar el contenido' do
    usuario = sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')

    sistema.calificar('juan@mail.com', 'PELI001', 4)

    pendientes = repositorio_solicitudes_calificacion
                 .recuperar_por_usuario_en_orden_de_creacion(usuario)
    expect(pendientes).to be_empty
  end

  it 'deberia guardar sin enviar la solicitud de calificacion si hay otra pendiente' do
    usuario = sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema.cargar_pelicula('PELI002', 'Interstellar', 'Ciencia ficción', 2014)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')

    sistema.registrar_visualizacion('juan@mail.com', 'PELI002')

    expect(conector_telegram.solicitudes[usuario.email]['PELI001']).to eq(1)
    expect(conector_telegram.solicitudes[usuario.email]['PELI002']).to eq(0)
    pendientes = repositorio_solicitudes_calificacion
                 .recuperar_por_usuario_en_orden_de_creacion(usuario)
    expect(pendientes.map { |solicitud| solicitud.contenido.identificador })
      .to eq(%w[PELI001 PELI002])
  end

  it 'deberia enviar la siguiente solicitud de calificacion pendiente al reenviar' do
    usuario = sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema.cargar_pelicula('PELI002', 'Interstellar', 'Ciencia ficción', 2014)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.registrar_visualizacion('juan@mail.com', 'PELI002')

    sistema.calificar('juan@mail.com', 'PELI001', 4)
    sistema.reenviar_solicitud_de_calificacion_pendiente(123)

    expect(conector_telegram.solicitudes[usuario.email]['PELI002']).to eq(1)
  end

  it 'deberia actualizar el estado del usuario a disponible al calificar su ultima solicitud' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')

    sistema.calificar('juan@mail.com', 'PELI001', 4)

    expect(repositorio_chats.buscar_por_chat_id(123).estado).to eq(:disponible)
  end

  it 'deberia mantener al usuario calificando si le quedan solicitudes pendientes' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema.cargar_pelicula('PELI002', 'Interstellar', 'Ciencia ficción', 2014)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.registrar_visualizacion('juan@mail.com', 'PELI002')

    sistema.calificar('juan@mail.com', 'PELI001', 4)

    expect(repositorio_chats.buscar_por_chat_id(123).estado).to eq(:calificando)
  end

  it 'deberia rechazar la calificacion de un contenido si no hay una solicitud pendiente' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    expect do
      sistema.calificar('juan@mail.com', 'PELI001', 4)
    end.to raise_error(SolicitudCalificacionNoExisteError,
                       'No existe una solicitud de calificación para ese usuario y contenido')
  end

  it 'deberia retornar un reporte de un contenido con calificaciones' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.calificar('juan@mail.com', 'PELI001', 4)

    reporte = sistema.armar_reporte_para('PELI001')
    reporte_esperado = ReporteLikesDislikes.new(sistema.buscar_contenido('PELI001'), 1, 0)
    expect(reporte).to eq(reporte_esperado)
  end

  it 'deberia rechazar armar el reporte de un capitulo' do
    sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP001', 1, 'Pilot', 1))

    expect do
      sistema.armar_reporte_para('EP001')
    end.to raise_error(ReporteSoloDeObrasError,
                       'El reporte es solo de películas, series y miniseries')
  end

  it 'deberia armar el reporte de todos los contenidos ordenado por tipo' do
    datos_miniserie = DatosContenido.new('MINI001', 'Gambito de Dama', 'Drama', 2020)
    sistema.cargar_episodio_de_miniserie(datos_miniserie,
                                         DatosEpisodio.new('MEP001', 1, 'Aperturas', nil))
    sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    reportes = sistema.armar_reporte

    expect(reportes.map(&:identificador_contenido)).to eq(%w[PELI001 SER001 MINI001])
  end

  it 'deberia obtener sugerencia para distenderse solo con dramas si está lloviendo' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    sistema.cargar_pelicula('PELI003', 'Titanic', 'Drama', 1997)
    sistema.cargar_pelicula('PELI004', 'Inception', 'Ciencia ficción', 2010)

    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')

    expect(sugerencias.map(&:titulo)).to include('El Padrino', 'Forrest Gump', 'Titanic')
    expect(sugerencias.map(&:titulo)).not_to include('Inception')
  end

  it 'deberia no ofrecer sugerencias para distenderse sin dramas si está lloviendo' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI004', 'Inception', 'Ciencia ficción', 2010)
    sistema.cargar_pelicula('PELI005', 'The Dark Knight', 'Acción', 2008)

    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')

    expect(sugerencias).to be_empty
  end

  it 'deberia ofrecer sugerencias para distenderse de otros géneros si no está lloviendo' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.cargar_pelicula('PELI004', 'Inception', 'Ciencia ficción', 2010)
    sistema.cargar_pelicula('PELI005', 'The Dark Knight', 'Acción', 2008)
    sistema.cargar_pelicula('PELI006', 'Toy Story', 'Comedia', 1995)

    conector_clima.configurar_lluvia(false)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')
    expect(sugerencias.map(&:titulo)).to include('Inception', 'The Dark Knight', 'Toy Story')
  end

  it 'deberia no ofrecer sugerencias para distenderse de dramas si no está lloviendo' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    sistema.cargar_pelicula('PELI003', 'Titanic', 'Drama', 1997)

    conector_clima.configurar_lluvia(false)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')

    expect(sugerencias).to be_empty
  end

  it 'deberia ofrecer sugerencias con 3 películas si hay suficientes disponibles' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    sistema.cargar_pelicula('PELI003', 'Titanic', 'Drama', 1997)
    datos_serie_drama = DatosContenido.new('SER001', 'The Crown', 'Drama', 2016)
    sistema.cargar_episodio_de_serie(datos_serie_drama, DatosEpisodio.new('EP001', 1, 'Pilot', 1))

    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')

    expect(sugerencias).to have_attributes(size: 3)
    expect(sugerencias.map(&:titulo)).to include('El Padrino', 'Forrest Gump', 'Titanic')
  end

  it 'deberia ofrecer sugerencias completando con series si hay menos de 3 películas disponibles' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    datos_serie_drama = DatosContenido.new('SER001', 'The Crown', 'Drama', 2016)
    sistema.cargar_episodio_de_serie(datos_serie_drama, DatosEpisodio.new('EP001', 1, 'Pilot', 1))

    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')

    expect(sugerencias).to have_attributes(size: 3)
    expect(sugerencias.map(&:titulo)).to include('El Padrino', 'Forrest Gump', 'The Crown')
  end

  it 'deberia ofrecer sugerencias completando con miniseries si hay menos de 3 películas ' \
  'y series disponibles' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    datos_serie_drama = DatosContenido.new('SER001', 'The Crown', 'Drama', 2016)
    sistema.cargar_episodio_de_serie(datos_serie_drama, DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    datos_miniserie_drama = DatosContenido.new('MINISERIE001', 'Chernobyl', 'Drama', 2019)
    sistema.cargar_episodio_de_miniserie(datos_miniserie_drama,
                                         DatosEpisodio.new('EP002', 1, 'Pilot', nil))

    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')

    expect(sugerencias).to have_attributes(size: 3)
    expect(sugerencias.map(&:titulo)).to include('El Padrino', 'The Crown', 'Chernobyl')
  end

  it 'deberia ofrecer sugerencias con menos de 3 contenidos si no hay suficientes disponibles' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    datos_serie_drama = DatosContenido.new('SER001', 'The Crown', 'Drama', 2016)
    sistema.cargar_episodio_de_serie(datos_serie_drama, DatosEpisodio.new('EP001', 1, 'Pilot', 1))

    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')

    expect(sugerencias).to have_attributes(size: 2)
    expect(sugerencias.map(&:titulo)).to include('El Padrino', 'The Crown')
  end

  it 'deberia lanzar error si se intenta obtener sugerencias para un usuario no registrado' do
    expect do
      sistema.obtener_sugerencias_para_distenderse('ana@mail.com')
    end.to raise_error(UsuarioNoRegistradoError)
  end

  it 'deberia obtener combinaciones variadas de 3 contenidos para distenderse' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    (1..5).each do |i|
      sistema.cargar_pelicula("PELI00#{i}", "Drama #{i}", 'Drama', 2000 + i)
    end
    conector_clima.configurar_lluvia(true)

    combinaciones = Array.new(10) do
      sistema.obtener_sugerencias_para_distenderse('juan@mail.com').map(&:titulo).sort
    end

    expect(combinaciones).to all(have_attributes(size: 3))
    expect(combinaciones.uniq.size).to be > 1
  end

  it 'deberia no ofrecer sugerencias de peliculas ya vistas por el usuario' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    sistema.cargar_pelicula('PELI003', 'Titanic', 'Drama', 1997)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.registrar_visualizacion('juan@mail.com', 'PELI002')
    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')
    expect(sugerencias.map(&:titulo)).not_to include('El Padrino', 'Forrest Gump')
    expect(sugerencias.map(&:titulo)).to include('Titanic')
  end

  it 'deberia no ofrecer sugerencias de series ya vistas por el usuario' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    datos_serie_drama = DatosContenido.new('SER001', 'The Crown', 'Drama', 2016)
    sistema.cargar_episodio_de_serie(datos_serie_drama, DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.registrar_visualizacion('juan@mail.com', 'EP001')
    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')
    expect(sugerencias.map(&:titulo)).not_to include('El Padrino', 'The Crown')
    expect(sugerencias.map(&:titulo)).to include('Forrest Gump')
  end

  it 'deberia no ofrecer sugerencias de miniseries ya vistas por el usuario' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    datos_miniserie_drama = DatosContenido.new('MINI001', 'Chernobyl', 'Drama', 2019)
    sistema.cargar_episodio_de_miniserie(datos_miniserie_drama,
                                         DatosEpisodio.new('MEP001', 1, 'Pilot', nil))
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.registrar_visualizacion('juan@mail.com', 'MEP001')
    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')
    expect(sugerencias.map(&:titulo)).not_to include('El Padrino', 'The Crown')
    expect(sugerencias.map(&:titulo)).to include('Forrest Gump')
  end

  it 'deberia no ofrecer sugerencias de contenidos si el usuario ya vio todos los disponibles' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.registrar_visualizacion('juan@mail.com', 'PELI002')
    conector_clima.configurar_lluvia(true)
    sugerencias = sistema.obtener_sugerencias_para_distenderse('juan@mail.com')
    expect(sugerencias).to be_empty
  end

  it 'deberia obtener como novedad la pelicula cargada mas recientemente' do
    repositorio_contenidos.save(Pelicula.new('PELI002', 'Interstellar', 'Ciencia ficción', 2014,
                                             Date.new(2026, 11, 8)))
    repositorio_contenidos.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                             Date.new(2026, 11, 10)))

    expect(sistema.novedades_para(Pelicula::TIPO).first.titulo).to eq('Inception')
  end

  it 'deberia obtener como novedades todas las peliculas si hay menos de 10' do
    repositorio_contenidos.save(Pelicula.new('PELI002', 'Interstellar', 'Ciencia ficción', 2014,
                                             Date.new(2026, 11, 8)))
    repositorio_contenidos.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                             Date.new(2026, 11, 10)))

    titulos = sistema.novedades_para(Pelicula::TIPO).map(&:titulo)

    expect(titulos).to eq(%w[Inception Interstellar])
  end

  it 'deberia obtener como novedades las 10 peliculas mas recientes si hay mas de 10' do
    { 8 => 5, 9 => 5, 10 => 3 }.each do |dia, cantidad|
      (1..cantidad).each do |numero|
        repositorio_contenidos.save(Pelicula.new("PELI#{dia}#{numero}", "Pelicula #{dia}-#{numero}",
                                                 'Drama', 2010, Date.new(2026, 11, dia)))
      end
    end

    novedades = sistema.novedades_para(Pelicula::TIPO)
    cantidades_obtenidas = novedades.map { |novedad| novedad.fecha_carga.day }.tally

    expect(cantidades_obtenidas).to eq({ 10 => 3, 9 => 5, 8 => 2 })
  end

  it 'deberia obtener como novedades los 10 episodios de series mas recientes si hay mas de 10' do
    episodios_por_serie = { 'Dark' => [8, 5], 'The Bear' => [9, 5], 'Severance' => [10, 3] }
    episodios_por_serie.each do |titulo, (dia, cantidad)|
      serie = Serie.new("SERIE#{dia}", titulo, 'Drama', 2020)
      (1..cantidad).each do |numero|
        serie.agregar_episodio(Episodio.new("CAP#{dia}#{numero}", numero, "Episodio #{numero}", 1,
                                            Date.new(2026, 11, dia)))
      end
      repositorio_contenidos.save(serie)
    end

    cantidades_obtenidas = sistema.novedades_para(Serie::TIPO).map(&:titulo).tally

    expect(cantidades_obtenidas).to eq({ 'Severance' => 3, 'The Bear' => 5, 'Dark' => 2 })
  end

  it 'deberia obtener como novedades los 10 episodios de miniseries mas recientes' do
    episodios_por_miniserie = { 'Band of Brothers' => [8, 5], "The Queen's Gambit" => [9, 5],
                                'Chernobyl' => [10, 3] }
    episodios_por_miniserie.each do |titulo, (dia, cantidad)|
      miniserie = Miniserie.new("MINI#{dia}", titulo, 'Drama', 2020)
      (1..cantidad).each do |numero|
        miniserie.agregar_episodio(Episodio.new("CAP#{dia}#{numero}", numero, "Episodio #{numero}",
                                                nil, Date.new(2026, 11, dia)))
      end
      repositorio_contenidos.save(miniserie)
    end

    cantidades_obtenidas = sistema.novedades_para(Miniserie::TIPO).map(&:titulo).tally

    expect(cantidades_obtenidas).to eq({ 'Chernobyl' => 3, "The Queen's Gambit" => 5,
                                         'Band of Brothers' => 2 })
  end

  it 'deberia obtener como novedad de series el episodio cargado mas recientemente' do
    serie = Serie.new('SERIE001', 'Breaking Bad', 'Drama', 2008)
    serie.agregar_episodio(Episodio.new('CAP001', 1, 'Pilot', 1, Date.new(2026, 11, 8)))
    serie.agregar_episodio(Episodio.new('CAP002', 2, 'Cat in the Bag', 1, Date.new(2026, 11, 10)))
    repositorio_contenidos.save(serie)

    novedad = sistema.novedades_para(Serie::TIPO).first

    expect(novedad).to have_attributes(titulo: 'Breaking Bad', nombre_episodio: 'Cat in the Bag')
  end

  it 'deberia obtener como novedad de miniseries el episodio cargado mas recientemente' do
    miniserie = Miniserie.new('MINI001', "The Queen's Gambit", 'Drama', 2020)
    miniserie.agregar_episodio(Episodio.new('CAP101', 1, 'Openings', nil, Date.new(2026, 11, 8)))
    miniserie.agregar_episodio(Episodio.new('CAP102', 2, 'Exchanges', nil, Date.new(2026, 11, 10)))
    repositorio_contenidos.save(miniserie)

    novedad = sistema.novedades_para(Miniserie::TIPO).first

    expect(novedad).to have_attributes(titulo: "The Queen's Gambit", nombre_episodio: 'Exchanges')
  end

  it 'deberia obtener sugerencia para salir de zona de confort con peliculas de un género que
  nunca vio' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    sistema.cargar_pelicula('PELI003', 'Titanic', 'Drama', 1997)
    sistema.cargar_pelicula('PELI004', 'Inception', 'Ciencia ficción', 2010)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI004')

    sugerencias = sistema.obtener_sugerencias_salir_de_confort('juan@mail.com')

    expect(sugerencias.map(&:titulo)).to include('El Padrino', 'Forrest Gump', 'Titanic')
    expect(sugerencias.map(&:titulo)).not_to include('Inception')
  end

  it 'deberia sugerir para salir de zona de confort a lo sumo 3 películas' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    sistema.cargar_pelicula('PELI003', 'Titanic', 'Drama', 1997)
    sistema.cargar_pelicula('PELI004', 'La Vida es Bella', 'Drama', 2010)

    sugerencias = sistema.obtener_sugerencias_salir_de_confort('juan@mail.com')

    expect(sugerencias.size).to be <= 3
  end

  it 'no se sugiere para salir de zona de confort el contenido que no es película' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_episodio_de_serie(datos_serie, DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    sistema.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    sistema.cargar_pelicula('PELI003', 'Titanic', 'Drama', 1997)
    sistema.cargar_pelicula('PELI004', 'Inception', 'Ciencia ficción', 2010)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI004')

    sugerencias = sistema.obtener_sugerencias_salir_de_confort('juan@mail.com')

    expect(sugerencias.map(&:titulo)).to include('Forrest Gump', 'Titanic')
    expect(sugerencias.map(&:titulo)).not_to include('El Mentalista')
  end

  it 'deberia sugerir el contenido que menos vio, si vio todos los géneros' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.cargar_pelicula('PELI002', 'Titanic', 'Drama', 1997)
    sistema.cargar_pelicula('PELI003', 'Toy Story', 'Comedia', 1995)
    sistema.cargar_pelicula('PELI004', 'Shrek', 'Comedia', 2001)
    sistema.cargar_pelicula('PELI005', 'Mi Pobre Angelito', 'Comedia', 1990)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.registrar_visualizacion('juan@mail.com', 'PELI002')
    sistema.registrar_visualizacion('juan@mail.com', 'PELI003')

    sugerencias = sistema.obtener_sugerencias_salir_de_confort('juan@mail.com')

    expect(sugerencias.map(&:titulo)).to include('Shrek', 'Mi Pobre Angelito')
  end

  it 'deberia dar una sugerencia vacia cuando no hay contenido que no haya visto' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')

    sugerencias = sistema.obtener_sugerencias_salir_de_confort('juan@mail.com')

    expect(sugerencias).to be_empty
  end

  it 'deberia contar series y miniseries vistas al elegir el género menos ' \
  'visto para salir de confort' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.cargar_pelicula('PELI002', 'Titanic', 'Drama', 1997)
    sistema.cargar_pelicula('PELI003', 'Toy Story', 'Comedia', 1995)
    datos_serie_comedia = DatosContenido.new('SERIE001', 'Friends', 'Comedia', 1994)
    sistema.cargar_episodio_de_serie(datos_serie_comedia, DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    datos_miniserie_comedia = DatosContenido.new('MINI001', 'The Office Especial', 'Comedia', 2003)
    sistema.cargar_episodio_de_miniserie(datos_miniserie_comedia,
                                         DatosEpisodio.new('MEP001', 1, 'Parte 1', nil))

    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.registrar_visualizacion('juan@mail.com', 'EP001')
    sistema.registrar_visualizacion('juan@mail.com', 'MEP001')

    sugerencias = sistema.obtener_sugerencias_salir_de_confort('juan@mail.com')

    expect(sugerencias.map(&:titulo)).to eq(['Titanic'])
  end

  it 'deberia sugerir el género no visto aunque haya series y miniseries vistas de otros géneros' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.cargar_pelicula('PELI002', 'Toy Story', 'Comedia', 1995)
    sistema.cargar_pelicula('PELI003', 'Pulp Fiction', 'Crimen', 1994)
    sistema.cargar_pelicula('PELI004', 'El Señor de los Anillos', 'Fantasía', 2001)
    datos_serie_crimen = DatosContenido.new('SERIE001', 'Breaking Bad', 'Crimen', 2008)
    sistema.cargar_episodio_de_serie(datos_serie_crimen, DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    datos_miniserie_fantasia = DatosContenido.new('MINI001', 'Chernobyl', 'Fantasía', 2019)
    sistema.cargar_episodio_de_miniserie(datos_miniserie_fantasia,
                                         DatosEpisodio.new('MEP001', 1, '1:23:45', nil))

    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')
    sistema.registrar_visualizacion('juan@mail.com', 'EP001')
    sistema.registrar_visualizacion('juan@mail.com', 'MEP001')

    sugerencias = sistema.obtener_sugerencias_salir_de_confort('juan@mail.com')

    expect(sugerencias.map(&:titulo)).to eq(['Toy Story'])
  end

  it 'deberia obtener sugerencia para juntarse del género con más likes del otro usuario' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.cargar_pelicula('PELI002', 'Forrest Gump', 'Drama', 1994)
    sistema.cargar_pelicula('PELI003', 'Toy Story', 'Comedia', 1995)
    sistema.registrar_visualizacion('maria@mail.com', 'PELI001')
    sistema.calificar('maria@mail.com', 'PELI001', 5)
    sistema.registrar_visualizacion('maria@mail.com', 'PELI002')
    sistema.calificar('maria@mail.com', 'PELI002', 4)
    sistema.registrar_visualizacion('maria@mail.com', 'PELI003')
    sistema.calificar('maria@mail.com', 'PELI003', 5)

    resultado = sistema.obtener_sugerencia_para_juntarse('juan@mail.com', '@maria')
    expect(['El Padrino', 'Forrest Gump']).to include(resultado.pelicula.titulo)
  end

  it 'deberia obtener sugerencia para juntarse sin contar calificaciones ' \
  'menores a 4 para elegir el género' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.cargar_pelicula('PELI002', 'Superbad', 'Comedia', 2007)
    sistema.cargar_pelicula('PELI003', 'Alien', 'Terror', 1979)
    sistema.registrar_visualizacion('maria@mail.com', 'PELI001')
    sistema.calificar('maria@mail.com', 'PELI001', 2)
    sistema.registrar_visualizacion('maria@mail.com', 'PELI002')
    sistema.calificar('maria@mail.com', 'PELI002', 3)
    sistema.registrar_visualizacion('maria@mail.com', 'PELI003')
    sistema.calificar('maria@mail.com', 'PELI003', 4)

    resultado = sistema.obtener_sugerencia_para_juntarse('juan@mail.com', '@maria')
    expect(resultado.pelicula.titulo).to eq('Alien')
  end

  it 'deberia obtener sugerencia para juntarse sin contar likes de ' \
  'series o miniseries para elegir el género' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')
    datos_serie_drama = DatosContenido.new('SERIE001', 'Breaking Bad', 'Drama', 2008)
    sistema.cargar_episodio_de_serie(datos_serie_drama, DatosEpisodio.new('EP001', 1, 'Pilot', 1))
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.cargar_pelicula('PELI002', 'Toy Story', 'Comedia', 1995)
    sistema.registrar_visualizacion('maria@mail.com', 'EP001')
    sistema.calificar('maria@mail.com', 'EP001', 5)
    sistema.registrar_visualizacion('maria@mail.com', 'PELI002')
    sistema.calificar('maria@mail.com', 'PELI002', 4)

    resultado = sistema.obtener_sugerencia_para_juntarse('juan@mail.com', '@maria')
    expect(resultado.pelicula.titulo).to eq('Toy Story')
  end

  it 'deberia obtener sugerencia para juntarse de cualquier género ganador si están empatados' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.cargar_pelicula('PELI002', 'Toy Story', 'Comedia', 1995)
    sistema.registrar_visualizacion('maria@mail.com', 'PELI001')
    sistema.calificar('maria@mail.com', 'PELI001', 5)
    sistema.registrar_visualizacion('maria@mail.com', 'PELI002')
    sistema.calificar('maria@mail.com', 'PELI002', 5)

    resultado = sistema.obtener_sugerencia_para_juntarse('juan@mail.com', '@maria')
    expect(['El Padrino', 'Toy Story']).to include(resultado.pelicula.titulo)
  end

  it 'deberia obtener sugerencia para juntarse aunque cualquiera de los usuarios ' \
  'haya visto la película' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema.registrar_visualizacion('maria@mail.com', 'PELI001')
    sistema.calificar('maria@mail.com', 'PELI001', 5)
    sistema.registrar_visualizacion('juan@mail.com', 'PELI001')

    resultado = sistema.obtener_sugerencia_para_juntarse('juan@mail.com', '@maria')
    expect(resultado.pelicula.titulo).to eq('El Padrino')
  end

  def actualizar_fecha(fecha)
    proveedor_fecha = ProveedorFechaMock.new(fecha)
    SistemaFiuFlix.new(RepositoriosUsuario.new(repositorio_usuarios, repositorio_chats,
                                               repositorio_mi_lista),
                       RepositoriosContenido.new(repositorio_contenidos,
                                                 repositorio_visualizaciones,
                                                 repositorio_solicitudes_calificacion,
                                                 repositorio_calificaciones),
                       ConectoresFiuflix.new(conector_catalogo, conector_telegram, conector_clima,
                                             proveedor_fecha))
  end

  it 'deberia obtener sugerencia para juntarse aunque el otro usuario no haya ' \
  'visto nada aun, obteniendo la ultima pelicula cargada' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')
    sistema = actualizar_fecha(Date.new(2026, 11, 10))
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema = actualizar_fecha(Date.new(2026, 11, 11))
    sistema.cargar_pelicula('PELI002', 'Toy Story', 'Comedia', 1995)

    resultado = sistema.obtener_sugerencia_para_juntarse('juan@mail.com', '@maria')
    expect(resultado.pelicula.titulo).to eq('Toy Story')
    expect(resultado.vio_contenido).to be false
  end

  it 'deberia obtener sugerencia para juntarse aunque el otro usuario haya visto contenido ' \
  'pero no tenga likes de películas, obteniendo la ultima pelicula cargada' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')
    sistema = actualizar_fecha(Date.new(2026, 11, 10))
    sistema.cargar_pelicula('PELI001', 'El Padrino', 'Drama', 1972)
    sistema = actualizar_fecha(Date.new(2026, 11, 11))
    sistema.cargar_pelicula('PELI002', 'Toy Story', 'Comedia', 1995)
    sistema.registrar_visualizacion('maria@mail.com', 'PELI001')
    sistema.calificar('maria@mail.com', 'PELI001', 2)

    resultado = sistema.obtener_sugerencia_para_juntarse('juan@mail.com', '@maria')
    expect(resultado.pelicula.titulo).to eq('Toy Story')
    expect(resultado.vio_contenido).to be true
  end

  it 'deberia obtener sugerencia para juntarse sin película si el sistema ' \
  'no tiene películas cargadas' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')

    resultado = sistema.obtener_sugerencia_para_juntarse('juan@mail.com', '@maria')
    expect(resultado.pelicula).to be_nil
  end

  it 'deberia fallar al obtener sugerencia para juntarse si no se especifica el otro usuario' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')

    expect do
      sistema.obtener_sugerencia_para_juntarse('juan@mail.com', nil)
    end.to raise_error(ArgumentError)
  end

  it 'deberia fallar al obtener sugerencia para juntarse si el otro usuario ' \
  'no se encuentra en el sistema' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez', '@juan')
    sistema.crear_usuario('maria@mail.com', 456, 'Maria', 'Gomez', '@maria')

    expect do
      sistema.obtener_sugerencia_para_juntarse('juan@mail.com', '@pedro')
    end.to raise_error(UsuarioNoRegistradoError)
  end

  it 'deberia devolver la lista de un usuario' do
    usuario = sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    pelicula = Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010, Date.new(2020, 1, 1))
    mi_lista = MiLista.new(usuario)
    mi_lista.agregar(pelicula)
    repositorio_mi_lista.save(mi_lista)

    expect(sistema.mi_lista_de('juan@mail.com').contenidos).to eq([pelicula])
  end

  it 'deberia agregar un contenido a la lista del usuario' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    sistema.agregar_a_mi_lista('juan@mail.com', 'Inception')

    expect(sistema.mi_lista_de('juan@mail.com').contenidos.map(&:titulo)).to eq(['Inception'])
  end

  it 'deberia agregar un contenido a la lista sin distinguir mayusculas y minusculas' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    sistema.agregar_a_mi_lista('juan@mail.com', 'iNcEpTiOn')

    expect(sistema.mi_lista_de('juan@mail.com').contenidos.map(&:titulo)).to eq(['Inception'])
  end

  it 'deberia fallar al agregar a la lista un contenido inexistente' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')

    expect do
      sistema.agregar_a_mi_lista('juan@mail.com', 'Inexistente')
    end.to raise_error(ContenidoNoExisteError, 'El contenido no existe')
  end

  it 'deberia fallar al agregar a la lista si el usuario no esta registrado' do
    sistema.cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', 2010)

    expect do
      sistema.agregar_a_mi_lista('nuevo@mail.com', 'Inception')
    end.to raise_error(UsuarioNoRegistradoError, 'El usuario no está registrado')
  end
end
