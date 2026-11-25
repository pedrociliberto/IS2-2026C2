Dir[File.join(__dir__, '../../../dominio/**/*.rb')].each { |file| require file }
Dir[File.join(__dir__, '../../doubles/**/*.rb')].each { |file| require file }

describe 'SistemaUsuarios' do
  let(:repositorio_chats) { RepositorioChatsMock.new }
  let(:repositorio_usuarios) { RepositorioUsuariosMock.new(repositorio_chats) }
  let(:repositorio_contenidos) { RepositorioContenidosMock.new }
  let(:repositorio_mi_lista) { RepositorioMiListaMock.new }
  let(:conector_telegram) { ConectorTelegramMock.new }
  let(:sistema) do
    SistemaUsuarios.new(repositorio_usuarios, repositorio_chats, repositorio_mi_lista,
                        repositorio_contenidos, conector_telegram)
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

  it 'deberia agregar un contenido a la lista del usuario' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    repositorio_contenidos.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                             Date.new(2020, 1, 1)))

    sistema.agregar_a_mi_lista('juan@mail.com', 'Inception')

    expect(sistema.consultar_mi_lista_de('juan@mail.com').map(&:titulo)).to eq(['Inception'])
  end

  it 'deberia agregar un contenido a la lista sin distinguir mayusculas y minusculas' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    repositorio_contenidos.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                             Date.new(2020, 1, 1)))

    sistema.agregar_a_mi_lista('juan@mail.com', 'iNcEpTiOn')

    expect(sistema.consultar_mi_lista_de('juan@mail.com').map(&:titulo)).to eq(['Inception'])
  end

  it 'deberia fallar al agregar a la lista un contenido inexistente' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')

    expect do
      sistema.agregar_a_mi_lista('juan@mail.com', 'Inexistente')
    end.to raise_error(ContenidoNoExisteError, 'El contenido no existe')
  end

  it 'deberia fallar al agregar a la lista si el usuario no esta registrado' do
    repositorio_contenidos.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                             Date.new(2020, 1, 1)))

    expect do
      sistema.agregar_a_mi_lista('nuevo@mail.com', 'Inception')
    end.to raise_error(UsuarioNoRegistradoError, 'El usuario no está registrado')
  end

  it 'deberia retornar un error al consultar la lista de un usuario no registrado' do
    expect do
      sistema.consultar_mi_lista_de('no_registrado@gmail.com')
    end.to raise_error(UsuarioNoRegistradoError, 'El usuario no está registrado')
  end

  it 'deberia retornar una lista vacia cuando el usuario no tiene contenidos agregados' do
    sistema.crear_usuario('no_contenidos@gmail.com', 123, 'No', 'Contenidos')
    expect(sistema.consultar_mi_lista_de('no_contenidos@gmail.com')).to be_empty
  end

  it 'deberia retornar el contenido que el usuario posee en su lista' do
    sistema.crear_usuario('usuario_con_contenidos@gmail.com', 123, 'Con', 'Contenidos')
    pelicula = Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010, Date.new(2020, 1, 1))
    repositorio_contenidos.save(pelicula)
    sistema.agregar_a_mi_lista('usuario_con_contenidos@gmail.com', 'Inception')

    lista = sistema.consultar_mi_lista_de('usuario_con_contenidos@gmail.com')
    expect(lista.size).to eq(1)
    expect(lista.first.titulo).to eq('Inception')
  end

  it 'deberia eliminar un contenido de la lista del usuario' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    repositorio_contenidos.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                             Date.new(2020, 1, 1)))
    sistema.agregar_a_mi_lista('juan@mail.com', 'Inception')

    sistema.eliminar_de_mi_lista('juan@mail.com', 'Inception')

    expect(sistema.consultar_mi_lista_de('juan@mail.com')).to be_empty
  end

  it 'deberia devolver el contenido eliminado de la lista del usuario' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')
    repositorio_contenidos.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                             Date.new(2020, 1, 1)))
    sistema.agregar_a_mi_lista('juan@mail.com', 'Inception')

    eliminado = sistema.eliminar_de_mi_lista('juan@mail.com', 'Inception')

    expect(eliminado.titulo).to eq('Inception')
  end

  it 'deberia fallar al eliminar de la lista si el usuario no esta registrado' do
    expect do
      sistema.eliminar_de_mi_lista('nuevo@mail.com', 'Inception')
    end.to raise_error(UsuarioNoRegistradoError, 'El usuario no está registrado')
  end

  it 'deberia fallar al eliminar de la lista un contenido que no esta en ella' do
    sistema.crear_usuario('juan@mail.com', 123, 'Juan', 'Perez')

    expect do
      sistema.eliminar_de_mi_lista('juan@mail.com', 'Inception')
    end.to raise_error(ContenidoNoEstaEnMiListaError, 'El contenido no se encuentra en tu lista')
  end

  it 'deberia compartir un contenido enviando la notificacion por Telegram al usuario destino' do
    conector_telegram = instance_double('ConectorTelegram', enviar_contenido_compartido: nil)
    sistema_con_telegram = SistemaUsuarios.new(repositorio_usuarios, repositorio_chats,
                                               repositorio_mi_lista, repositorio_contenidos,
                                               conector_telegram)

    juan = sistema_con_telegram.crear_usuario('juan@mail.com', 1001, 'Juan', 'Perez', '@juan')
    ana = sistema_con_telegram.crear_usuario('ana@mail.com', 1002, 'Ana', 'Gomez', '@ana')
    pelicula = Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010, Date.new(2020, 1, 1))
    repositorio_contenidos.save(pelicula)

    resultado = sistema_con_telegram.compartir_contenido('juan@mail.com', '@ana', 'Inception')

    expect(resultado).to eq(pelicula)
    expect(conector_telegram).to have_received(:enviar_contenido_compartido)
      .with(ana, juan, pelicula, ['Agregar', 'Ahora no'])
  end

  it 'deberia compartir un contenido sin distinguir mayusculas y minusculas' do
    conector_telegram = instance_double('ConectorTelegram', enviar_contenido_compartido: nil)
    sistema_con_telegram = SistemaUsuarios.new(repositorio_usuarios, repositorio_chats,
                                               repositorio_mi_lista, repositorio_contenidos,
                                               conector_telegram)

    juan = sistema_con_telegram.crear_usuario('juan@mail.com', 1001, 'Juan', 'Perez', '@juan')
    ana = sistema_con_telegram.crear_usuario('ana@mail.com', 1002, 'Ana', 'Gomez', '@ana')
    pelicula = Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010, Date.new(2020, 1, 1))
    repositorio_contenidos.save(pelicula)

    resultado = sistema_con_telegram.compartir_contenido('juan@mail.com', '@ana', 'inCEPtiOn')

    expect(resultado).to eq(pelicula)
    expect(conector_telegram).to have_received(:enviar_contenido_compartido)
      .with(ana, juan, pelicula, ['Agregar', 'Ahora no'])
  end

  it 'deberia fallar al compartir con otro usuario un contenido inexistente' do
    conector_telegram = instance_double('ConectorTelegram', enviar_contenido_compartido: nil)
    sistema_con_telegram = SistemaUsuarios.new(repositorio_usuarios, repositorio_chats,
                                               repositorio_mi_lista, repositorio_contenidos,
                                               conector_telegram)

    sistema_con_telegram.crear_usuario('juan@mail.com', 1001, 'Juan', 'Perez', '@juan')
    sistema_con_telegram.crear_usuario('ana@mail.com', 1002, 'Ana', 'Gomez', '@ana')

    expect do
      sistema_con_telegram.compartir_contenido('juan@mail.com', '@ana', 'Inception')
    end.to raise_error(ContenidoNoExisteError, 'El contenido no existe')
  end

  it 'deberia fallar al compartir cuando el usuario destinatario no esta registrado' do
    conector_telegram = instance_double('ConectorTelegram', enviar_contenido_compartido: nil)
    sistema_con_telegram = SistemaUsuarios.new(repositorio_usuarios, repositorio_chats,
                                               repositorio_mi_lista, repositorio_contenidos,
                                               conector_telegram)

    sistema_con_telegram.crear_usuario('juan@mail.com', 1001, 'Juan', 'Perez', '@juan')
    repositorio_contenidos.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                             Date.new(2020, 1, 1)))

    expect do
      sistema_con_telegram.compartir_contenido('juan@mail.com', '@inexistente', 'Inception')
    end.to raise_error(UsuarioNoRegistradoError, 'El usuario no está registrado')
  end

  it '
  deberia fallar al compartir cuando el chat destino existe pero no esta registrado como usuario
  ' do
    conector_telegram = instance_double('ConectorTelegram', enviar_contenido_compartido: nil)
    sistema_con_telegram = SistemaUsuarios.new(repositorio_usuarios, repositorio_chats,
                                               repositorio_mi_lista, repositorio_contenidos,
                                               conector_telegram)

    sistema_con_telegram.crear_usuario('juan@mail.com', 1001, 'Juan', 'Perez', '@juan')
    sistema_con_telegram.guardar_chat(1002, :registrando, '@ana')
    repositorio_contenidos.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                             Date.new(2020, 1, 1)))

    expect do
      sistema_con_telegram.compartir_contenido('juan@mail.com', '@ana', 'Inception')
    end.to raise_error(UsuarioNoRegistradoError, 'El usuario no está registrado')
  end

  it 'deberia fallar al compartir el nombre de un capitulo de una serie' do
    conector_telegram = instance_double('ConectorTelegram', enviar_contenido_compartido: nil)
    sistema_con_telegram = SistemaUsuarios.new(repositorio_usuarios, repositorio_chats,
                                               repositorio_mi_lista, repositorio_contenidos,
                                               conector_telegram)

    sistema_con_telegram.crear_usuario('juan@mail.com', 1001, 'Juan', 'Perez', '@juan')
    sistema_con_telegram.crear_usuario('ana@mail.com', 1002, 'Ana', 'Gomez', '@ana')
    serie = Serie.new('SERIE002', 'The Office', 'Comedia', 2005)
    serie.agregar_episodio(Episodio.new('CAP001', 1, 'Pilot', 1, Date.new(2020, 1, 1)))
    repositorio_contenidos.save(serie)

    expect do
      sistema_con_telegram.compartir_contenido('juan@mail.com', '@ana', 'Pilot')
    end.to raise_error(ContenidoNoExisteError, 'El contenido no existe')
    expect(conector_telegram).not_to have_received(:enviar_contenido_compartido)
  end
end
