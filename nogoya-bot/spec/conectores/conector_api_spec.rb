require 'spec_helper'
require 'web_mock'
require_relative '../../conectores/conector_api'
require_relative '../../dominio/usuario'
require_relative '../../dominio/datos_registro'
require_relative '../../dominio/errores/errores_api'

describe 'ConectorApi' do
  let(:url_base) { 'http://fake_url.com' }
  let(:conector_api) { ConectorApi.new(url_base) }

  it 'deberia devolver nil cuando el usuario no existe en la api' do
    stub = stub_request(:get, "#{url_base}/usuarios/123/chat").to_return(status: 404)

    resultado = conector_api.recuperar_usuario_con_chat_id(123)

    expect(resultado).to be_nil
    expect(stub).to have_been_requested
  end

  it 'deberia devolver el usuario con su estado cuando existe en la api' do
    stub_request(:get, "#{url_base}/usuarios/123/chat")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'registrando' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    usuario = conector_api.recuperar_usuario_con_chat_id(123)

    expect(usuario.chat_id).to eq(123)
    expect(usuario.estado).to be_a(EstadoRegistrando)
  end

  it 'deberia devolver el usuario con su user handle cuando existe en la api' do
    stub_request(:get, "#{url_base}/usuarios/123/chat")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'disponible', user_handle: 'ana' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    usuario = conector_api.recuperar_usuario_con_chat_id(123)

    expect(usuario.user_handle).to eq('ana')
  end

  it 'deberia enviar el estado del usuario a la api al guardarlo' do
    stub = stub_request(:put, "#{url_base}/usuarios/123").with(body: { estado: 'registrando' })

    conector_api.guardar_usuario(Usuario.new(123, EstadoRegistrando.new))

    expect(stub).to have_been_requested
  end

  it 'deberia enviar el user handle del usuario a la api al guardarlo' do
    stub = stub_request(:put, "#{url_base}/usuarios/123")
           .with(body: { estado: 'registrando', user_handle: 'ana' })

    conector_api.guardar_usuario(Usuario.new(123, EstadoRegistrando.new, 'ana'))

    expect(stub).to have_been_requested
  end

  it 'deberia enviar los datos de registro y el estado del usuario a la api' do
    body_esperado = { nombre: 'Dalmiro', apellido: 'Correa', email: 'dal@test.com', estado: 'disponible' }
    stub = stub_request(:patch, "#{url_base}/usuarios/123").with(body: body_esperado)
    usuario = Usuario.new(123, EstadoDisponible.new)
    datos = DatosRegistro.new('Dalmiro', 'Correa', 'dal@test.com')

    conector_api.registrar_datos_usuario(usuario, datos)

    expect(stub).to have_been_requested
  end

  it 'deberia devolver los datos de registro del usuario cuando existen en la api' do
    stub_request(:get, "#{url_base}/usuarios/123")
      .to_return(status: 200,
                 body: { nombre: 'Dalmiro', apellido: 'Correa', email: 'dal@test.com' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    datos = conector_api.recuperar_datos_usuario(Usuario.new(123, EstadoDisponible.new))

    expect(datos.nombre).to eq('Dalmiro')
    expect(datos.apellido).to eq('Correa')
    expect(datos.email).to eq('dal@test.com')
  end

  it 'deberia lanzar EmailInvalidoError cuando la api devuelve un error de email invalido' do
    stub_request(:patch, "#{url_base}/usuarios/123")
      .to_return(status: 400,
                 body: { error: 'Formato de correo electrónico inválido' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    usuario = Usuario.new(123, EstadoDisponible.new)
    datos = DatosRegistro.new('Dalmiro', 'Correa', 'correo_invalido')

    expect do
      conector_api.registrar_datos_usuario(usuario, datos)
    end.to raise_error(EmailInvalidoError)
  end

  it 'deberia lanzar NombreApellidoVacioError cuando la api devuelve un error de nombre o apellido vacio' do
    stub_request(:patch, "#{url_base}/usuarios/123")
      .to_return(status: 400,
                 body: { error: 'El nombre debe ser una cadena válida' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    usuario = Usuario.new(123, EstadoDisponible.new)
    datos = DatosRegistro.new('', 'Correa', 'dal@test.com')

    expect do
      conector_api.registrar_datos_usuario(usuario, datos)
    end.to raise_error(NombreApellidoVacioError)
  end

  it 'deberia lanzar NombreApellidoConNumerosError cuando la api devuelve un error de nombre o apellido con numeros' do
    stub_request(:patch, "#{url_base}/usuarios/123")
      .to_return(status: 400,
                 body: { error: 'Ni el nombre ni el apellido pueden contener números' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    usuario = Usuario.new(123, EstadoDisponible.new)
    datos = DatosRegistro.new('Dalmiro1', 'Correa', 'dal@test.com')

    expect do
      conector_api.registrar_datos_usuario(usuario, datos)
    end.to raise_error(NombreApellidoConNumerosError)
  end

  it 'deberia lanzar EmailYaRegistradoError cuando la api devuelve un error de email ya registrado' do
    stub_request(:patch, "#{url_base}/usuarios/123")
      .to_return(status: 400,
                 body: { error: 'El correo electrónico ya está registrado' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    usuario = Usuario.new(123, EstadoDisponible.new)
    datos = DatosRegistro.new('Dalmiro', 'Correa', 'dal@test.com')

    expect do
      conector_api.registrar_datos_usuario(usuario, datos)
    end.to raise_error(EmailYaRegistradoError)
  end

  it 'deberia lanzar ErrorInesperadoApiError cuando la api devuelve un error desconocido' do
    stub_request(:patch, "#{url_base}/usuarios/123")
      .to_return(status: 500,
                 body: { error: 'Error interno del servidor' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    usuario = Usuario.new(123, EstadoDisponible.new)
    datos = DatosRegistro.new('Dalmiro', 'Correa', 'dal@test.com')

    expect do
      conector_api.registrar_datos_usuario(usuario, datos)
    end.to raise_error(ErrorInesperadoApiError)
  end

  it 'deberia enviar el correlation id en el header cid de los pedidos a la api' do
    Thread.current[:cid] = 'cid:123-45'
    stub = stub_request(:get, "#{url_base}/usuarios/123/chat")
           .with(headers: { 'cid' => 'cid:123-45' })
           .to_return(status: 404)

    conector_api.recuperar_usuario_con_chat_id(123)

    expect(stub).to have_been_requested
  ensure
    Thread.current[:cid] = nil
  end

  it 'deberia lanzar ApiDesconectadaError cuando la API no responde' do
    stub_request(:get, "#{url_base}/usuarios/123/chat").to_raise(Faraday::ConnectionFailed.new('Connection refused'))
    allow(conector_api.logger).to receive(:error)

    expect do
      conector_api.recuperar_usuario_con_chat_id(123)
    end.to raise_error(ApiDesconectadaError)
  end

  it 'deberia enviar la calificacion del contenido a la api' do
    body_esperado = { email: 'dal@test.com', id_contenido: 'PELI001', puntaje: 4 }
    stub = stub_request(:post, "#{url_base}/calificaciones")
           .with(body: body_esperado)
           .to_return(status: 201)

    conector_api.calificar_contenido('dal@test.com', 'PELI001', 4)

    expect(stub).to have_been_requested
  end

  it 'deberia pedirle a la api que reenvie la solicitud de calificacion pendiente del usuario' do
    stub = stub_request(:post, "#{url_base}/usuarios/123/solicitudes-calificacion/pendiente")
           .to_return(status: 200)

    conector_api.reenviar_solicitud_de_calificacion(123)

    expect(stub).to have_been_requested
  end

  it 'deberia obtener sugerencias de tipo solo quiero distender para el usuario' do
    sugerencias_esperadas = ['El Padrino', 'La Vida es Bella', 'El Pianista']
    stub_request(:get, "#{url_base}/sugerencias/distender")
      .with(query: { email: 'dal@test.com' })
      .to_return(status: 200,
                 body: { sugerencias: sugerencias_esperadas }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    stub_request(:get, "#{url_base}/usuarios/123")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'disponible', email: 'dal@test.com' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    usuario = Usuario.new(123, EstadoDisponible.new)
    sugerencias = conector_api.obtener_sugerencia_solo_quiero_distender_para(usuario)

    expect(sugerencias).to eq(sugerencias_esperadas)
  end

  it 'deberia lanzar SugerenciasNoDisponiblesError cuando la api no puede obtener sugerencias de tipo distender' do
    stub_request(:get, "#{url_base}/sugerencias/distender")
      .with(query: { email: 'dal@test.com' })
      .to_return(status: 503,
                 body: { error: 'No se pudieron obtener sugerencias' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    stub_request(:get, "#{url_base}/usuarios/123")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'disponible', email: 'dal@test.com' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    usuario = Usuario.new(123, EstadoDisponible.new)
    expect do
      conector_api.obtener_sugerencia_solo_quiero_distender_para(usuario)
    end.to raise_error(SugerenciasNoDisponiblesError)
  end

  it 'deberia obtener las novedades de peliculas para el usuario' do
    stub_request(:get, "#{url_base}/novedades/peliculas")
      .to_return(status: 200,
                 body: { novedades: [{ titulo: 'Inception' }, { titulo: 'Interstellar' }] }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    novedades = conector_api.obtener_novedades_para(Usuario.new(123, EstadoDisponible.new), 'peliculas')

    expect(novedades.map(&:to_s)).to eq(%w[Inception Interstellar])
  end

  it 'deberia obtener las novedades de series con episodio, nombre y temporada para el usuario' do
    stub_request(:get, "#{url_base}/novedades/series")
      .to_return(status: 200,
                 body: { novedades: [{ titulo: 'Dark', nombre_episodio: 'Verdades', episodio: 1, temporada: 2 }] }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    novedades = conector_api.obtener_novedades_para(Usuario.new(123, EstadoDisponible.new), 'series')

    expect(novedades.map(&:to_s)).to eq(['Episodio 1: Verdades - Temporada 2 - Dark'])
  end

  it 'deberia obtener las novedades de miniseries con episodio y nombre para el usuario' do
    stub_request(:get, "#{url_base}/novedades/miniseries")
      .to_return(status: 200,
                 body: { novedades: [{ titulo: 'Chernobyl', nombre_episodio: '1:23:45', episodio: 1 }] }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    novedades = conector_api.obtener_novedades_para(Usuario.new(123, EstadoDisponible.new), 'miniseries')

    expect(novedades.map(&:to_s)).to eq(['Episodio 1: 1:23:45 - Chernobyl'])
  end

  it 'deberia lanzar SinNovedadesError cuando la api no tiene novedades del tipo pedido' do
    stub_request(:get, "#{url_base}/novedades/peliculas")
      .to_return(status: 404,
                 body: { error: 'No hay novedades del tipo pedido' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    expect do
      conector_api.obtener_novedades_para(Usuario.new(123, EstadoDisponible.new), 'peliculas')
    end.to raise_error(SinNovedadesError)
  end

  it 'deberia obtener sugerencias de tipo salir de mi zona de confort para el usuario' do
    sugerencias_esperadas = ['El Padrino', 'La Vida es Bella', 'El Pianista']
    stub_request(:get, "#{url_base}/sugerencias/salir-de-confort")
      .with(query: { email: 'usuario@example.com' })
      .to_return(status: 200,
                 body: { sugerencias: sugerencias_esperadas }.to_json,
                 headers: { 'Content-Type' => 'application/json' })
    stub_request(:get, "#{url_base}/usuarios/123")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'disponible', email: 'usuario@example.com' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    sugerencias = conector_api.obtener_sugerencia_salir_de_confort_para(Usuario.new(123, EstadoDisponible.new))

    expect(sugerencias).to eq(sugerencias_esperadas)
  end

  it 'deberia lanzar SugerenciasNoDisponiblesError cuando la api no puede obtener sugerencias de tipo salir de mi zona de confort' do
    stub_request(:get, "#{url_base}/sugerencias/salir-de-confort")
      .with(query: { email: 'dal@test.com' })
      .to_return(status: 503,
                 body: { error: 'No se pudieron obtener sugerencias' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    stub_request(:get, "#{url_base}/usuarios/123")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'disponible', email: 'dal@test.com' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    usuario = Usuario.new(123, EstadoDisponible.new)
    expect do
      conector_api.obtener_sugerencia_salir_de_confort_para(usuario)
    end.to raise_error(SugerenciasNoDisponiblesError)
  end

  it 'deberia obtener la sugerencia para juntarse con otro usuario segun su user handle' do
    stub_request(:get, "#{url_base}/sugerencias/juntarse")
      .with(query: { email: 'usuario@example.com', user_handle: 'ana' })
      .to_return(status: 200,
                 body: { sugerencia: 'Harry Potter', vio_contenido: true }.to_json,
                 headers: { 'Content-Type' => 'application/json' })
    stub_request(:get, "#{url_base}/usuarios/123")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'disponible', email: 'usuario@example.com' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    sugerencia = conector_api.obtener_sugerencia_juntarse_para(Usuario.new(123, EstadoDisponible.new), 'ana')

    expect(sugerencia.titulo).to eq('Harry Potter')
  end

  it 'deberia indicar en la sugerencia para juntarse si el otro usuario no vio contenido' do
    stub_request(:get, "#{url_base}/sugerencias/juntarse")
      .with(query: { email: 'usuario@example.com', user_handle: 'ana' })
      .to_return(status: 200,
                 body: { sugerencia: 'Toy Story', vio_contenido: false }.to_json,
                 headers: { 'Content-Type' => 'application/json' })
    stub_request(:get, "#{url_base}/usuarios/123")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'disponible', email: 'usuario@example.com' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    sugerencia = conector_api.obtener_sugerencia_juntarse_para(Usuario.new(123, EstadoDisponible.new), 'ana')

    expect(sugerencia.otro_usuario_vio_contenido?).to be(false)
  end

  it 'deberia lanzar UsuarioNoRegistradoError cuando el otro usuario de la sugerencia para juntarse no esta registrado' do
    stub_request(:get, "#{url_base}/sugerencias/juntarse")
      .with(query: { email: 'usuario@example.com', user_handle: 'pedro' })
      .to_return(status: 404,
                 body: { error: 'El usuario no está registrado' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })
    stub_request(:get, "#{url_base}/usuarios/123")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'disponible', email: 'usuario@example.com' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    expect do
      conector_api.obtener_sugerencia_juntarse_para(Usuario.new(123, EstadoDisponible.new), 'pedro')
    end.to raise_error(UsuarioNoRegistradoError)
  end

  it 'deberia agregar un contenido a Mi Lista y devolver su titulo' do
    stub = stub_request(:post, "#{url_base}/mi-lista")
           .with(body: { email: 'usuario@example.com', nombre_contenido: 'el padrino' })
           .to_return(status: 201,
                      body: { titulo: 'El Padrino' }.to_json,
                      headers: { 'Content-Type' => 'application/json' })
    stub_request(:get, "#{url_base}/usuarios/123")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'disponible', email: 'usuario@example.com' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    titulo = conector_api.agregar_a_mi_lista(Usuario.new(123, EstadoDisponible.new), 'el padrino')

    expect(titulo).to eq('El Padrino')
    expect(stub).to have_been_requested
  end

  it 'deberia lanzar ContenidoNoExisteError cuando el contenido a agregar a Mi Lista no existe' do
    stub_request(:post, "#{url_base}/mi-lista")
      .to_return(status: 404,
                 body: { error: 'El contenido no existe' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })
    stub_request(:get, "#{url_base}/usuarios/123")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'disponible', email: 'usuario@example.com' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    expect do
      conector_api.agregar_a_mi_lista(Usuario.new(123, EstadoDisponible.new), 'Contenido no existente')
    end.to raise_error(ContenidoNoExisteError)
  end

  it 'deberia lanzar ContenidoYaEnMiListaError con el titulo cuando el contenido ya estaba en Mi Lista' do
    stub_request(:post, "#{url_base}/mi-lista")
      .to_return(status: 409,
                 body: { error: 'El contenido ya se encuentra en tu lista', titulo: 'El Padrino' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })
    stub_request(:get, "#{url_base}/usuarios/123")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'disponible', email: 'usuario@example.com' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    expect do
      conector_api.agregar_a_mi_lista(Usuario.new(123, EstadoDisponible.new), 'El PaDrInO')
    end.to raise_error(an_instance_of(ContenidoYaEnMiListaError).and(having_attributes(titulo: 'El Padrino')))
  end

  it 'deberia obtener los contenidos de Mi Lista para el usuario' do
    contenidos_esperados = ['Inception', 'Breaking Bad', 'Chernobyl']
    stub_request(:get, "#{url_base}/mi-lista")
      .with(query: { email: 'usuario@example.com' })
      .to_return(status: 200,
                 body: { contenidos: contenidos_esperados }.to_json,
                 headers: { 'Content-Type' => 'application/json' })
    stub_request(:get, "#{url_base}/usuarios/123")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'disponible', email: 'usuario@example.com' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    contenidos = conector_api.obtener_mi_lista_para(Usuario.new(123, EstadoDisponible.new))

    expect(contenidos).to eq(contenidos_esperados)
  end

  it 'deberia devolver una lista vacia cuando el usuario no tiene contenidos en Mi Lista' do
    stub_request(:get, "#{url_base}/mi-lista")
      .with(query: { email: 'usuario@example.com' })
      .to_return(status: 200,
                 body: { contenidos: [] }.to_json,
                 headers: { 'Content-Type' => 'application/json' })
    stub_request(:get, "#{url_base}/usuarios/123")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'disponible', email: 'usuario@example.com' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    contenidos = conector_api.obtener_mi_lista_para(Usuario.new(123, EstadoDisponible.new))

    expect(contenidos).to eq([])
  end

  it 'deberia lanzar UsuarioNoRegistradoError cuando el usuario no esta registrado al consultar Mi Lista' do
    stub_request(:get, "#{url_base}/mi-lista")
      .with(query: { email: 'usuario@example.com' })
      .to_return(status: 404,
                 body: { error: 'El usuario no está registrado' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })
    stub_request(:get, "#{url_base}/usuarios/123")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'disponible', email: 'usuario@example.com' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    expect do
      conector_api.obtener_mi_lista_para(Usuario.new(123, EstadoDisponible.new))
    end.to raise_error(UsuarioNoRegistradoError)
  end

  it 'deberia eliminar un contenido de Mi Lista y devolver su titulo' do
    stub = stub_request(:delete, "#{url_base}/mi-lista")
           .with(query: { email: 'usuario@example.com', nombre_contenido: 'inception' })
           .to_return(status: 200,
                      body: { titulo: 'Inception' }.to_json,
                      headers: { 'Content-Type' => 'application/json' })
    stub_request(:get, "#{url_base}/usuarios/123")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'disponible', email: 'usuario@example.com' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    titulo = conector_api.eliminar_de_mi_lista(Usuario.new(123, EstadoDisponible.new), 'inception')

    expect(titulo).to eq('Inception')
    expect(stub).to have_been_requested
  end

  it 'deberia lanzar ContenidoNoEstaEnMiListaError cuando el contenido a eliminar no esta en Mi Lista' do
    stub_request(:delete, "#{url_base}/mi-lista")
      .with(query: { email: 'usuario@example.com', nombre_contenido: 'El Padrino' })
      .to_return(status: 404,
                 body: { error: 'El contenido no se encuentra en tu lista' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })
    stub_request(:get, "#{url_base}/usuarios/123")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'disponible', email: 'usuario@example.com' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    expect do
      conector_api.eliminar_de_mi_lista(Usuario.new(123, EstadoDisponible.new), 'El Padrino')
    end.to raise_error(ContenidoNoEstaEnMiListaError)
  end

  it 'deberia compartir un contenido con otro usuario y devolver su titulo' do
    stub = stub_request(:post, "#{url_base}/recomendaciones")
           .with(body: { email: 'usuario@example.com', user_handle: 'ana', nombre_contenido: 'Inception' })
           .to_return(status: 201,
                      body: { titulo: 'Inception' }.to_json,
                      headers: { 'Content-Type' => 'application/json' })
    stub_request(:get, "#{url_base}/usuarios/123")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'disponible', email: 'usuario@example.com' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    titulo = conector_api.compartir_contenido(Usuario.new(123, EstadoDisponible.new), 'ana', 'Inception')

    expect(titulo).to eq('Inception')
    expect(stub).to have_been_requested
  end

  it 'deberia lanzar UsuarioNoRegistradoError cuando el usuario destinatario al compartir no esta registrado' do
    stub_request(:post, "#{url_base}/recomendaciones")
      .to_return(status: 404,
                 body: { error: 'El usuario no está registrado' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })
    stub_request(:get, "#{url_base}/usuarios/123")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'disponible', email: 'usuario@example.com' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    expect do
      conector_api.compartir_contenido(Usuario.new(123, EstadoDisponible.new), 'inexistente', 'Inception')
    end.to raise_error(UsuarioNoRegistradoError)
  end

  it 'deberia lanzar ContenidoNoExisteError cuando el contenido a compartir no existe' do
    stub_request(:post, "#{url_base}/recomendaciones")
      .to_return(status: 404,
                 body: { error: 'El contenido no existe' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })
    stub_request(:get, "#{url_base}/usuarios/123")
      .to_return(status: 200,
                 body: { chat_id: 123, estado: 'disponible', email: 'usuario@example.com' }.to_json,
                 headers: { 'Content-Type' => 'application/json' })

    expect do
      conector_api.compartir_contenido(Usuario.new(123, EstadoDisponible.new), 'ana', 'Contenido Inexistente')
    end.to raise_error(ContenidoNoExisteError)
  end
end
